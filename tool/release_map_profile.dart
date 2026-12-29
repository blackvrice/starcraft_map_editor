import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:starcraft_map_editor/application/documents/open_map_controller.dart';
import 'package:starcraft_map_editor/application/documents/save_map_controller.dart';
import 'package:starcraft_map_editor/application/operations/operation_progress_controller.dart';
import 'package:starcraft_map_editor/application/ports/map_file_picker.dart';
import 'package:starcraft_map_editor/application/recent_projects/recent_projects_service.dart';
import 'package:starcraft_map_editor/domain/chk/new_map_factory.dart';
import 'package:starcraft_map_editor/infrastructure/archive/process_map_archive_gateway.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_map_file_fingerprint_gateway.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_map_save_file_gateway.dart';
import 'package:starcraft_map_editor/infrastructure/settings/in_memory_settings_store.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/map_canvas.dart';

class _NoPicker implements MapFilePicker {
  @override
  Future<String?> pickMapPath() async => throw StateError('Unexpected picker');
  @override
  Future<String?> pickSaveMapPath({required String suggestedName}) =>
      pickMapPath();
}

class _Document {
  final progress = OperationProgressController();
  final archive = ProcessMapArchiveGateway(
    helperExecutablePath:
        '${File(Platform.resolvedExecutable).parent.path}/map_archive_helper.exe',
  );
  final picker = _NoPicker();
  final hashes = LocalMapFileFingerprintGateway();
  late final maps = OpenMapController(
    archiveGateway: archive,
    filePicker: picker,
    fingerprintGateway: hashes,
    recentProjectsService: RecentProjectsService(InMemorySettingsStore()),
    operationProgressController: progress,
  );
  late final saves = SaveMapController(
    archiveGateway: archive,
    filePicker: picker,
    fingerprintGateway: hashes,
    saveFileGateway: LocalMapSaveFileGateway(),
    openMapController: maps,
    operationProgressController: progress,
  );

  Future<void> save(String path) async {
    final result = await saves.saveAs(destinationPath: path);
    if (result.status != SaveMapStatus.saved) {
      throw StateError('Save failed: ${result.diagnostics.map((d) => d.code)}');
    }
  }

  Future<void> dispose() async {
    await saves.dispose();
    await maps.dispose();
    await progress.dispose();
  }
}

Future<void> _frame() =>
    WidgetsBinding.instance.endOfFrame.timeout(const Duration(seconds: 10));

Future<Map<String, Object>> _drag(_Document doc, int size) async {
  final paints = <MapCanvasPaintMetrics>[];
  final tiles =
      doc.maps.state.session!.terrainViews.tileMaps.single.rawTileValues;
  if (tiles.length != size * size) {
    throw StateError('Incorrect terrain dimensions');
  }
  runApp(
    MaterialApp(
      home: Center(
        child: SizedBox(
          width: 800,
          height: 600,
          child: MapCanvas(
            mapWidth: size,
            mapHeight: size,
            rawTileValues: tiles,
            onPaintMeasured: paints.add,
          ),
        ),
      ),
    ),
  );
  await _frame();
  await _frame();
  final view = WidgetsBinding.instance.platformDispatcher.views.single;
  final viewport = view.physicalSize / view.devicePixelRatio;
  final center = viewport.center(Offset.zero);
  final binding = GestureBinding.instance;
  for (var i = 0; i < 2; i++) {
    binding.handlePointerEvent(
      PointerScrollEvent(
        position: center,
        scrollDelta: const Offset(0, -120),
        viewId: view.viewId,
      ),
    );
    await _frame();
  }
  if (paints.last.zoom <= 1) throw StateError('Zoom not applied');
  binding.handlePointerEvent(
    PointerDownEvent(
      pointer: 91,
      kind: PointerDeviceKind.mouse,
      buttons: kMiddleMouseButton,
      position: center,
      viewId: view.viewId,
    ),
  );
  final times = <int>[], paintTimes = <int>[];
  var position = center;
  final ranges = <int>{};
  for (var i = 0; i < 70; i++) {
    final delta = Offset(i % 20 < 10 ? 8 : -8, 0);
    position += delta;
    final before = paints.length;
    final timer = Stopwatch()..start();
    binding.handlePointerEvent(
      PointerMoveEvent(
        pointer: 91,
        kind: PointerDeviceKind.mouse,
        buttons: kMiddleMouseButton,
        position: position,
        delta: delta,
        viewId: view.viewId,
      ),
    );
    await _frame();
    timer.stop();
    if (paints.length == before) throw StateError('No drag repaint at $i');
    ranges.add(paints.last.visibleTiles.left);
    if (i >= 10) {
      times.add(timer.elapsedMicroseconds);
      paintTimes.add(paints.last.paintDuration.inMicroseconds);
    }
  }
  binding.handlePointerEvent(
    PointerUpEvent(
      pointer: 91,
      kind: PointerDeviceKind.mouse,
      position: position,
      viewId: view.viewId,
    ),
  );
  if (ranges.length < 2) throw StateError('No visible terrain movement');
  return {
    'window': [viewport.width, viewport.height],
    'zoom': paints.last.zoom,
    'dragUs': times,
    'paintUs': paintTimes,
  };
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final name = Platform.environment['M8_CASE'];
  final path = Platform.environment['M8_REPORT'];
  final sizes = const {
    'small': [32],
    'large': [256],
    'multi': [32, 256, 32, 256],
  }[name];
  if (!kReleaseMode ||
      sizes == null ||
      path == null ||
      !File(path).isAbsolute) {
    exit(2);
  }
  final output = File(path);
  await output.create(exclusive: true);
  final root = await Directory.systemTemp.createTemp('m8_');
  final docs = <_Document>[];
  final report = <String, Object>{
    'case': name!,
    'sizes': sizes,
    'dart': Platform.version,
    'os': Platform.operatingSystemVersion,
  };
  var status = 1;
  try {
    runApp(const SizedBox.shrink());
    await _frame();
    for (final size in sizes.toSet()) {
      final seed = _Document();
      seed.maps.createNew(
        NewMapOptions(
          width: size,
          height: size,
          humanPlayers: 2,
          rawTileValue: 32,
          title: 'M8 $size',
          description: 'Synthetic terrain',
        ),
        expectedSession: null,
      );
      await seed.save('${root.path}/$size.scx');
      await seed.dispose();
    }
    for (var i = 0; i < sizes.length; i++) {
      await File(
        '${root.path}/${sizes[i]}.scx',
      ).copy('${root.path}/input$i.scx');
    }
    report['startRss'] = ProcessInfo.currentRss;
    final open = Stopwatch()..start();
    for (var i = 0; i < sizes.length; i++) {
      final doc = _Document();
      docs.add(doc);
      await doc.maps.open(sourcePath: '${root.path}/input$i.scx');
      if (doc.maps.state.session == null) throw StateError('Open failed');
    }
    report['openUs'] = open.elapsedMicroseconds;
    report.addAll(await _drag(docs.last, sizes.last));
    final save = Stopwatch()..start();
    for (var i = 0; i < docs.length; i++) {
      await docs[i].save('${root.path}/result$i.scx');
    }
    report['saveUs'] = save.elapsedMicroseconds;
    report['loadedRss'] = ProcessInfo.currentRss;
    runApp(const SizedBox.shrink());
    await _frame();
    for (final doc in docs) {
      await doc.dispose();
    }
    docs.clear();
    await _frame();
    report['endRss'] = ProcessInfo.currentRss;
    report['peakRss'] = ProcessInfo.maxRss;
    status = 0;
  } catch (e, stack) {
    report['error'] = '$e\n$stack';
  } finally {
    await output.writeAsString(jsonEncode(report), flush: true);
    await root.delete(recursive: true);
  }
  exit(status);
}
