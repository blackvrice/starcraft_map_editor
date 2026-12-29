import 'dart:convert';
import 'dart:async';
import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart' show FilledButton;
import 'package:flutter/services.dart';
import 'package:starcraft_map_editor/application/ports/map_file_picker.dart';
import 'package:starcraft_map_editor/infrastructure/settings/json_file_settings_store.dart';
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

class _Picker implements MapFilePicker {
  _Picker(this.path);
  final String path;
  @override
  Future<String?> pickMapPath() async => path;
  @override
  Future<String?> pickSaveMapPath({required String suggestedName}) async =>
      path;
}

Future<void> _waitFor(String stage, bool Function() ready) async {
  final clock = Stopwatch()..start();
  while (!ready()) {
    if (clock.elapsed.inSeconds >= 25) throw StateError('Timeout: $stage');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await frame();
  }
}

Future<void> _keyboard(DocumentWorkspaceHost host, String output) async {
  final workspace = host.workspace;
  final clock = Stopwatch()..start();
  Future<void> press(
    LogicalKeyboardKey key,
    PhysicalKeyboardKey physical, {
    bool ctrl = false,
    bool shift = false,
  }) async {
    final keys = [
      if (ctrl)
        (LogicalKeyboardKey.controlLeft, PhysicalKeyboardKey.controlLeft),
      if (shift) (LogicalKeyboardKey.shiftLeft, PhysicalKeyboardKey.shiftLeft),
      (key, physical),
    ];
    // Windows delivers both KeyData and the matching platform message.
    // Sending only HardwareKeyboard events bypasses FocusManager shortcuts.
    var modifiers = 0;
    Future<void> send(
      LogicalKeyboardKey logical,
      PhysicalKeyboardKey code,
      bool down,
    ) async {
      if (logical == LogicalKeyboardKey.controlLeft) modifiers ^= 0x18;
      if (logical == LogicalKeyboardKey.shiftLeft) modifiers ^= 3;
      final vk =
          kWindowsToLogicalKey.entries
              .where((e) => e.value == logical)
              .firstOrNull
              ?.key ??
          logical.keyLabel.toUpperCase().codeUnitAt(0);
      final scan = kWindowsToPhysicalKey.entries
          .firstWhere((e) => e.value == code)
          .key;
      ui.PlatformDispatcher.instance.onKeyData!(
        ui.KeyData(
          character: null,
          type: down ? ui.KeyEventType.down : ui.KeyEventType.up,
          physical: code.usbHidUsage,
          logical: logical.keyId,
          timeStamp: clock.elapsed,
          synthesized: false,
        ),
      );
      final done = Completer<void>();
      ServicesBinding.instance.channelBuffers.push(
        SystemChannels.keyEvent.name,
        const JSONMessageCodec().encodeMessage({
          'type': down ? 'keydown' : 'keyup',
          'keymap': 'windows',
          'keyCode': vk,
          'scanCode': scan,
          'modifiers': modifiers,
        }),
        (_) => done.complete(),
      );
      await done.future.timeout(const Duration(seconds: 3));
    }

    for (final (logical, code) in keys) {
      await send(logical, code, true);
    }
    for (final (logical, code) in keys.reversed) {
      await send(logical, code, false);
    }
    await frame();
    await frame();
  }

  await _waitFor(
    'assets',
    () => workspace
        .active!
        .value
        .starCraftDataAssetSettingsController
        .state
        .isReady,
  );
  await press(LogicalKeyboardKey.keyN, PhysicalKeyboardKey.keyN, ctrl: true);
  await _waitFor(
    'dialog',
    () =>
        findWidget<EditableText>(WidgetsBinding.instance.rootElement!) != null,
  );
  await _waitFor(
    'start terrain',
    () =>
        findWidget<FilledButton>(
          WidgetsBinding.instance.rootElement!,
          (button) =>
              button.key == const Key('create-new-map') &&
              button.onPressed != null,
        ) !=
        null,
  );
  await press(LogicalKeyboardKey.enter, PhysicalKeyboardKey.enter, ctrl: true);
  await _waitFor(
    'creation',
    () => workspace.active?.maps.state.session != null,
  );
  final doc = workspace.active!;
  await Future<void>.delayed(const Duration(milliseconds: 400));
  await press(LogicalKeyboardKey.f6, PhysicalKeyboardKey.f6);
  await press(LogicalKeyboardKey.keyV, PhysicalKeyboardKey.keyV);
  await press(LogicalKeyboardKey.home, PhysicalKeyboardKey.home, ctrl: true);
  await press(LogicalKeyboardKey.enter, PhysicalKeyboardKey.enter);
  final selection = doc.value.terrainEditingController.state;
  final tile = selection.selectedTile;
  if (tile == null) throw StateError('Terrain selection missing');
  final terrain = doc.maps.state.session!.terrainViews.tileMaps.single;
  final original = terrain.rawTileValues;
  final width = terrain.width!;
  int index = tile.y * width + tile.x;
  final start = index;
  while (index < tile.y * width + width && original[index] == original[start]) {
    index++;
    await press(
      LogicalKeyboardKey.arrowRight,
      PhysicalKeyboardKey.arrowRight,
      ctrl: true,
    );
  }
  if (index >= tile.y * width + width) {
    throw StateError('No different terrain cell on row');
  }
  await press(LogicalKeyboardKey.keyB, PhysicalKeyboardKey.keyB);
  await press(LogicalKeyboardKey.enter, PhysicalKeyboardKey.enter);
  List<int> tiles() =>
      doc.maps.state.session!.terrainViews.tileMaps.single.rawTileValues;
  final expected = original.toList()..[index] = original[start];
  if (!listEquals(tiles(), expected)) throw StateError('Brush mismatch');
  await press(LogicalKeyboardKey.keyZ, PhysicalKeyboardKey.keyZ, ctrl: true);
  if (!listEquals(tiles(), original)) throw StateError('Undo mismatch');
  await press(LogicalKeyboardKey.keyY, PhysicalKeyboardKey.keyY, ctrl: true);
  if (!listEquals(tiles(), expected)) throw StateError('Redo mismatch');
  final bytes = const RawChkEncoder().encode(
    doc.maps.state.session!.rawDocument,
  );
  await press(
    LogicalKeyboardKey.keyS,
    PhysicalKeyboardKey.keyS,
    ctrl: true,
    shift: true,
  );
  await _waitFor(
    'save',
    () => doc.saves.state.status == SaveMapStatus.saved && !doc.busy,
  );
  Future<void> closeSaved() async {
    final closing = workspace.active!;
    const target = Key('workspace-close-discard');
    await press(LogicalKeyboardKey.keyW, PhysicalKeyboardKey.keyW, ctrl: true);
    await _waitFor(
      'confirmation',
      () =>
          findWidget<Widget>(
            WidgetsBinding.instance.rootElement!,
            (w) => w.key == target,
          ) !=
          null,
    );
    for (var i = 0; i < 8; i++) {
      await press(LogicalKeyboardKey.tab, PhysicalKeyboardKey.tab);
      var found = false;
      FocusManager.instance.primaryFocus?.context?.visitAncestorElements((e) {
        found = e.widget.key == target;
        return !found;
      });
      if (!found) continue;
      if (closing.dirty || closing.maps.state.session?.sourcePath != output) {
        throw StateError('Unexpected document state before close');
      }
      await press(LogicalKeyboardKey.enter, PhysicalKeyboardKey.enter);
      await _waitFor('close', () => !workspace.contains(closing));
      await _waitFor(
        'dismiss',
        () =>
            findWidget<Widget>(
              WidgetsBinding.instance.rootElement!,
              (w) => w.key == target,
            ) ==
            null,
      );
      return;
    }
    throw StateError('Close button unreachable');
  }

  await closeSaved();
  await press(LogicalKeyboardKey.keyO, PhysicalKeyboardKey.keyO, ctrl: true);
  await _waitFor(
    'open',
    () => workspace.active?.maps.state.session?.sourcePath == output,
  );
  final reopened = workspace.active!;
  if (!listEquals(
    bytes,
    const RawChkEncoder().encode(reopened.maps.state.session!.rawDocument),
  )) {
    throw StateError('Keyboard roundtrip failed');
  }
  await closeSaved();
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
  final assets = Platform.environment['M8_KEYBOARD_ASSETS'];
  final output = File('${folder.path}/키보드 제작.scx').absolute.path;
  if (assets != null && assets.isNotEmpty) {
    await JsonFileSettingsStore.forCurrentUser().writeString(
      'starcraftInstallationPath',
      assets,
    );
  }
  bootstrap(filePicker: _Picker(output));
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
    if (assets != null && assets.isNotEmpty) {
      current = 'keyboard';
      await _keyboard(host, output);
      results.add('keyboard');
    }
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
