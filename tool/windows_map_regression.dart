import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:starcraft_map_editor/app/bootstrap.dart';
import 'package:starcraft_map_editor/app/document_workspace_host.dart';
import 'package:starcraft_map_editor/application/documents/save_map_controller.dart';
import 'package:starcraft_map_editor/domain/chk/chk.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_map_file_fingerprint_gateway.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/map_canvas.dart';
import 'package:starcraft_map_editor/presentation/shell/editor_shell.dart';

Future<void> frame() =>
    WidgetsBinding.instance.endOfFrame.timeout(const Duration(seconds: 10));

T? findWidget<T extends Widget>(Element root, [bool Function(T)? accept]) {
  T? result;
  void visit(Element element) {
    if (result != null) return;
    final widget = element.widget;
    if (widget is T && (accept == null || accept(widget))) {
      result = widget;
    } else {
      element.visitChildren(visit);
    }
  }

  visit(root);
  return result;
}

Future<void> main() async {
  final root = Platform.environment['M8_MAPS'];
  if (!kReleaseMode ||
      !Platform.isWindows ||
      root == null ||
      !Directory(root).isAbsolute ||
      Platform.environment['LOCALAPPDATA'] != '$root/profile') {
    exit(2);
  }
  final folder = await Directory(root).createTemp('reopen-');
  bootstrap();
  final binding = WidgetsBinding.instance;
  var errors = 0;
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    errors++;
    previous?.call(details);
  };
  final results = <String>[];
  var code = 1;
  var current = 'startup';
  try {
    DocumentWorkspaceHost? host;
    for (var i = 0; i < 100 && host == null; i++) {
      await frame();
      final element = binding.rootElement;
      if (element != null) host = findWidget<DocumentWorkspaceHost>(element);
      if (host == null) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
    final workspace = host!.workspace;
    final hashes = LocalMapFileFingerprintGateway();
    const encoder = RawChkEncoder();
    final inputs = Directory(
      root,
    ).listSync(followLinks: false).whereType<Directory>().toList();
    for (final scenario in [
      'R01-new',
      'R01-existing',
      'R02-scm',
      'R02-scx',
      'R03-batch32-none',
      'R05-race',
      'R05-denied',
    ]) {
      current = scenario;
      final source = inputs.singleWhere(
        (d) => d.uri.pathSegments
            .where((s) => s.isNotEmpty)
            .last
            .startsWith('$scenario-'),
      );
      final suffix = scenario == 'R02-scm' ? 'scm' : 'scx';
      final name = scenario.startsWith('R03') ? 'B' : 'result';
      final input = File('${source.path}/$name.$suffix').absolute.path;
      final output = File('${folder.path}/$scenario.$suffix').absolute.path;
      final before = await hashes.fingerprint(input);
      final doc = (await workspace.open(path: input))!;
      final bytes = encoder.encode(doc.maps.state.session!.rawDocument);
      Future<void> verifyCanvas() async {
        await frame();
        await frame();
        final active = findWidget<EditorShell>(
          binding.rootElement!,
          (s) => s.isDocumentActive,
        );
        if (!identical(active?.openMapController, workspace.active?.maps)) {
          throw StateError('Active shell');
        }
        Element? shell;
        void locate(Element e) {
          if (identical(e.widget, active)) {
            shell = e;
            return;
          }
          e.visitChildren(locate);
        }

        locate(binding.rootElement!);
        if (shell == null ||
            findWidget<MapCanvas>(shell!) == null ||
            errors != 0) {
          throw StateError('Canvas');
        }
      }

      await verifyCanvas();
      final saved = await doc.saves.saveAs(destinationPath: output);
      if (saved.status != SaveMapStatus.saved ||
          !await workspace.close(doc, expectedRevision: doc.revision)) {
        throw StateError('Save/close');
      }
      final again = (await workspace.open(path: output))!;
      await verifyCanvas();
      if (!listEquals(
            bytes,
            encoder.encode(again.maps.state.session!.rawDocument),
          ) ||
          await hashes.fingerprint(input) != before ||
          !await workspace.close(again, expectedRevision: again.revision)) {
        throw StateError('Round trip');
      }
      results.add(scenario);
    }
    code = 0;
  } catch (error, stack) {
    await File(
      '${folder.path}/failure.txt',
    ).writeAsString('$current: $error\n$stack');
  } finally {
    await File('${folder.path}/report.json').writeAsString(
      jsonEncode({'passed': results, 'errors': errors}),
      flush: true,
    );
  }
  exit(code);
}
