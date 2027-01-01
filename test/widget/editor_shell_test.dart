import 'dart:async';
import '../fixtures/eud_project_workspace_fixture.dart';
import 'package:starcraft_map_editor/application/eud/eud_project_workspace.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starcraft_map_editor/app/app.dart';
import 'package:starcraft_map_editor/presentation/shell/editor_shell.dart';
import 'package:starcraft_map_editor/application/commands/editor_command_dispatcher.dart';
import 'package:starcraft_map_editor/application/documents/open_map_controller.dart';
import 'package:starcraft_map_editor/application/documents/save_map_controller.dart';
import 'package:starcraft_map_editor/application/editing/object_editing_controller.dart';
import 'package:starcraft_map_editor/application/editing/object_palette_controller.dart';
import 'package:starcraft_map_editor/application/editing/object_placement.dart';
import 'package:starcraft_map_editor/application/ports/starcraft_placement_catalog_gateway.dart';
import 'package:starcraft_map_editor/domain/placement/doodad_placement_recipe.dart';
import 'package:starcraft_map_editor/domain/placement/unit_placement_capability.dart';
import 'package:starcraft_map_editor/application/placement/placement_catalog_controller.dart';
import 'package:starcraft_map_editor/application/eud/eud_build_configuration.dart';
import 'package:starcraft_map_editor/application/eud/eud_build_controller.dart';
import 'package:starcraft_map_editor/application/eud/eud_source_controller.dart';
import 'package:starcraft_map_editor/application/layers/map_layer_controller.dart';
import 'package:starcraft_map_editor/application/operations/operation_progress.dart';
import 'package:starcraft_map_editor/application/operations/operation_progress_controller.dart';
import 'package:starcraft_map_editor/application/objects/object_sprite_atlas_loader.dart';
import 'package:starcraft_map_editor/application/ports/eud_build_gateway.dart';
import 'package:starcraft_map_editor/application/ports/eud_compiler_diagnostic_parser.dart';
import 'package:starcraft_map_editor/application/ports/eud_compiler_models.dart';
import 'package:starcraft_map_editor/application/ports/map_archive_gateway.dart';
import 'package:starcraft_map_editor/application/ports/eud_tool_inspector.dart';
import 'package:starcraft_map_editor/application/ports/directory_picker.dart';
import 'package:starcraft_map_editor/application/ports/map_file_picker.dart';
import 'package:starcraft_map_editor/application/ports/map_file_fingerprint_gateway.dart';
import 'package:starcraft_map_editor/application/ports/map_save_file_gateway.dart';
import 'package:starcraft_map_editor/application/ports/starcraft_data_asset_inspector.dart';
import 'package:starcraft_map_editor/application/ports/starcraft_tile_atlas_gateway.dart';
import 'package:starcraft_map_editor/application/ports/starcraft_object_atlas_gateway.dart';
import 'package:starcraft_map_editor/application/recent_projects/recent_projects_service.dart';
import 'package:starcraft_map_editor/application/settings/app_language_controller.dart';
import 'package:starcraft_map_editor/application/settings/starcraft_data_asset_settings_controller.dart';
import 'package:starcraft_map_editor/application/terrain/terrain_editing_controller.dart';
import 'package:starcraft_map_editor/application/terrain/terrain_tile_atlas_loader.dart';
import 'package:starcraft_map_editor/domain/chk/chk.dart';
import 'package:starcraft_map_editor/infrastructure/settings/in_memory_settings_store.dart';
import 'package:starcraft_map_editor/domain/diagnostics/editor_diagnostic.dart';
import 'package:starcraft_map_editor/infrastructure/compiler/euddraft_diagnostic_parser.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/map_canvas.dart';
import 'package:starcraft_map_editor/domain/placement/building_placement_box.dart';
import 'package:starcraft_map_editor/domain/placement/unit_collision_profile.dart';
import 'package:starcraft_map_editor/domain/placement/unit_placement_policy.dart';
import 'package:starcraft_map_editor/domain/placement/unit_resource_profile.dart';
import 'package:starcraft_map_editor/domain/placement/terrain_placement_snapshot.dart';
import 'package:starcraft_map_editor/application/ports/terrain_placement_snapshot_gateway.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/object_sprite_texture.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/object_sprite_texture_controller.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/terrain_tile_texture.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/terrain_tile_texture_controller.dart';

Future<void> _chooseCheckbox(
  WidgetTester tester,
  Finder target,
  String label,
) async {
  await tester.ensureVisible(target);
  final checkbox = tester.widget<CheckboxListTile>(target);
  final checked = (checkbox.title! as Text).data == label;
  if (checkbox.value != checked) {
    await tester.tap(target);
  }
  await tester.pumpAndSettle();
  expect(tester.widget<CheckboxListTile>(target).value, checked);
}

void main() {
  testWidgets(
    'Tab focus stays distinct from output selection across contrast changes',
    (tester) async {
      final platform = tester.binding.platformDispatcher;
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      await tester.pumpWidget(_createTestApp());
      await tester.pumpAndSettle();
      final output = find.byKey(const Key('output-tab-output'));
      final label = find.descendant(of: output, matching: find.byType(Text));
      final button = Focus.of(tester.element(label));
      button.requestFocus();
      await tester.pumpAndSettle();
      Color? outline(Finder tab) {
        final box = tester.widget<DecoratedBox>(
          find.descendant(
            of: tab,
            matching: find.byKey(const Key('contrast-focus-outline')),
          ),
        );
        return ((box.decoration as BoxDecoration).border as Border?)?.top.color;
      }

      expect(outline(output), isNull);
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        highContrast: true,
      );
      await tester.pumpAndSettle();
      expect(button.hasFocus, isTrue);
      expect(outline(output), Colors.yellow);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(outline(output), Colors.black);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(outline(output), isNull);
      expect(
        outline(find.byKey(const Key('output-tab-build-log'))),
        Colors.yellow,
      );
      platform.clearAccessibilityFeaturesTestValue();
      await tester.pumpAndSettle();
      expect(outline(find.byKey(const Key('output-tab-build-log'))), isNull);
    },
  );
  testWidgets('live contrast and DPI changes preserve the editor on return', (
    tester,
  ) async {
    final platform = tester.binding.platformDispatcher;
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    await tester.pumpWidget(_createTestApp());
    await tester.pumpAndSettle();
    final editor = tester.element(find.byType(Scaffold).first);
    final original = Theme.of(editor).colorScheme.surface;
    expect(original, isNot(Colors.black));
    for (final (scale, contrast) in [
      (1.0, true),
      (1.5, true),
      (2.0, true),
      (2.0, false),
      (1.5, false),
      (1.0, false),
    ]) {
      platform.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
        highContrast: contrast,
      );
      tester.view.devicePixelRatio = scale;
      tester.view.physicalSize = const Size(1280, 720) * scale;
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(Scaffold).first), same(editor));
      final media = MediaQuery.of(editor);
      expect(media.highContrast, contrast);
      expect(media.devicePixelRatio, scale);
      expect(media.size, const Size(1280, 720));
      final theme = Theme.of(editor);
      expect(theme.colorScheme.surface, contrast ? Colors.black : original);
      if (contrast) expect(theme.colorScheme.onSurface, Colors.white);
      for (final key in [
        'side-surface',
        'map-workspace',
        'output-surface',
        'status-surface',
      ]) {
        final panels = tester.widgetList<ColoredBox>(find.byKey(Key(key)));
        expect(panels, hasLength(key == 'side-surface' ? 2 : 1), reason: key);
        for (final panel in panels) {
          expect(
            panel.color,
            contrast ? Colors.black : isNot(Colors.black),
            reason: key,
          );
        }
      }
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets(
    'map navigation shortcuts preserve text selection and overlap menu chooses the explicit object',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = InMemorySettingsStore(),
          progress = OperationProgressController(),
          layers = MapLayerController();
      final extracted = _createExtractedMap();
      final maps = OpenMapController(
        archiveGateway: _FakeMapArchiveGateway(
          MapArchiveOpenResult.success(map: extracted),
        ),
        filePicker: _FakeMapFilePicker(extracted.sourcePath),
        fingerprintGateway: _FakeMapFileFingerprintGateway(),
        recentProjectsService: RecentProjectsService(settings),
        operationProgressController: progress,
      );
      addTearDown(maps.dispose);
      addTearDown(layers.dispose);
      addTearDown(progress.dispose);
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      await tester.pumpWidget(
        _createTestApp(
          openMapController: maps,
          mapLayerController: layers,
          settingsStore: settings,
          operationProgressController: progress,
        ),
      );
      await tester.tap(find.byKey(const Key('open-map-button')));
      await tester.pumpAndSettle();
      final before = maps.state.session!, depth = maps.editHistory.undoDepth;
      await tester.tap(find.byKey(const Key('map-layer-units')));
      await tester.pump();
      final secondary = await tester.startGesture(
        _mapPixelOffset(tester, pixelX: 64, pixelY: 64),
        buttons: kSecondaryMouseButton,
        kind: ui.PointerDeviceKind.mouse,
      );
      await secondary.up();
      await tester.pumpAndSettle();
      final choices = find.byType(PopupMenuItem<MapLayerObjectRef>);
      expect(choices, findsAtLeastNWidgets(2));
      final sprite = choices
          .evaluate()
          .map((e) => e.widget as PopupMenuItem<MapLayerObjectRef>)
          .firstWhere((v) => v.value!.layer == MapLayerType.sprites);
      await tester.tap(find.byWidget(sprite));
      await tester.pumpAndSettle();
      expect(layers.state.selection!.object.layer, MapLayerType.sprites);
      await _tapMapPixel(tester, pixelX: 64, pixelY: 64);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(layers.state.selections.length, 1);
      expect(layers.state.selection!.object.layer, MapLayerType.units);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('selection-search')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('selection-search')),
        'Terran Marine',
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(layers.state.selections.length, 1);
      final input = tester.widget<TextField>(
        find.byKey(const Key('selection-search')),
      );
      expect(input.controller!.selection.baseOffset, 0);
      expect(input.controller!.selection.extentOffset, 13);
      await tester.tap(find.byKey(const Key('selection-fit-map')));
      await tester.pumpAndSettle();
      expect(maps.state.session, same(before));
      expect(maps.editHistory.undoDepth, depth);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('shows the remaining build steps above a new epScript', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_createTestApp());
    await tester.tap(find.byKey(const Key('toolbar-new-eud-source')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('eud-build-steps')), findsOneWidget);
    expect(find.text('No map is open'), findsOneWidget);
    expect(find.text('Save it as a file to build'), findsOneWidget);
    expect(find.text('Finish the earlier steps first'), findsOneWidget);
    expect(find.text('The original map is never overwritten'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'EUD project tab retains a dirty project across map tab switches',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final fixture = EudWorkspaceFixture();
      addTearDown(fixture.dispose);
      await fixture.maps.open();
      await tester.pumpWidget(
        _createTestApp(
          openMapController: fixture.maps,
          eudProjectWorkspace: fixture.workspace,
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('triggers-tab')));
      await tester.tap(find.byKey(const Key('triggers-tab')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('trigger-add')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('briefing-tab')));
      await tester.tap(find.byKey(const Key('briefing-tab')));
      await tester.pumpAndSettle();
      expect(find.text('Add briefing'), findsOneWidget);
      expect(find.text('Add trigger'), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('eud-project-tab')));
      await tester.tap(find.byKey(const Key('eud-project-tab')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('eud-project-new')));
      await tester.pumpAndSettle();
      expect(fixture.projects.isDirty, isTrue);
      await tester.ensureVisible(find.byKey(const Key('map-document-tab')));
      await tester.tap(find.byKey(const Key('map-document-tab')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('eud-project-tab')));
      await tester.tap(find.byKey(const Key('eud-project-tab')));
      await tester.pumpAndSettle();
      expect(find.text('EUD Project • Unsaved'), findsOneWidget);
      expect(fixture.projects.project, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );
  for (final config in [
    (
      'Player Settings…',
      'players',
      'player-settings-apply',
      'player-settings-owner',
      'Human (6)',
      'OWNR',
      0,
      1,
      6,
      'Edit player settings',
    ),
    (
      'Force Settings…',
      'force-players',
      'force-apply',
      'force-assignment',
      'Assign to Force 2',
      'FORC',
      0,
      1,
      1,
      'Edit force settings',
    ),
    (
      'Force Settings…',
      'forces',
      'force-apply',
      'force-flag-1',
      '',
      'FORC',
      16,
      1,
      1,
      'Edit force settings',
    ),
    (
      'Unit Availability…',
      'availability-players',
      'availability-apply',
      'availability-player',
      'Player: allowed',
      'PUNI',
      0,
      228,
      1,
      'Edit unit availability',
    ),
    (
      'Upgrade Settings…',
      'upgrade-players',
      'upgrade-apply',
      '',
      '',
      'PUPx',
      0,
      61,
      5,
      'Edit upgrade settings',
    ),
    (
      'Tech Settings…',
      'tech-players',
      'tech-apply',
      'tech-researched',
      'Already researched',
      'PTEx',
      528,
      44,
      1,
      'Edit tech settings',
    ),
  ]) {
    final (
      menu,
      prefix,
      applyKey,
      fieldKey,
      option,
      section,
      offset,
      stride,
      value,
      undo,
    ) = config;
    testWidgets('$prefix copies one-based player or force ranges losslessly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = InMemorySettingsStore();
      final recent = RecentProjectsService(settings);
      final progress = OperationProgressController();
      final map = _createExtractedMap(includeMapInformation: true);
      final open = OpenMapController(
        archiveGateway: _FakeMapArchiveGateway(
          MapArchiveOpenResult.success(map: map),
        ),
        filePicker: _FakeMapFilePicker(map.sourcePath),
        fingerprintGateway: _FakeMapFileFingerprintGateway(),
        recentProjectsService: recent,
        operationProgressController: progress,
      );
      addTearDown(open.dispose);
      addTearDown(progress.dispose);
      await tester.pumpWidget(
        _createTestApp(
          openMapController: open,
          operationProgressController: progress,
          recentProjectsService: recent,
          settingsStore: settings,
        ),
      );
      await tester.tap(find.byKey(const Key('open-map-button')));
      await tester.pumpAndSettle();
      Future<void> choose(String key, String label) async {
        final target = find.byKey(Key(key));
        if (tester.widget(target) is CheckboxListTile) {
          await _chooseCheckbox(tester, target, label);
          return;
        }
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('File').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(menu));
      await tester.pumpAndSettle();
      if (prefix == 'upgrade-players' || prefix == 'tech-players') {
        await choose(
          prefix == 'upgrade-players' ? 'upgrade-player' : 'tech-player',
          'Player 1',
        );
      }
      if (prefix == 'forces') {
        await tester.ensureVisible(find.byKey(Key(fieldKey)));
        await tester.tap(find.byKey(Key(fieldKey)));
      } else if (prefix == 'upgrade-players') {
        final max = find.byWidgetPredicate(
          (w) => w is TextField && w.decoration?.labelText == 'Maximum level',
        );
        await tester.ensureVisible(max);
        await tester.enterText(max, '5');
      } else {
        await choose(fieldKey, option);
      }
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(Key('$prefix-bulk')));
      await tester.tap(find.byKey(Key('$prefix-bulk')));
      await tester.pumpAndSettle();
      Future<void> copy(String range) async {
        await tester.ensureVisible(find.byKey(Key('$prefix-range')));
        await tester.enterText(find.byKey(Key('$prefix-range')), range);
        await tester.ensureVisible(find.byKey(Key('$prefix-copy')));
        await tester.tap(find.byKey(Key('$prefix-copy')));
        await tester.pumpAndSettle();
      }

      await copy('0, 2');
      expect(find.textContaining('IDs must be between 1'), findsOneWidget);
      await copy('9');
      expect(find.textContaining('IDs must be between'), findsOneWidget);
      await copy('2-3');
      expect(open.state.session!.isDirty, isFalse);
      final expected = open.state.session!.rawDocument.sections
          .firstWhere((s) => s.name == section)
          .payload;
      for (var i = 0; i < 3; i++) {
        expected[offset + stride * i] = value;
      }
      await tester.tap(find.byKey(Key(applyKey)));
      await tester.pumpAndSettle();
      expect(
        open.state.session!.rawDocument.sections
            .firstWhere((s) => s.name == section)
            .payload,
        expected,
      );
      await tester.tap(find.text('Undo: $undo'));
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isFalse);
      await tester.tap(find.text('Redo: $undo'));
      await tester.pumpAndSettle();
      expect(
        open.state.session!.rawDocument.sections
            .firstWhere((s) => s.name == section)
            .payload,
        expected,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Units and Availability share unit selection without losing drafts',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = InMemorySettingsStore();
      final recent = RecentProjectsService(settings);
      final progress = OperationProgressController();
      final map = _createExtractedMap(includeMapInformation: true);
      final open = OpenMapController(
        archiveGateway: _FakeMapArchiveGateway(
          MapArchiveOpenResult.success(map: map),
        ),
        filePicker: _FakeMapFilePicker(map.sourcePath),
        fingerprintGateway: _FakeMapFileFingerprintGateway(),
        recentProjectsService: recent,
        operationProgressController: progress,
      );
      addTearDown(open.dispose);
      addTearDown(progress.dispose);
      await tester.pumpWidget(
        _createTestApp(
          openMapController: open,
          operationProgressController: progress,
          recentProjectsService: recent,
          settingsStore: settings,
        ),
      );
      await tester.tap(find.byKey(const Key('open-map-button')));
      await tester.pumpAndSettle();
      final original = open.state.session!.rawDocument;
      await tester.tap(find.byKey(const Key('map-settings-tab')));
      await tester.pumpAndSettle();
      Future<void> tab(String name) async {
        final target = find.widgetWithText(Tab, name);
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<void> select(String key, int value) async {
        final widget = tester.widget(find.byKey(Key(key)));
        if (widget is CheckboxListTile) {
          widget.onChanged!(value == 1);
        } else {
          (widget as DropdownButton<int>).onChanged!(value);
        }
        await tester.pumpAndSettle();
      }

      int? selected(String key) {
        final widget = tester.widget(find.byKey(Key(key)));
        return widget is CheckboxListTile
            ? (widget.value == true ? 1 : 0)
            : (widget as DropdownButton<int>).value;
      }

      final hp = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == 'Hit points',
      );
      await tab('Units');
      await select('unit-settings-unit', 1);
      await tester.ensureVisible(hp);
      await tester.enterText(hp, '77');
      await tester.pumpAndSettle();
      // First visit must inherit the already-selected unit.
      await tab('Availability');
      expect(selected('availability-unit'), 1);
      await select('availability-player-selection', 2);
      await select('availability-global', 1);
      await select('availability-unit', 7);
      await tab('Units');
      expect(selected('unit-settings-unit'), 7);
      await select('unit-settings-unit', 1);
      expect(tester.widget<TextField>(hp).controller!.text, '77');
      await tab('Availability');
      expect(selected('availability-unit'), 1);
      expect(selected('availability-player-selection'), 2);
      expect(selected('availability-global'), 1);
      expect(identical(open.state.session!.rawDocument, original), isTrue);
      expect(open.state.session!.isDirty, isFalse);
      await tester.tap(find.byKey(const Key('map-settings-close')));
      await tester.pumpAndSettle();
      expect(find.text('Discard unapplied settings?'), findsOneWidget);
      await tester.tap(find.text('Discard and close'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('map-settings-tab')));
      await tester.pumpAndSettle();
      await tab('Availability');
      expect(selected('availability-unit'), 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'map settings tabs preserve drafts and guard cross-tab changes and close',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = InMemorySettingsStore();
      final recent = RecentProjectsService(settings);
      final progress = OperationProgressController();
      final map = _createExtractedMap(
        includeMapInformation: true,
        activeP8: true,
        unitOwner: 12,
      );
      final open = OpenMapController(
        archiveGateway: _FakeMapArchiveGateway(
          MapArchiveOpenResult.success(map: map),
        ),
        filePicker: _FakeMapFilePicker(map.sourcePath),
        fingerprintGateway: _FakeMapFileFingerprintGateway(),
        recentProjectsService: recent,
        operationProgressController: progress,
      );
      addTearDown(open.dispose);
      addTearDown(progress.dispose);
      await tester.pumpWidget(
        _createTestApp(
          openMapController: open,
          operationProgressController: progress,
          recentProjectsService: recent,
          settingsStore: settings,
        ),
      );
      await tester.tap(find.byKey(const Key('open-map-button')));
      await tester.pumpAndSettle();
      Future<void> tab(String name) async {
        final target = find.widgetWithText(Tab, name);
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Finder energy() => find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == 'Energy cost',
      );
      Future<void> enterEnergy(String text) async {
        await tester.ensureVisible(energy());
        await tester.enterText(energy(), text);
        await tester.pumpAndSettle();
      }

      Future<void> openSettings() async {
        await tester.ensureVisible(find.byKey(const Key('map-settings-tab')));
        await tester.tap(find.byKey(const Key('map-settings-tab')));
        await tester.pumpAndSettle();
      }

      await openSettings();
      for (final name in [
        'Players',
        'Forces',
        'Units',
        'Availability',
        'Upgrades',
        'Tech',
        'Map',
      ]) {
        await tab(name);
      }
      await tester.enterText(
        find.byKey(const Key('map-information-title')),
        'Draft map title',
      );
      await tester.pumpAndSettle();
      await tab('Tech');
      await enterEnergy('100');
      await tester.tap(find.byKey(const Key('map-document-tab')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tech-apply')), findsNothing);
      await openSettings();
      expect(tester.widget<TextField>(energy()).controller!.text, '100');
      await tester.tap(find.byKey(const Key('output-tab-problems')));
      await tester.pumpAndSettle();
      final point = find.text('(64, 64)');
      await tester.ensureVisible(point);
      await tester.tap(point);
      await tester.pumpAndSettle();
      final target = tester
          .widget<MapCanvas>(find.byType(MapCanvas))
          .navigationTarget!;
      expect((target.left, target.top), (64, 64));
      final jump = find.byKey(const Key('diagnostic-player-7'));
      await tester.ensureVisible(jump);
      await tester.tap(jump);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<DropdownButton<int>>(
              find.byKey(const Key('player-settings-player')),
            )
            .value,
        7,
      );
      expect(open.state.session!.isDirty, isFalse);
      await tab('Tech');
      expect(tester.widget<TextField>(energy()).controller!.text, '100');
      await tab('Map');
      expect(find.text('Draft map title'), findsOneWidget);
      expect(open.state.session!.isDirty, isFalse);
      await tester.tap(find.byKey(const Key('map-information-apply')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Undo: Edit map information'));
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isFalse);
      await tester.tap(find.text('Redo: Edit map information'));
      await tester.pumpAndSettle();
      await tab('Players');
      expect(find.byKey(const Key('settings-reload')), findsNothing);
      await tab('Tech');
      expect(find.byKey(const Key('settings-reload')), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('tech-apply')))
            .onPressed,
        isNull,
      );
      expect(tester.widget<TextField>(energy()).controller!.text, '100');
      await tester.tap(find.byKey(const Key('settings-reload')));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(energy()).controller!.text, '0');
      await enterEnergy('200');
      await tester.tap(find.byKey(const Key('tech-apply')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Undo: Edit tech settings'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(energy()).controller!.text, '0');
      await tester.tap(find.text('Redo: Edit tech settings'));
      await tester.pumpAndSettle();
      await enterEnergy('300');
      tester.view.physicalSize = const Size(900, 700);
      await tester.pumpAndSettle();
      await tab('Map');
      await tester.tap(find.byKey(const Key('map-settings-close')));
      await tester.pumpAndSettle();
      expect(find.text('Discard unapplied settings?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      await tab('Tech');
      expect(tester.widget<TextField>(energy()).controller!.text, '300');
      await tester.tap(find.byKey(const Key('map-settings-close')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard and close'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-settings-close')), findsNothing);
      final costs = open.state.session!.rawDocument.sections
          .firstWhere((s) => s.name == 'TECx')
          .payload;
      expect(costs[308], 200);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'bulk tech copies keep other player and map state drafts out of scope',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = InMemorySettingsStore();
      final recent = RecentProjectsService(settings);
      final progress = OperationProgressController();
      final map = _createExtractedMap(includeMapInformation: true);
      final open = OpenMapController(
        archiveGateway: _FakeMapArchiveGateway(
          MapArchiveOpenResult.success(map: map),
        ),
        filePicker: _FakeMapFilePicker(map.sourcePath),
        fingerprintGateway: _FakeMapFileFingerprintGateway(),
        recentProjectsService: recent,
        operationProgressController: progress,
      );
      addTearDown(open.dispose);
      addTearDown(progress.dispose);
      await tester.pumpWidget(
        _createTestApp(
          openMapController: open,
          operationProgressController: progress,
          recentProjectsService: recent,
          settingsStore: settings,
        ),
      );
      await tester.tap(find.byKey(const Key('open-map-button')));
      await tester.pumpAndSettle();
      Future<void> choose(String key, String label) async {
        final target = find.byKey(Key('tech-$key'));
        if (tester.widget(target) is CheckboxListTile) {
          await _chooseCheckbox(tester, target, label);
          return;
        }
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('File').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tech Settings…'));
      await tester.pumpAndSettle();
      final energy = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == 'Energy cost',
      );
      await tester.ensureVisible(energy);
      await tester.enterText(energy, '100');
      await choose('researched', 'Already researched');
      await choose('player', 'Player 1');
      await choose('available', 'Available');
      await choose('player', 'Player 2');
      await choose('researched', 'Already researched');
      await tester.ensureVisible(find.byKey(const Key('tech-bulk')));
      await tester.tap(find.byKey(const Key('tech-bulk')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('tech-range')));
      await tester.enterText(find.byKey(const Key('tech-range')), '1-2');
      await tester.ensureVisible(find.byKey(const Key('tech-copy')));
      await tester.tap(find.byKey(const Key('tech-copy')));
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isFalse);
      final expected =
          open.state.session!.rawDocument.sections
              .firstWhere((s) => s.name == 'PTEx')
              .payload
            ..[1100] = 1
            ..[0] = 1
            ..[572] = 1
            ..[573] = 1
            ..[574] = 1;
      await tester.tap(find.byKey(const Key('tech-apply')));
      await tester.pumpAndSettle();
      expect(
        open.state.session!.rawDocument.sections
            .firstWhere((s) => s.name == 'PTEx')
            .payload,
        expected,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final config in [
    (
      'Unit Settings…',
      'unit-settings',
      'unit-settings',
      'Shields',
      'UNIx',
      1140,
      2,
      'Edit unit settings',
    ),
    (
      'Unit Settings…',
      'weapon-settings',
      'unit-settings',
      'Base damage',
      'UNIx',
      3648,
      2,
      'Edit unit settings',
    ),
    (
      'Unit Availability…',
      'availability',
      'availability',
      '',
      'PUNI',
      2736,
      1,
      'Edit unit availability',
    ),
    (
      'Upgrade Settings…',
      'upgrade',
      'upgrade',
      'Base gas cost',
      'UPGx',
      306,
      2,
      'Edit upgrade settings',
    ),
    (
      'Tech Settings…',
      'tech',
      'tech',
      'Energy cost',
      'TECx',
      308,
      2,
      'Edit tech settings',
    ),
  ]) {
    final (
      menu,
      prefix,
      applyPrefix,
      label,
      sectionName,
      offset,
      width,
      undoLabel,
    ) = config;
    testWidgets('$prefix bulk copies preserve exact bytes cancel and undo', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = InMemorySettingsStore();
      final recent = RecentProjectsService(settings);
      final progress = OperationProgressController();
      final map = _createExtractedMap(includeMapInformation: true);
      final open = OpenMapController(
        archiveGateway: _FakeMapArchiveGateway(
          MapArchiveOpenResult.success(map: map),
        ),
        filePicker: _FakeMapFilePicker(map.sourcePath),
        fingerprintGateway: _FakeMapFileFingerprintGateway(),
        recentProjectsService: recent,
        operationProgressController: progress,
      );
      addTearDown(open.dispose);
      addTearDown(progress.dispose);
      await tester.pumpWidget(
        _createTestApp(
          openMapController: open,
          operationProgressController: progress,
          recentProjectsService: recent,
          settingsStore: settings,
        ),
      );
      await tester.tap(find.byKey(const Key('open-map-button')));
      await tester.pumpAndSettle();
      Future<void> showSettings() async {
        await tester.tap(find.text('File').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(menu));
        await tester.pumpAndSettle();
      }

      Future<void> editSource() async {
        if (prefix == 'availability') {
          final target = find.byKey(const Key('availability-global'));
          await _chooseCheckbox(tester, target, 'Default: allowed');
        } else {
          final target = find.byWidgetPredicate(
            (w) => w is TextField && w.decoration?.labelText == label,
          );
          await tester.ensureVisible(target);
          await tester.enterText(target, '5');
        }
        await tester.pumpAndSettle();
      }

      Future<void> copy(String ids) async {
        await tester.ensureVisible(find.byKey(Key('$prefix-range')));
        await tester.enterText(find.byKey(Key('$prefix-range')), ids);
        await tester.ensureVisible(find.byKey(Key('$prefix-copy')));
        await tester.tap(find.byKey(Key('$prefix-copy')));
        await tester.pumpAndSettle();
      }

      Future<void> prepare() async {
        await editSource();
        await tester.ensureVisible(find.byKey(Key('$prefix-bulk')));
        await tester.tap(find.byKey(Key('$prefix-bulk')));
        await tester.pumpAndSettle();
        await copy('1, 9999');
        expect(find.textContaining('IDs must be between'), findsOneWidget);
        await copy('1-2');
        expect(open.state.session!.isDirty, isFalse);
      }

      await showSettings();
      await tester.enterText(find.byKey(Key('$prefix-search')), 'not found');
      await tester.pumpAndSettle();
      expect(find.textContaining('No matching IDs'), findsOneWidget);
      expect(open.state.session!.isDirty, isFalse);
      await tester.enterText(find.byKey(Key('$prefix-search')), '#0');
      await tester.pumpAndSettle();
      await prepare();
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isFalse);
      await showSettings();
      await prepare();
      final source = open.state.session!.rawDocument.sections
          .firstWhere((s) => s.name == sectionName)
          .payload;
      final expected = source.toList();
      for (var id = 0; id < 3; id++) {
        expected[offset + id * width] = prefix == 'availability' ? 1 : 5;
      }
      await tester.tap(find.byKey(Key('$applyPrefix-apply')));
      await tester.pumpAndSettle();
      expect(
        open.state.session!.rawDocument.sections
            .firstWhere((s) => s.name == sectionName)
            .payload,
        expected,
      );
      expect(open.state.session!.isDirty, isTrue);
      await tester.tap(find.text('Undo: $undoLabel'));
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isFalse);
      await tester.tap(find.text('Redo: $undoLabel'));
      await tester.pumpAndSettle();
      expect(
        open.state.session!.rawDocument.sections
            .firstWhere((s) => s.name == sectionName)
            .payload,
        expected,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tech settings preserve drafts defaults unknown flags and undo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = InMemorySettingsStore();
    final recent = RecentProjectsService(settings);
    final progress = OperationProgressController();
    final map = _createExtractedMap(includeMapInformation: true);
    final open = OpenMapController(
      archiveGateway: _FakeMapArchiveGateway(
        MapArchiveOpenResult.success(map: map),
      ),
      filePicker: _FakeMapFilePicker(map.sourcePath),
      fingerprintGateway: _FakeMapFileFingerprintGateway(),
      recentProjectsService: recent,
      operationProgressController: progress,
    );
    addTearDown(open.dispose);
    addTearDown(progress.dispose);
    await tester.pumpWidget(
      _createTestApp(
        openMapController: open,
        operationProgressController: progress,
        recentProjectsService: recent,
        settingsStore: settings,
      ),
    );
    await tester.tap(find.byKey(const Key('open-map-button')));
    await tester.pumpAndSettle();
    Future<void> showTech() async {
      await tester.tap(find.text('File').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tech Settings…'));
      await tester.pumpAndSettle();
    }

    Future<void> choose(String key, String label) async {
      final target = find.byKey(Key('tech-$key'));
      if (tester.widget(target) is CheckboxListTile) {
        await _chooseCheckbox(tester, target, label);
        return;
      }
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    Finder field(String label) => find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.labelText == label,
    );
    Future<void> enter(String label, String value) async {
      final target = field(label);
      await tester.ensureVisible(target);
      await tester.enterText(target, value);
      await tester.pumpAndSettle();
    }

    await showTech();
    await enter('Mineral cost', '100');
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isFalse);
    await showTech();
    await enter('Mineral cost', '100');
    await choose('selection', 'Lockdown (Tech #1)');
    await enter('Energy cost', '65536');
    await tester.tap(find.byKey(const Key('tech-apply')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tech-error')), findsOneWidget);
    expect(open.state.session!.isDirty, isFalse);
    await enter('Energy cost', '250');
    await choose('researched', 'Already researched');
    expect(
      find.text('Effective state: available no, researched yes'),
      findsOneWidget,
    );
    await choose('player', 'Player 1');
    await choose('inherit', 'Inherit map settings');
    expect(
      find.text('Effective state: available no, researched yes'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<CheckboxListTile>(find.byKey(const Key('tech-researched')))
          .onChanged,
      isNull,
    );
    await tester.tap(find.byKey(const Key('tech-apply')));
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isTrue);
    await tester.tap(find.text('Undo: Edit tech settings'));
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isFalse);
    await tester.tap(find.text('Redo: Edit tech settings'));
    await tester.pumpAndSettle();
    await choose('selection', 'Stim Packs (Tech #0)');
    expect(find.widgetWithText(TextFormField, '100'), findsOneWidget);
    await choose('useDefault', 'Use game defaults');
    expect(tester.widget<TextField>(field('Mineral cost')).enabled, isFalse);
    await tester.tap(find.byKey(const Key('tech-apply')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '100'), findsOneWidget);
    await choose('selection', 'EMP Shockwave (Tech #2)');
    expect(
      find.text('Effective state: unknown (stored flag preserved)'),
      findsOneWidget,
    );
    expect(find.text('Stored flag 7 (preserved)'), findsOneWidget);
    await choose('player', 'Player 9 (read-only)');
    expect(
      tester
          .widget<CheckboxListTile>(find.byKey(const Key('tech-inherit')))
          .onChanged,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'upgrade settings validate levels and preserve drafts defaults and undo',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = InMemorySettingsStore();
      final recent = RecentProjectsService(settings);
      final progress = OperationProgressController();
      final map = _createExtractedMap(includeMapInformation: true);
      final open = OpenMapController(
        archiveGateway: _FakeMapArchiveGateway(
          MapArchiveOpenResult.success(map: map),
        ),
        filePicker: _FakeMapFilePicker(map.sourcePath),
        fingerprintGateway: _FakeMapFileFingerprintGateway(),
        recentProjectsService: recent,
        operationProgressController: progress,
      );
      addTearDown(open.dispose);
      addTearDown(progress.dispose);
      await tester.pumpWidget(
        _createTestApp(
          openMapController: open,
          operationProgressController: progress,
          recentProjectsService: recent,
          settingsStore: settings,
        ),
      );
      await tester.tap(find.byKey(const Key('open-map-button')));
      await tester.pumpAndSettle();
      Future<void> showUpgrades() async {
        await tester.tap(find.text('File').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Upgrade Settings…'));
        await tester.pumpAndSettle();
      }

      Future<void> choose(String key, String label) async {
        final target = find.byKey(Key('upgrade-$key'));
        if (tester.widget(target) is CheckboxListTile) {
          await _chooseCheckbox(tester, target, label);
          return;
        }
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }

      Finder field(String label) => find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == label,
      );
      Future<void> enter(String label, String value) async {
        final target = field(label);
        await tester.ensureVisible(target);
        await tester.enterText(target, value);
        await tester.pumpAndSettle();
      }

      await showUpgrades();
      await enter('Base mineral cost', '100');
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isFalse);
      await showUpgrades();
      await enter('Base mineral cost', '100');
      await choose('selection', 'Terran Vehicle Plating (Upgrade #1)');
      await enter('Base gas cost', '250');
      await enter('Maximum level', '3');
      await enter('Starting level', '4');
      await tester.tap(find.byKey(const Key('upgrade-apply')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('starting level must not exceed'),
        findsOneWidget,
      );
      expect(open.state.session!.isDirty, isFalse);
      await enter('Starting level', '2');
      await choose('player', 'Player 1');
      await choose('inherit', 'Inherit map levels');
      expect(
        find.text('Effective levels: 2 / 3 (start / maximum)'),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(field('Starting level')).enabled,
        isFalse,
      );
      await tester.tap(find.byKey(const Key('upgrade-apply')));
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isTrue);
      await tester.tap(find.text('Undo: Edit upgrade settings'));
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isFalse);
      await tester.tap(find.text('Redo: Edit upgrade settings'));
      await tester.pumpAndSettle();
      await choose('selection', 'Terran Infantry Armor (Upgrade #0)');
      expect(find.widgetWithText(TextFormField, '100'), findsOneWidget);
      await choose('useDefault', 'Use game defaults');
      expect(
        tester.widget<TextField>(field('Base mineral cost')).enabled,
        isFalse,
      );
      await tester.tap(find.byKey(const Key('upgrade-apply')));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextFormField, '100'), findsOneWidget);
      await choose('player', 'Player 9 (read-only)');
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(const Key('upgrade-inherit')))
            .onChanged,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'unit availability preserves drafts and supports inheritance and undo',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = InMemorySettingsStore();
      final recent = RecentProjectsService(settings);
      final progress = OperationProgressController();
      final map = _createExtractedMap(includeMapInformation: true);
      final open = OpenMapController(
        archiveGateway: _FakeMapArchiveGateway(
          MapArchiveOpenResult.success(map: map),
        ),
        filePicker: _FakeMapFilePicker(map.sourcePath),
        fingerprintGateway: _FakeMapFileFingerprintGateway(),
        recentProjectsService: recent,
        operationProgressController: progress,
      );
      addTearDown(open.dispose);
      addTearDown(progress.dispose);
      await tester.pumpWidget(
        _createTestApp(
          openMapController: open,
          operationProgressController: progress,
          recentProjectsService: recent,
          settingsStore: settings,
        ),
      );
      await tester.tap(find.byKey(const Key('open-map-button')));
      await tester.pumpAndSettle();
      Future<void> showAvailability() async {
        await tester.tap(find.text('File').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Unit Availability…'));
        await tester.pumpAndSettle();
      }

      Future<void> choose(String key, String label) async {
        final target = find.byKey(Key('availability-$key'));
        if (tester.widget(target) is CheckboxListTile) {
          await _chooseCheckbox(tester, target, label);
          return;
        }
        await tester.tap(find.byKey(Key('availability-$key')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }

      await showAvailability();
      await choose('global', 'Default: allowed');
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isFalse);
      await showAvailability();
      await choose('global', 'Default: allowed');
      await choose('inherit', 'Inherit map default');
      expect(find.text('Effective availability: allowed'), findsOneWidget);
      expect(
        tester
            .widget<CheckboxListTile>(
              find.byKey(const Key('availability-player')),
            )
            .onChanged,
        isNull,
      );
      await choose('player-selection', 'Player 2');
      await choose('player', 'Player: allowed');
      await tester.tap(find.byKey(const Key('availability-apply')));
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isTrue);
      await tester.tap(find.text('Undo: Edit unit availability'));
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isFalse);
      await tester.tap(find.text('Redo: Edit unit availability'));
      await tester.pumpAndSettle();
      expect(find.text('Effective availability: allowed'), findsOneWidget);
      await choose('player-selection', 'Player 9 (read-only)');
      expect(
        tester
            .widget<CheckboxListTile>(
              find.byKey(const Key('availability-inherit')),
            )
            .onChanged,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('unit settings validate and preserve drafts, defaults and undo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = InMemorySettingsStore();
    final recent = RecentProjectsService(settings);
    final progress = OperationProgressController();
    final map = _createExtractedMap(includeMapInformation: true);
    final open = OpenMapController(
      archiveGateway: _FakeMapArchiveGateway(
        MapArchiveOpenResult.success(map: map),
      ),
      filePicker: _FakeMapFilePicker(map.sourcePath),
      fingerprintGateway: _FakeMapFileFingerprintGateway(),
      recentProjectsService: recent,
      operationProgressController: progress,
    );
    addTearDown(open.dispose);
    addTearDown(progress.dispose);
    await tester.pumpWidget(
      _createTestApp(
        openMapController: open,
        operationProgressController: progress,
        recentProjectsService: recent,
        settingsStore: settings,
      ),
    );
    await tester.tap(find.byKey(const Key('open-map-button')));
    await tester.pumpAndSettle();
    Future<void> showUnits() async {
      await tester.tap(find.text('File').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unit Settings…'));
      await tester.pumpAndSettle();
    }

    Finder field(String label) => find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.labelText == label,
    );
    Future<void> enter(String label, String text) async {
      final target = field(label);
      await tester.ensureVisible(target);
      await tester.enterText(target, text);
      await tester.pumpAndSettle();
    }

    await showUnits();
    await enter('Hit points', '40');
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isFalse);
    await showUnits();
    await enter('Unit name (empty = game name)', 'Custom marine');
    final selector = find.byKey(const Key('unit-settings-unit'));
    expect(tester.widget<DropdownButton<int>>(selector).items, hasLength(228));
    expect(find.text('Custom marine (Unit #0)'), findsNWidgets(2));
    await tester.ensureVisible(find.byKey(const Key('unit-settings-search')));
    await tester.enterText(
      find.byKey(const Key('unit-settings-search')),
      'Terran Ghost',
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButton<int>>(selector)
          .items!
          .map((item) => item.value),
      [1],
    );
    await tester.enterText(find.byKey(const Key('unit-settings-search')), '');
    await tester.pumpAndSettle();
    await enter('Hit points', '0.1');
    await tester.tap(find.byKey(const Key('unit-settings-apply')));
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isFalse);
    expect(find.textContaining('multiple of 1/256'), findsOneWidget);
    await enter('Hit points', '100.5');
    await tester.ensureVisible(find.byKey(const Key('unit-settings-unit')));
    await tester.tap(find.byKey(const Key('unit-settings-unit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terran Ghost (Unit #1)').last);
    await tester.pumpAndSettle();
    await enter('Shields', '300');
    await enter('Base damage', '200');
    await enter('Damage per upgrade', '15');
    await tester.tap(find.byKey(const Key('unit-settings-apply')));
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isTrue);
    await tester.tap(find.text('Undo: Edit unit settings'));
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isFalse);
    await tester.tap(find.text('Redo: Edit unit settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(field('Shields'));
    expect(find.widgetWithText(TextFormField, '300'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('unit-settings-restore')));
    await tester.tap(find.byKey(const Key('unit-settings-restore')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field('Shields')).enabled, isFalse);
    await tester.tap(find.byKey(const Key('unit-settings-apply')));
    await tester.pumpAndSettle();
    final payload = open.state.session!.rawDocument.sections
        .firstWhere((s) => s.name == 'UNIx')
        .payload;
    expect(payload[1], 1);
    expect(
      ByteData.sublistView(
        Uint8List.fromList(payload),
      ).getUint16(1142, Endian.little),
      300,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('force settings apply drafts atomically and undo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = InMemorySettingsStore();
    final recent = RecentProjectsService(settings);
    final progress = OperationProgressController();
    final map = _createExtractedMap(includeMapInformation: true);
    final open = OpenMapController(
      archiveGateway: _FakeMapArchiveGateway(
        MapArchiveOpenResult.success(map: map),
      ),
      filePicker: _FakeMapFilePicker(map.sourcePath),
      fingerprintGateway: _FakeMapFileFingerprintGateway(),
      recentProjectsService: recent,
      operationProgressController: progress,
    );
    addTearDown(open.dispose);
    addTearDown(progress.dispose);
    await tester.pumpWidget(
      _createTestApp(
        openMapController: open,
        operationProgressController: progress,
        recentProjectsService: recent,
        settingsStore: settings,
      ),
    );
    await tester.tap(find.byKey(const Key('open-map-button')));
    await tester.pumpAndSettle();
    Future<void> showForces() async {
      await tester.tap(find.text('File').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Force Settings…'));
      await tester.pumpAndSettle();
    }

    await showForces();
    await tester.enterText(find.byKey(const Key('force-name')), 'discarded');
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isFalse);
    await showForces();
    await tester.enterText(find.byKey(const Key('force-name')), 'First force');
    await tester.tap(find.byKey(const Key('force-flag-4')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('force-assignment')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assign to Force 3').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('force-selection')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Force 2').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('force-name')), 'Second force');
    await tester.tap(find.byKey(const Key('force-apply')));
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isTrue);
    expect(
      open.state.session!.rawDocument.sections
          .firstWhere((s) => s.name == 'FORC')
          .payload
          .first,
      2,
    );
    await tester.tap(find.text('Undo: Edit force settings'));
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isFalse);
    await tester.tap(find.text('Redo: Edit force settings'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('force-name')))
          .controller!
          .text,
      'Second force',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'player settings preserve drafts across slots and undo applied changes',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = InMemorySettingsStore();
      final recent = RecentProjectsService(settings);
      final progress = OperationProgressController();
      final map = _createExtractedMap(includeMapInformation: true);
      final open = OpenMapController(
        archiveGateway: _FakeMapArchiveGateway(
          MapArchiveOpenResult.success(map: map),
        ),
        filePicker: _FakeMapFilePicker(map.sourcePath),
        fingerprintGateway: _FakeMapFileFingerprintGateway(),
        recentProjectsService: recent,
        operationProgressController: progress,
      );
      addTearDown(open.dispose);
      addTearDown(progress.dispose);
      await tester.pumpWidget(
        _createTestApp(
          openMapController: open,
          operationProgressController: progress,
          recentProjectsService: recent,
          settingsStore: settings,
        ),
      );
      await tester.tap(find.byKey(const Key('open-map-button')));
      await tester.pumpAndSettle();
      Future<void> showSettings() async {
        await tester.tap(find.text('File').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Player Settings…'));
        await tester.pumpAndSettle();
      }

      Future<void> choose(String field, String label) async {
        await tester.tap(find.byKey(Key('player-settings-$field')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }

      await showSettings();
      await choose('owner', 'Human (6)');
      expect(open.state.session!.isDirty, isFalse);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      await showSettings();
      expect(
        tester
            .widget<DropdownButton<int>>(
              find.byKey(const Key('player-settings-owner')),
            )
            .value,
        0,
      );
      await choose('owner', 'Human (6)');
      await choose('player', 'Player 2');
      await choose('race', 'Protoss (2)');
      await tester.tap(find.byKey(const Key('player-settings-apply')));
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isTrue);
      expect(
        find.textContaining('Player 1 has no start location'),
        findsWidgets,
      );
      await tester.tap(find.text('Undo: Edit player settings'));
      await tester.pumpAndSettle();
      expect(open.state.session!.isDirty, isFalse);
      await tester.tap(find.text('Redo: Edit player settings'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<DropdownButton<int>>(
              find.byKey(const Key('player-settings-race')),
            )
            .value,
        2,
      );
      await choose('player', 'Player 9 (read-only)');
      expect(
        tester
            .widget<DropdownButton<int>>(
              find.byKey(const Key('player-settings-owner')),
            )
            .onChanged,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('map information drafts cancel and applied text supports undo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = InMemorySettingsStore();
    final recent = RecentProjectsService(settings);
    final progress = OperationProgressController();
    final map = _createExtractedMap(includeMapInformation: true);
    final open = OpenMapController(
      archiveGateway: _FakeMapArchiveGateway(
        MapArchiveOpenResult.success(map: map),
      ),
      filePicker: _FakeMapFilePicker(map.sourcePath),
      fingerprintGateway: _FakeMapFileFingerprintGateway(),
      recentProjectsService: recent,
      operationProgressController: progress,
    );
    addTearDown(open.dispose);
    addTearDown(progress.dispose);
    await tester.pumpWidget(
      _createTestApp(
        openMapController: open,
        operationProgressController: progress,
        recentProjectsService: recent,
        settingsStore: settings,
      ),
    );
    await tester.tap(find.byKey(const Key('open-map-button')));
    await tester.pumpAndSettle();
    Future<void> showInfo() async {
      await tester.tap(find.text('File').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Map Information…'));
      await tester.pumpAndSettle();
    }

    await showInfo();
    await tester.enterText(
      find.byKey(const Key('map-information-title')),
      'Discard me',
    );
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isFalse);
    await showInfo();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('map-information-title')))
          .controller!
          .text,
      'Existing',
    );
    await tester.enterText(
      find.byKey(const Key('map-information-title')),
      '새 맵',
    );
    await tester.enterText(
      find.byKey(const Key('map-information-description')),
      '설명',
    );
    await tester.tap(find.byKey(const Key('map-information-apply')));
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isTrue);
    await tester.tap(find.text('Undo: Edit map information'));
    await tester.pumpAndSettle();
    expect(open.state.session!.isDirty, isFalse);
    await tester.tap(find.text('Redo: Edit map information'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('map-information-title')))
          .controller!
          .text,
      '새 맵',
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('renders the desktop editor shell', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_createTestApp());
    await tester.pump();

    expect(find.byKey(const Key('editor-shell')), findsOneWidget);
    expect(find.byKey(const Key('map-workspace')), findsOneWidget);
    expect(find.text('StarCraft Map Editor'), findsOneWidget);
    expect(find.text('Project / Layers'), findsOneWidget);
    expect(find.text('Inspector'), findsOneWidget);
    expect(find.byKey(const Key('output-tab-problems')), findsOneWidget);
    expect(find.text('Open a map to begin'), findsOneWidget);
    expect(find.text('Windows • SC:R • Assets not configured'), findsOneWidget);
  });

  testWidgets('configures StarCraft assets and exposes missing diagnostics', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final settings = InMemorySettingsStore();
    final assetController = StarCraftDataAssetSettingsController(
      settingsStore: settings,
      directoryPicker: const _FakeDirectoryPicker(
        r'C:\Program Files (x86)\StarCraft',
      ),
      inspector: const _FakeStarCraftDataAssetInspector(ready: false),
    );
    addTearDown(assetController.dispose);

    await tester.pumpWidget(
      _createTestApp(
        settingsStore: settings,
        starCraftDataAssetSettingsController: assetController,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('starcraft-asset-environment-status')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('starcraft-asset-settings-dialog')),
      findsOneWidget,
    );
    expect(find.text('Not configured'), findsOneWidget);

    await tester.tap(find.byKey(const Key('starcraft-assets-choose')));
    await tester.pumpAndSettle();

    expect(find.text(r'C:\Program Files (x86)\StarCraft'), findsOneWidget);
    expect(find.text('39/40 required assets found'), findsOneWidget);
    expect(
      find.byKey(const Key('starcraft-assets-casc-metadata')),
      findsOneWidget,
    );
    expect(find.text(r'tileset\badlands.cv5'), findsOneWidget);
    expect(
      await settings.readString(
        StarCraftDataAssetSettingsController.settingsKey,
      ),
      r'C:\Program Files (x86)\StarCraft',
    );

    await tester.tap(find.byKey(const Key('starcraft-assets-close')));
    await tester.pumpAndSettle();
    expect(find.text('SC:R • Missing'), findsOneWidget);
    await tester.tap(find.byKey(const Key('output-tab-problems')));
    await tester.pump();
    expect(
      find.text(StarCraftDataAssetDiagnosticCodes.filesMissing),
      findsOneWidget,
    );
    expect(find.byKey(const Key('problems-summary')), findsOneWidget);
  });

  testWidgets('routes toolbar commands through the dispatcher', (tester) async {
    var openMapInvocations = 0;
    final dispatcher = EditorCommandDispatcher({
      EditorCommandId.openMap: (_) {
        openMapInvocations++;
      },
    });

    await tester.pumpWidget(_createTestApp(dispatcher: dispatcher));
    await tester.tap(find.byKey(const Key('toolbar-open-map')));
    await tester.pump();

    expect(openMapInvocations, 1);
  });

  testWidgets(
    'ordinary test menu never builds EUD or presents a cancelled output',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final progress = OperationProgressController();
      final settings = InMemorySettingsStore();
      final recent = RecentProjectsService(settings);
      final map = _createExtractedMap();
      final open = OpenMapController(
        archiveGateway: _FakeMapArchiveGateway(
          MapArchiveOpenResult.success(map: map),
        ),
        filePicker: _FakeMapFilePicker(map.sourcePath),
        fingerprintGateway: _FakeMapFileFingerprintGateway(),
        recentProjectsService: recent,
        operationProgressController: progress,
      );
      addTearDown(progress.dispose);
      addTearDown(open.dispose);
      await open.open();
      var saved = 0, built = 0;
      await tester.pumpWidget(
        _createTestApp(
          openMapController: open,
          operationProgressController: progress,
          recentProjectsService: recent,
          settingsStore: settings,
          dispatcher: EditorCommandDispatcher({
            EditorCommandId.saveAs: (_) {
              saved++;
            },
            EditorCommandId.buildEud: (_) {
              built++;
            },
          }),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('menu-test-map')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<MenuItemButton>(find.byKey(const Key('test-eud-map')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('test-ordinary-map')));
      await tester.pumpAndSettle();
      expect((saved, built), (1, 0));
      expect(find.byKey(const Key('map-test-result')), findsNothing);
    },
  );

  testWidgets(
    'renders prepared StarCraft tiles and returns to fallback when assets clear',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 900);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      const installationPath = r'C:\Program Files (x86)\StarCraft';
      final settingsStore = InMemorySettingsStore({
        StarCraftDataAssetSettingsController.settingsKey: installationPath,
      });
      final assetController = StarCraftDataAssetSettingsController(
        settingsStore: settingsStore,
        directoryPicker: const _FakeDirectoryPicker(),
        inspector: const _RenderableStarCraftDataAssetInspector(),
      );
      final redPixels = Uint8List(32 * 32 * 4);
      for (var offset = 0; offset < redPixels.length; offset += 4) {
        redPixels[offset] = 255;
        redPixels[offset + 3] = 255;
      }
      final ownedTexture = await tester.runAsync(
        () => const UiTerrainTileTextureFactory().create(redPixels),
      );
      expect(ownedTexture, isNotNull);
      final resolvedOwnedTexture = ownedTexture!;
      final textureFactory = _BorrowedTerrainTextureFactory(
        resolvedOwnedTexture.image,
      );
      final atlasGateway = _RenderingStarCraftTileAtlasGateway();
      final textureController = TerrainTileTextureController(
        loader: TerrainTileAtlasLoader(gateway: atlasGateway),
        textureFactory: textureFactory,
      );
      final objectAtlasGateway = _RenderingStarCraftObjectAtlasGateway();
      final objectTextureFactory = _BorrowedObjectTextureFactory(
        resolvedOwnedTexture.image,
      );
      final objectTextureController = ObjectSpriteTextureController(
        loader: ObjectSpriteAtlasLoader(gateway: objectAtlasGateway),
        textureFactory: objectTextureFactory,
      );

      final recentProjectsService = RecentProjectsService(settingsStore);
      final progressController = OperationProgressController();
      final extractedMap = _createExtractedMap();
      final openMapController = OpenMapController(
        archiveGateway: _FakeMapArchiveGateway(
          MapArchiveOpenResult.success(map: extractedMap),
        ),
        filePicker: _FakeMapFilePicker(extractedMap.sourcePath),
        fingerprintGateway: _FakeMapFileFingerprintGateway(),
        recentProjectsService: recentProjectsService,
        operationProgressController: progressController,
      );
      addTearDown(() {
        objectTextureController.dispose();
        textureController.dispose();
        resolvedOwnedTexture.dispose();
      });
      addTearDown(assetController.dispose);
      addTearDown(openMapController.dispose);
      addTearDown(progressController.dispose);

      await tester.pumpWidget(
        _createTestApp(
          openMapController: openMapController,
          operationProgressController: progressController,
          recentProjectsService: recentProjectsService,
          settingsStore: settingsStore,
          starCraftDataAssetSettingsController: assetController,
          terrainTileTextureController: textureController,
          objectSpriteTextureController: objectTextureController,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open-map-button')));
      await tester.pumpAndSettle();

      expect(atlasGateway.requests, hasLength(1));
      expect(atlasGateway.requests.single.installationPath, installationPath);
      expect(atlasGateway.requests.single.rawValues, [
        ...List.generate(32, (i) => i),
        0x4000,
      ]);
      expect(textureController.state.status, TerrainTileTextureStatus.ready);
      expect(textureController.state.textures, hasLength(33));
      expect(textureController.state.fallbackRawValues, isEmpty);
      expect(find.text('StarCraft tiles'), findsOneWidget);
      final painter =
          tester
                  .widget<CustomPaint>(
                    find.byKey(const Key('map-canvas-paint')),
                  )
                  .painter!
              as MapCanvasPainter;
      expect(painter.terrainTextures, hasLength(33));
      expect(objectAtlasGateway.requests, hasLength(1));
      expect(
        objectAtlasGateway.requests.single.installationPath,
        installationPath,
      );
      expect(
        objectTextureController.state.status,
        ObjectSpriteTextureStatus.ready,
      );
      expect(objectTextureController.state.textures, isNotEmpty);
      expect(painter.objectTextures, hasLength(1));

      await assetController.clear();
      await tester.pumpAndSettle();

      expect(textureController.state.status, TerrainTileTextureStatus.idle);
      expect(textureController.state.textures, isEmpty);
      expect(textureFactory.disposedTextures, 33);
      expect(
        objectTextureController.state.status,
        ObjectSpriteTextureStatus.idle,
      );
      expect(objectTextureController.state.textures, isEmpty);
      expect(objectTextureFactory.disposedTextures, 1);
      expect(find.text('Raw fallback'), findsOneWidget);
    },
  );

  testWidgets('keeps EUD build disabled until a request is prepared', (
    tester,
  ) async {
    await tester.pumpWidget(_createTestApp());
    await tester.pump();

    final button = tester.widget<IconButton>(
      find.byKey(const Key('toolbar-build-eud')),
    );
    expect(button.onPressed, isNull);

    await tester.tap(find.byKey(const Key('output-tab-build-log')));
    await tester.pump();
    expect(find.text('Build settings are not ready'), findsOneWidget);
  });

  testWidgets('runs an EUD build and displays raw build output', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final progressController = OperationProgressController();
    final buildController = EudBuildController(
      buildGateway: _ScriptedEudCompilerGateway(),
      diagnosticParser: const IgnoreEudCompilerDiagnostics(),
      operationProgressController: progressController,
    )..prepare(_eudBuildRequest('widget-build'));
    addTearDown(buildController.dispose);
    addTearDown(progressController.dispose);

    await tester.pumpWidget(
      _createTestApp(
        eudBuildController: buildController,
        operationProgressController: progressController,
      ),
    );
    await tester.tap(find.byKey(const Key('toolbar-build-eud')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('eud-build-log')), findsOneWidget);
    expect(find.text('Tool: euddraft 0.10.2.5'), findsOneWidget);
    expect(find.byKey(const Key('eud-build-summary')), findsOneWidget);
    expect(find.text('Succeeded • exit code 0'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('eud-build-log')),
      const Offset(0, -100),
    );
    await tester.pump();
    expect(find.text('[stdout] Compiling main.eps'), findsOneWidget);
    expect(find.text('[stderr] Test warning'), findsOneWidget);
  });

  testWidgets('replaces Build with Cancel while euddraft is running', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final progressController = OperationProgressController();
    final gateway = _CancellableEudCompilerGateway();
    final buildController = EudBuildController(
      buildGateway: gateway,
      diagnosticParser: const IgnoreEudCompilerDiagnostics(),
      operationProgressController: progressController,
    )..prepare(_eudBuildRequest('widget-cancel'));
    addTearDown(buildController.dispose);
    addTearDown(progressController.dispose);

    await tester.pumpWidget(
      _createTestApp(
        eudBuildController: buildController,
        operationProgressController: progressController,
      ),
    );
    await tester.tap(find.byKey(const Key('toolbar-build-eud')));
    await tester.pump();

    expect(find.byKey(const Key('toolbar-cancel-eud-build')), findsOneWidget);
    await tester.tap(find.byKey(const Key('toolbar-cancel-eud-build')));
    await tester.pumpAndSettle();

    expect(gateway.cancelledBuildId, 'widget-cancel');
    expect(find.byKey(const Key('toolbar-build-eud')), findsOneWidget);
    expect(find.text('Cancelled • exit code unavailable'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('eud-build-log')),
      const Offset(0, -100),
    );
    await tester.pump();
    expect(
      find.text('[EUD_TEST_CANCELLED] Test build cancelled.'),
      findsOneWidget,
    );
  });

  testWidgets('shows parsed euddraft source locations in log and problems', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final progressController = OperationProgressController();
    final buildController = EudBuildController(
      buildGateway: _DiagnosticEudCompilerGateway(),
      diagnosticParser: const EuddraftDiagnosticParser(),
      operationProgressController: progressController,
    )..prepare(_eudBuildRequest('widget-diagnostic'));
    addTearDown(buildController.dispose);
    addTearDown(progressController.dispose);

    await tester.pumpWidget(
      _createTestApp(
        eudBuildController: buildController,
        operationProgressController: progressController,
      ),
    );
    await tester.tap(find.byKey(const Key('toolbar-build-eud')));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(const Key('eud-build-log')),
      const Offset(0, -160),
    );
    await tester.pump();
    expect(
      find.text(
        '[EUD_EPSCRIPT_ERROR_7041] '
        'main.eps:14: Undefined function SpawnBoss',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('output-tab-problems')));
    await tester.pump();
    expect(find.text('EUD_EPSCRIPT_ERROR_7041'), findsOneWidget);
    expect(find.text('Undefined function SpawnBoss'), findsOneWidget);
    expect(find.text('main.eps:14'), findsOneWidget);
    expect(find.text('helpers.py:8:5'), findsOneWidget);
  });

  testWidgets('edits epScript and displays its dirty state', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final sourceController = EudSourceController();
    addTearDown(sourceController.dispose);

    await tester.pumpWidget(
      _createTestApp(eudSourceController: sourceController),
    );
    await tester.tap(find.byKey(const Key('toolbar-new-eud-source')));
    await tester.pump();

    expect(find.byKey(const Key('eud-source-workspace')), findsOneWidget);
    expect(find.byKey(const Key('eud-source-editor')), findsOneWidget);
    expect(find.text('main.eps'), findsWidgets);
    expect(find.text('Clean'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('eud-source-editor')),
      'function onPluginStart() {\n  // ready\n}\n',
    );
    await tester.pump();

    expect(sourceController.state.document!.isDirty, isTrue);
    expect(sourceController.state.document!.revision, 1);
    expect(find.text('Modified'), findsWidgets);
    expect(find.text('main.eps •'), findsWidgets);
    expect(find.text('main.eps • Modified'), findsOneWidget);
    expect(find.text('4'), findsWidgets);
  });

  testWidgets('reopens and removes a recent map', (tester) async {
    final settingsStore = InMemorySettingsStore();
    final recentProjectsService = RecentProjectsService(settingsStore);
    await recentProjectsService.recordOpened(
      r'C:\Maps\Arena.scx',
      openedAt: DateTime(2026, 7, 26, 12, 30),
    );
    Object? openedPath;
    final dispatcher = EditorCommandDispatcher({
      EditorCommandId.openMap: (argument) {
        openedPath = argument;
      },
    });

    await tester.pumpWidget(
      _createTestApp(
        dispatcher: dispatcher,
        recentProjectsService: recentProjectsService,
        settingsStore: settingsStore,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Arena.scx'), findsOneWidget);
    final recentProject = find.byKey(
      const ValueKey(r'recent-project-C:\Maps\Arena.scx'),
    );
    await tester.ensureVisible(recentProject);
    await tester.pumpAndSettle();
    await tester.tap(recentProject);
    await tester.pump();
    expect(openedPath, r'C:\Maps\Arena.scx');

    final removeRecentProject = find.byKey(
      const ValueKey(r'remove-recent-project-C:\Maps\Arena.scx'),
    );
    await tester.ensureVisible(removeRecentProject);
    await tester.tap(removeRecentProject);
    await tester.pumpAndSettle();
    expect(find.text('Arena.scx'), findsNothing);
  });

  testWidgets('shows active operation progress', (tester) async {
    final progressController = OperationProgressController()
      ..start(operationId: 'open-map', label: 'Opening map', canCancel: true)
      ..update(
        operationId: 'open-map',
        phase: OperationPhase.reading,
        message: 'Reading map archive',
        fraction: 0.25,
      );
    addTearDown(progressController.dispose);

    await tester.pumpWidget(
      _createTestApp(operationProgressController: progressController),
    );
    await tester.pump();

    expect(find.text('Opening map'), findsOneWidget);
    expect(find.text('Reading map archive'), findsWidgets);
    expect(find.text('25%'), findsWidgets);
  });

  testWidgets('opens a selected map and renders its map canvas', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final settingsStore = InMemorySettingsStore();
    final recentProjectsService = RecentProjectsService(settingsStore);
    final progressController = OperationProgressController();
    final extractedMap = _createExtractedMap();
    final openMapController = OpenMapController(
      archiveGateway: _FakeMapArchiveGateway(
        MapArchiveOpenResult.success(map: extractedMap),
      ),
      filePicker: _FakeMapFilePicker(extractedMap.sourcePath),
      fingerprintGateway: _FakeMapFileFingerprintGateway(),
      recentProjectsService: recentProjectsService,
      operationProgressController: progressController,
    );
    addTearDown(openMapController.dispose);
    addTearDown(progressController.dispose);

    await tester.pumpWidget(
      _createTestApp(
        openMapController: openMapController,
        operationProgressController: progressController,
        recentProjectsService: recentProjectsService,
        settingsStore: settingsStore,
      ),
    );
    await tester.tap(find.byKey(const Key('open-map-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('opened-map-name')), findsOneWidget);
    expect(find.byKey(const Key('map-canvas')), findsOneWidget);
    expect(find.byKey(const Key('map-canvas-visible-region')), findsOneWidget);
    expect(find.byKey(const Key('map-canvas-coordinate')), findsOneWidget);
    expect(find.byKey(const Key('map-canvas-zoom-level')), findsOneWidget);
    expect(find.text('Raw fallback'), findsOneWidget);
    expect(find.text('Tile — · Pixel —'), findsOneWidget);
    expect(find.text('Wheel zoom · Space/middle drag'), findsOneWidget);
    expect(find.text('Arena.scx'), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const Key('map-canvas-size')),
        matching: find.text('64 × 96'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('map-inspector')),
        matching: find.text('11'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('map-layer-list')), findsOneWidget);
    expect(find.byKey(const Key('map-inspector')), findsOneWidget);
    expect(find.text('Editable'), findsOneWidget);
    expect(find.byKey(const Key('workspace-rail')), findsOneWidget);
    expect(find.byKey(const Key('terrain-editing-toolbar')), findsOneWidget);
    expect(find.text('Select a source tile'), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(
            find.descendant(
              of: find.byKey(const Key('terrain-tool-brush')),
              matching: find.byType(OutlinedButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.descendant(
              of: find.byKey(const Key('terrain-undo')),
              matching: find.byType(OutlinedButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.descendant(
              of: find.byKey(const Key('terrain-redo')),
              matching: find.byType(OutlinedButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('toolbar-save-as')))
          .onPressed,
      isNotNull,
    );
    expect(
      (await recentProjectsService.load()).single.path,
      r'C:\Maps\Arena.scx',
    );

    final canvasSizeBeforeOptions = tester.getSize(
      find.byKey(const Key('map-canvas')),
    );
    final powerOption = find.byKey(
      const Key('placement-check-preplaced-power'),
    );
    await tester.ensureVisible(powerOption);
    await tester.tap(powerOption);
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(powerOption).value, isTrue);
    expect(
      tester.getSize(find.byKey(const Key('map-canvas'))),
      canvasSizeBeforeOptions,
    );
    await tester.tap(powerOption);
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(powerOption).value, isFalse);
    expect(
      tester.getSize(find.byKey(const Key('map-canvas'))),
      canvasSizeBeforeOptions,
    );

    var canvasPainter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    var canvasTopLeft = tester.getTopLeft(find.byKey(const Key('map-canvas')));
    await tester.tapAt(
      canvasTopLeft +
          canvasPainter.layout.mapRect.topLeft +
          Offset(
            canvasPainter.layout.tileExtent * 1.5,
            canvasPainter.layout.tileExtent * 0.5,
          ),
    );
    await tester.pump();

    expect(
      find.text('Raw tile 16384 · group 1024 · member 0 from 1,0'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.descendant(
              of: find.byKey(const Key('terrain-tool-brush')),
              matching: find.byType(OutlinedButton),
            ),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const Key('terrain-tool-brush')));
    await tester.pump();
    canvasTopLeft = tester.getTopLeft(find.byKey(const Key('map-canvas')));
    canvasPainter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    await tester.tapAt(
      canvasTopLeft +
          canvasPainter.layout.mapRect.topLeft +
          Offset(
            canvasPainter.layout.tileExtent * 2.5,
            canvasPainter.layout.tileExtent * 0.5,
          ),
    );
    await tester.pump();

    expect(
      openMapController.state.session!.terrainViews.tileMaps.single
          .rawTileValueAt(x: 2, y: 0),
      0x4000,
    );
    expect(find.text('Raw fallback'), findsOneWidget);
    expect(openMapController.state.session!.isDirty, isTrue);
    expect(find.text('Modified'), findsWidgets);
    expect(
      tester
          .widget<OutlinedButton>(
            find.descendant(
              of: find.byKey(const Key('terrain-undo')),
              matching: find.byType(OutlinedButton),
            ),
          )
          .onPressed,
      isNotNull,
    );

    // Map undo follows edit time even after switching to an object layer.
    await tester.tap(find.byKey(const Key('map-layer-units')));
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(
      openMapController.state.session!.terrainViews.tileMaps.single
          .rawTileValueAt(x: 2, y: 0),
      2,
    );
    expect(find.text('Raw fallback'), findsOneWidget);
    expect(openMapController.state.session!.isDirty, isFalse);
    await tester.tap(find.byKey(const Key('map-layer-terrain')));
    await tester.pump();
    expect(find.text('Editable'), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(
            find.descendant(
              of: find.byKey(const Key('terrain-redo')),
              matching: find.byType(OutlinedButton),
            ),
          )
          .onPressed,
      isNotNull,
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyY);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(
      openMapController.state.session!.terrainViews.tileMaps.single
          .rawTileValueAt(x: 2, y: 0),
      0x4000,
    );
    expect(find.text('Raw fallback'), findsOneWidget);
    expect(openMapController.state.session!.isDirty, isTrue);
    expect(find.text('Modified'), findsWidgets);

    await tester.tap(find.byKey(const Key('toolbar-new-eud-source')));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('eud-source-editor')),
      'const selectedMap = "Arena";\n',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('map-document-tab')));
    await tester.pump();
    expect(find.byKey(const Key('opened-map-name')), findsOneWidget);
    expect(find.byKey(const Key('eud-source-editor')), findsNothing);

    await tester.tap(find.byKey(const Key('eud-source-tab')));
    await tester.pump();
    final sourceEditor = tester.widget<TextField>(
      find.byKey(const Key('eud-source-editor')),
    );
    expect(sourceEditor.controller!.text, 'const selectedMap = "Arena";\n');
  });

  for (final building in [false, true]) {
    for (final kind in [
      StarCraftPlacementKind.unit,
      StarCraftPlacementKind.pureSprite,
      StarCraftPlacementKind.spriteUnit,
    ]) {
      testWidgets(
        '$kind shell validates hover and click and permits retry after unlock building=$building',
        (tester) async {
          tester.view.physicalSize = const Size(1440, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final progress = OperationProgressController();
          final settings = InMemorySettingsStore();
          final extracted = _createExtractedMap();
          final maps = OpenMapController(
            archiveGateway: _FakeMapArchiveGateway(
              MapArchiveOpenResult.success(map: extracted),
            ),
            filePicker: _FakeMapFilePicker(extracted.sourcePath),
            fingerprintGateway: _FakeMapFileFingerprintGateway(),
            recentProjectsService: RecentProjectsService(settings),
            operationProgressController: progress,
          );
          final layers = MapLayerController();
          final objects = ObjectEditingController(
            openMapController: maps,
            mapLayerController: layers,
          );
          final terrain = TerrainEditingController(openMapController: maps);
          final terrainGateway = _HoverTerrainGateway();
          final catalog = PlacementCatalogController(
            terrainPlacementGateway: terrainGateway,
            openMapController: maps,
            objectEditingController: objects,
            terrainEditingController: terrain,
            catalogGateway: _PointHoverCatalog(building: building),
            objectAtlasGateway: _RenderingStarCraftObjectAtlasGateway(),
          );
          addTearDown(maps.dispose);
          addTearDown(layers.dispose);
          addTearDown(objects.dispose);
          addTearDown(terrain.dispose);
          addTearDown(catalog.dispose);
          addTearDown(progress.dispose);
          addTearDown(() => tester.pumpWidget(const SizedBox()));
          await maps.open();
          await tester.pumpWidget(
            _createTestApp(
              openMapController: maps,
              mapLayerController: layers,
              objectEditingController: objects,
              terrainEditingController: terrain,
              placementCatalogController: catalog,
              settingsStore: settings,
              operationProgressController: progress,
            ),
          );
          await tester.pumpAndSettle();
          catalog.setInstallationPath(r'C:\StarCraft');
          expect(await catalog.load(kind), isTrue);
          expect(catalog.confirm(catalog.state.items.single.key), isTrue);
          catalog.setUnitPlacementPolicy(UnitPlacementPolicy.checked);
          await catalog.loadTerrainPlacement();
          if (kind == StarCraftPlacementKind.unit) {
            await catalog.loadCollisionMetadata();
          }
          catalog.setPointSnap(enabled: true, step: 17);
          catalog.setGridVisible(false);
          catalog.setGridSpacing(128);
          await tester.pumpAndSettle();
          final buildingAlignment = find.byKey(
            const Key('placement-building-tile-alignment'),
          );
          await tester.ensureVisible(buildingAlignment);
          await tester.pumpAndSettle();
          await tester.tap(buildingAlignment);
          await tester.pumpAndSettle();
          expect(catalog.state.alignBuildingsToTiles, isTrue);
          final layer = kind == StarCraftPlacementKind.unit
              ? MapLayerType.units
              : MapLayerType.sprites;
          layers.setLocked(layer, true);
          await tester.pumpAndSettle();
          final before = maps.state.session!;
          final target = tester.getCenter(find.byKey(const Key('map-canvas')));
          final pointer = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await pointer.addPointer(location: target);
          await pointer.moveTo(target + const Offset(1, 1));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const Key('map-canvas-placement-issue')),
            findsOneWidget,
          );
          expect(find.textContaining('hidden or locked'), findsOneWidget);
          expect(catalog.state.lastPlacementIssueCode, isNull);
          expect(maps.state.session, same(before));
          expect(objects.state.undoDepth, 0);
          final paint =
              tester
                      .widget<CustomPaint>(
                        find.byKey(const Key('map-canvas-paint')),
                      )
                      .painter!
                  as MapCanvasPainter;
          expect(paint.gridVisible, isFalse);
          expect(paint.gridSpacingPixels, 128);
          final buildingBox = kind == StarCraftPlacementKind.unit && building
              ? catalog.state.selection!.unitCapability!.placementBox
              : null;
          expect(
            paint.placementGhost!.pointWidthPixels,
            buildingBox?.width ?? 32,
          );
          expect(
            paint.placementGhost!.pointHeightPixels,
            buildingBox?.height ?? 32,
          );
          expect(
            paint.placementGhostPixel!.x % (buildingBox == null ? 17 : 32),
            0,
          );
          expect(
            paint.placementGhostPixel!.y % (buildingBox == null ? 17 : 32),
            buildingBox == null ? 0 : 16,
          );
          await tester.tapAt(target);
          await tester.pumpAndSettle();
          expect(
            catalog.state.lastPlacementIssueCode,
            ObjectPlacementDiagnosticCodes.layerLocked,
          );
          expect(
            find.byKey(const Key('catalog-placement-error')),
            findsOneWidget,
          );
          expect(maps.state.session, same(before));
          layers.setLocked(layer, false);
          await tester.pumpAndSettle();
          if (kind == StarCraftPlacementKind.unit) {
            final held = await tester.startGesture(target);
            terrainGateway.blocked = true;
            await catalog.loadTerrainPlacement(reload: true);
            await tester.pumpAndSettle();
            expect(find.textContaining('unwalkable terrain'), findsOneWidget);
            expect(maps.state.session, same(before));
            await held.up();
            await tester.pumpAndSettle();
            expect(
              catalog.state.lastPlacementIssueCode,
              ObjectPlacementDiagnosticCodes.unitTerrainUnwalkable,
            );
            expect(objects.state.undoDepth, 0);
            terrainGateway.blocked = false;
            await catalog.loadTerrainPlacement(reload: true);
            await tester.pumpAndSettle();
          }
          expect(
            find.byKey(const Key('map-canvas-placement-issue')),
            findsNothing,
          );
          final retryPaint =
              tester
                      .widget<CustomPaint>(
                        find.byKey(const Key('map-canvas-paint')),
                      )
                      .painter!
                  as MapCanvasPainter;
          final rawPoint = retryPaint.layout.coordinateAt(
            target - tester.getTopLeft(find.byKey(const Key('map-canvas'))),
          )!;
          final press = await tester.startGesture(target);
          catalog.setOwner((catalog.state.owner + 1) % 8);
          await tester.pumpAndSettle();
          await press.up();
          await tester.pumpAndSettle();
          expect(
            catalog.state.lastPlacementIssueCode,
            PlacementCatalogDiagnosticCodes.previewChanged,
          );
          expect(find.textContaining('Check the preview'), findsOneWidget);
          expect(maps.state.session, same(before));
          expect(objects.state.undoDepth, 0);
          await tester.tapAt(target);
          await tester.pumpAndSettle();
          expect(catalog.state.isPlacementActive, isFalse);
          expect(objects.state.undoDepth, 1);
          final placed = kind == StarCraftPlacementKind.unit
              ? (
                  x: maps
                      .state
                      .session!
                      .objectViews
                      .unitSections
                      .single
                      .units
                      .last
                      .x,
                  y: maps
                      .state
                      .session!
                      .objectViews
                      .unitSections
                      .single
                      .units
                      .last
                      .y,
                )
              : (
                  x: maps
                      .state
                      .session!
                      .objectViews
                      .spriteSections
                      .single
                      .sprites
                      .last
                      .x,
                  y: maps
                      .state
                      .session!
                      .objectViews
                      .spriteSections
                      .single
                      .sprites
                      .last
                      .y,
                );
          expect(
            placed,
            buildingBox?.align(rawPoint.pixelX, rawPoint.pixelY) ??
                catalog.state.pointSnap.resolve(
                  rawPoint.pixelX,
                  rawPoint.pixelY,
                ),
          );
          if (kind == StarCraftPlacementKind.unit) {
            expect(catalog.confirm(catalog.state.items.single.key), isTrue);
            await tester.pumpAndSettle();
            expect(catalog.state.allowUnitOverlap, isFalse);
            expect(
              catalog.previewAt(
                pixelX: placed.x,
                pixelY: placed.y,
                tileX: placed.x ~/ 32,
                tileY: placed.y ~/ 32,
              ),
              ObjectPlacementDiagnosticCodes.unitOverlap,
            );
            final collisionTarget = _mapPixelOffset(
              tester,
              pixelX: placed.x,
              pixelY: placed.y,
            );
            await pointer.moveTo(target - const Offset(2, 2));
            await pointer.moveTo(collisionTarget);
            await tester.pumpAndSettle();
            expect(
              find.textContaining('same ground or air layer'),
              findsOneWidget,
            );
            final current = maps.state.session;
            await tester.tapAt(collisionTarget);
            await tester.pumpAndSettle();
            expect(
              catalog.state.lastPlacementIssueCode,
              ObjectPlacementDiagnosticCodes.unitOverlap,
            );
            expect(maps.state.session, same(current));
            expect(objects.state.undoDepth, 1);
            catalog.setAllowUnitOverlap(true);
            await tester.pumpAndSettle();
            expect(
              find.byKey(const Key('map-canvas-placement-issue')),
              findsNothing,
            );
          }
          expect(objects.undo(), isTrue);
          expect(
            const RawChkEncoder().encode(maps.state.session!.rawDocument),
            const RawChkEncoder().encode(before.rawDocument),
          );
          await pointer.removePointer();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets(
    'catalog refusals stay visible on the map without changing bytes',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final progress = OperationProgressController();
      final settings = InMemorySettingsStore();
      final extracted = _createExtractedMap();
      final maps = OpenMapController(
        archiveGateway: _FakeMapArchiveGateway(
          MapArchiveOpenResult.success(map: extracted),
        ),
        filePicker: _FakeMapFilePicker(extracted.sourcePath),
        fingerprintGateway: _FakeMapFileFingerprintGateway(),
        recentProjectsService: RecentProjectsService(settings),
        operationProgressController: progress,
      );
      final layers = MapLayerController();
      final objects = ObjectEditingController(
        openMapController: maps,
        mapLayerController: layers,
      );
      final terrain = TerrainEditingController(openMapController: maps);
      final catalog = PlacementCatalogController(
        openMapController: maps,
        objectEditingController: objects,
        terrainEditingController: terrain,
        catalogGateway: const _RefusalDoodadCatalog(),
      );
      addTearDown(maps.dispose);
      addTearDown(layers.dispose);
      addTearDown(objects.dispose);
      addTearDown(terrain.dispose);
      addTearDown(catalog.dispose);
      addTearDown(progress.dispose);
      addTearDown(() => tester.pumpWidget(const SizedBox()));
      await maps.open();
      await tester.pumpWidget(
        _createTestApp(
          openMapController: maps,
          mapLayerController: layers,
          objectEditingController: objects,
          terrainEditingController: terrain,
          placementCatalogController: catalog,
          settingsStore: settings,
          operationProgressController: progress,
        ),
      );
      await tester.pumpAndSettle();
      catalog.setInstallationPath(r'C:\StarCraft');
      expect(await catalog.load(StarCraftPlacementKind.doodad), isTrue);
      expect(catalog.confirm(catalog.state.items.single.key), isTrue);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-placement-active')), findsOneWidget);
      final before = const RawChkEncoder().encode(
        maps.state.session!.rawDocument,
      );
      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      final target = tester.getCenter(find.byKey(const Key('map-canvas')));
      await pointer.addPointer(location: target);
      await pointer.moveTo(target + const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('map-canvas-placement-issue')),
        findsOneWidget,
      );
      expect(catalog.state.lastPlacementIssueCode, isNull);
      expect(objects.state.undoDepth, 0);
      expect(
        const RawChkEncoder().encode(maps.state.session!.rawDocument),
        before,
      );
      await tester.tapAt(tester.getCenter(find.byKey(const Key('map-canvas'))));
      await tester.pumpAndSettle();
      expect(
        catalog.state.lastPlacementIssueCode,
        ObjectPlacementDiagnosticCodes.doodadTerrainMismatch,
      );
      expect(find.byKey(const Key('catalog-placement-error')), findsOneWidget);
      expect(find.textContaining('required terrain'), findsNWidgets(2));
      expect(
        find.textContaining(
          ObjectPlacementDiagnosticCodes.doodadTerrainMismatch,
        ),
        findsOneWidget,
      );
      expect(
        const RawChkEncoder().encode(maps.state.session!.rawDocument),
        before,
      );
      expect(maps.state.session!.isDirty, isFalse);
      expect(catalog.state.isPlacementActive, isTrue);
      catalog.placeAt(pixelX: 0, pixelY: 0, tileX: -1, tileY: -1);
      await tester.pumpAndSettle();
      expect(find.textContaining('entire object fits'), findsOneWidget);
      catalog.cancelSelection();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog-placement-error')), findsNothing);
      expect(find.byKey(const Key('catalog-placement-active')), findsNothing);
      expect(find.byKey(const Key('map-canvas-placement-issue')), findsNothing);
      await pointer.removePointer();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('opens the placement catalog as a workspace tab', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final settingsStore = InMemorySettingsStore();
    final recentProjectsService = RecentProjectsService(settingsStore);
    final progressController = OperationProgressController();
    final extractedMap = _createExtractedMap();
    final openMapController = OpenMapController(
      archiveGateway: _FakeMapArchiveGateway(
        MapArchiveOpenResult.success(map: extractedMap),
      ),
      filePicker: _FakeMapFilePicker(extractedMap.sourcePath),
      fingerprintGateway: _FakeMapFileFingerprintGateway(),
      recentProjectsService: recentProjectsService,
      operationProgressController: progressController,
    );
    addTearDown(openMapController.dispose);
    addTearDown(progressController.dispose);

    await tester.pumpWidget(
      _createTestApp(
        openMapController: openMapController,
        operationProgressController: progressController,
        recentProjectsService: recentProjectsService,
        settingsStore: settingsStore,
      ),
    );
    await tester.tap(find.byKey(const Key('open-map-button')));
    await tester.pumpAndSettle();

    // The catalog is a tab beside the map, not a window over it.
    expect(find.byKey(const Key('placement-catalog-tab')), findsOneWidget);
    expect(find.byKey(const Key('placement-catalog-pane')), findsNothing);
    expect(find.byKey(const Key('map-canvas')), findsOneWidget);

    await tester.tap(find.byKey(const Key('placement-catalog-open')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('placement-catalog-pane')), findsOneWidget);
    expect(find.byKey(const Key('map-canvas')), findsNothing);
    expect(find.byKey(const Key('map-document-tab')), findsOneWidget);

    await tester.tap(find.byKey(const Key('placement-catalog-close')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('placement-catalog-pane')), findsNothing);
    expect(find.byKey(const Key('map-canvas')), findsOneWidget);

    await tester.tap(find.byKey(const Key('placement-catalog-tab')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('placement-catalog-pane')), findsOneWidget);

    await tester.tap(find.byKey(const Key('map-document-tab')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('map-canvas')), findsOneWidget);
  });

  testWidgets('layer controls change selection priority and canvas objects', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final settingsStore = InMemorySettingsStore();
    final recentProjectsService = RecentProjectsService(settingsStore);
    final progressController = OperationProgressController();
    final mapLayerController = MapLayerController();
    final extractedMap = _createExtractedMap();
    final openMapController = OpenMapController(
      archiveGateway: _FakeMapArchiveGateway(
        MapArchiveOpenResult.success(map: extractedMap),
      ),
      filePicker: _FakeMapFilePicker(extractedMap.sourcePath),
      fingerprintGateway: _FakeMapFileFingerprintGateway(),
      recentProjectsService: recentProjectsService,
      operationProgressController: progressController,
    );
    final objectEditingController = ObjectEditingController(
      openMapController: openMapController,
      mapLayerController: mapLayerController,
    );
    final objectPaletteController = ObjectPaletteController(
      objectEditingController: objectEditingController,
      mapLayerController: mapLayerController,
    );
    addTearDown(openMapController.dispose);
    addTearDown(progressController.dispose);
    addTearDown(mapLayerController.dispose);
    addTearDown(objectEditingController.dispose);
    addTearDown(objectPaletteController.dispose);

    await tester.pumpWidget(
      _createTestApp(
        openMapController: openMapController,
        operationProgressController: progressController,
        recentProjectsService: recentProjectsService,
        settingsStore: settingsStore,
        mapLayerController: mapLayerController,
        objectEditingController: objectEditingController,
        objectPaletteController: objectPaletteController,
      ),
    );
    await tester.tap(find.byKey(const Key('open-map-button')));
    await tester.pumpAndSettle();

    final session = openMapController.state.session!;
    var scene = mapLayerController.sceneFor(session);
    expect(scene.objectCounts[MapLayerType.units], 1);
    expect(scene.objectCounts[MapLayerType.sprites], 1);
    expect(scene.objectCounts[MapLayerType.doodads], 1);
    expect(scene.objectCounts[MapLayerType.locations], 1);

    await tester.tap(find.byKey(const Key('map-layer-units')));
    await tester.pump();
    expect(mapLayerController.state.activeLayer, MapLayerType.units);
    expect(
      find.text('Pick Units → Sprites → Doodads → Locations → Terrain'),
      findsOneWidget,
    );

    await _tapMapPixel(tester, pixelX: 64, pixelY: 64);
    expect(
      mapLayerController.state.selection?.object.layer,
      MapLayerType.units,
    );
    expect(find.text('Units 1 · 64,64px'), findsOneWidget);

    await tester.tap(find.byKey(const Key('map-layer-units-locked')));
    await tester.pump();
    expect(mapLayerController.state.selection, isNull);
    expect(
      mapLayerController.state.selectionPriority,
      isNot(contains(MapLayerType.units)),
    );
    await _tapMapPixel(tester, pixelX: 64, pixelY: 64);
    expect(
      mapLayerController.state.selection?.object.layer,
      MapLayerType.sprites,
    );

    await tester.tap(find.byKey(const Key('map-layer-units-locked')));
    await tester.pump();
    await _tapMapPixel(tester, pixelX: 64, pixelY: 64);
    expect(
      mapLayerController.state.selection?.object.layer,
      MapLayerType.units,
    );

    await tester.tap(find.byKey(const Key('map-layer-units-visible')));
    await tester.pump();
    expect(mapLayerController.state.selection, isNull);
    scene = mapLayerController.sceneFor(session);
    expect(
      scene.points.where((point) => point.object.layer == MapLayerType.units),
      isEmpty,
    );
    final painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    expect(painter.layerScene, same(scene));

    await tester.tap(find.byKey(const Key('map-layer-units-visible')));
    await tester.pump();
    await _tapMapPixel(tester, pixelX: 64, pixelY: 64);
    expect(find.byKey(const Key('object-editing-toolbar')), findsOneWidget);
    expect(find.text('1 selected · drag selection to move'), findsOneWidget);
    expect(
      tester.widget<MapCanvas>(find.byType(MapCanvas)).onSelectedObjectsMoved,
      isNotNull,
    );

    final drag = await tester.startGesture(
      _mapPixelOffset(tester, pixelX: 64, pixelY: 64),
    );
    await drag.moveTo(_mapPixelOffset(tester, pixelX: 96, pixelY: 96));
    await drag.up();
    await tester.pump();
    expect(
      openMapController
          .state
          .session!
          .objectViews
          .unitSections
          .single
          .units
          .single
          .x,
      96,
    );
    expect(openMapController.state.session!.isDirty, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pump();
    expect(
      openMapController.state.session!.objectViews.unitSections.single.units,
      isEmpty,
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(
      openMapController
          .state
          .session!
          .objectViews
          .unitSections
          .single
          .units
          .single
          .x,
      96,
    );

    expect(find.text('Unit type 1'), findsOneWidget);
    expect(find.text('Doodad type 1'), findsOneWidget);
    expect(find.text('Sprite type 1'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('object-palette-search')),
      'unit #1',
    );
    await tester.pump();
    expect(find.text('Unit type 1'), findsOneWidget);
    expect(find.text('Doodad type 1'), findsNothing);

    tester
        .widget<EditorShell>(find.byType(EditorShell))
        .terrainEditingController
        .setTool(TerrainEditingTool.brush);
    await tester.tap(
      find.byKey(const Key('object-palette-units-1')),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(objectPaletteController.state.isPlacementActive, isTrue);
    expect(
      tester.widget<MapCanvas>(find.byType(MapCanvas)).editingTool,
      TerrainEditingTool.select,
    );
    expect(find.byKey(const Key('object-placement-active')), findsOneWidget);
    expect(
      tester.widget<MapCanvas>(find.byType(MapCanvas)).isObjectPlacementActive,
      isTrue,
    );

    await _tapMapPixel(tester, pixelX: 128, pixelY: 128);
    final placedUnits =
        openMapController.state.session!.objectViews.unitSections.single.units;
    expect(placedUnits, hasLength(2));
    expect((placedUnits.last.x, placedUnits.last.y), (128, 128));
    expect(objectPaletteController.state.isPlacementActive, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(objectPaletteController.state.isPlacementActive, isFalse);
    expect(find.byKey(const Key('object-placement-active')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('object inspector validates and applies unit properties', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final settingsStore = InMemorySettingsStore();
    final recentProjectsService = RecentProjectsService(settingsStore);
    final progressController = OperationProgressController();
    final mapLayerController = MapLayerController();
    final extractedMap = _createExtractedMap();
    final openMapController = OpenMapController(
      archiveGateway: _FakeMapArchiveGateway(
        MapArchiveOpenResult.success(map: extractedMap),
      ),
      filePicker: _FakeMapFilePicker(extractedMap.sourcePath),
      fingerprintGateway: _FakeMapFileFingerprintGateway(),
      recentProjectsService: recentProjectsService,
      operationProgressController: progressController,
    );
    final objectEditingController = ObjectEditingController(
      openMapController: openMapController,
      mapLayerController: mapLayerController,
    );
    addTearDown(openMapController.dispose);
    addTearDown(progressController.dispose);
    addTearDown(mapLayerController.dispose);
    addTearDown(objectEditingController.dispose);

    await tester.pumpWidget(
      _createTestApp(
        openMapController: openMapController,
        operationProgressController: progressController,
        recentProjectsService: recentProjectsService,
        settingsStore: settingsStore,
        mapLayerController: mapLayerController,
        objectEditingController: objectEditingController,
      ),
    );
    await tester.tap(find.byKey(const Key('open-map-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('map-layer-units')));
    await tester.pump();
    await _tapMapPixel(tester, pixelX: 64, pixelY: 64);

    expect(find.text('Unit #0'), findsOneWidget);
    expect(
      find.byKey(const Key('object-properties-inspector')),
      findsOneWidget,
    );
    // Selecting an object layer must not relabel an editable map read-only.
    expect(find.text('Editable'), findsOneWidget);
    expect(find.text('Class ID'), findsNothing);
    // Raw bytes stay available under an explicit, collapsed Advanced section.
    final inspectorScrollable = find
        .descendant(
          of: find.byKey(const Key('object-properties-inspector')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.ensureVisible(find.text('Advanced: preserved raw fields'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Advanced: preserved raw fields'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Class ID'),
      80,
      scrollable: inspectorScrollable,
    );
    expect(find.text('Class ID'), findsOneWidget);
    await tester.drag(inspectorScrollable, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('object-inspector-x')), '9999');
    await tester.tap(find.byKey(const Key('object-inspector-apply')));
    await tester.pump();
    expect(find.text('X must stay inside the map.'), findsOneWidget);
    expect(openMapController.state.session!.isDirty, isFalse);

    await tester.enterText(
      find.byKey(const Key('object-inspector-typeId')),
      '42',
    );
    await tester.enterText(find.byKey(const Key('object-inspector-x')), '80');
    await tester.enterText(
      find.byKey(const Key('object-inspector-owner')),
      '6',
    );
    await tester.tap(find.byKey(const Key('object-inspector-apply')));
    await tester.pump();

    final unit = openMapController
        .state
        .session!
        .objectViews
        .unitSections
        .single
        .units
        .single;
    expect((unit.unitType, unit.x, unit.owner), (42, 80, 6));
    expect(openMapController.state.session!.isDirty, isTrue);
    expect(objectEditingController.undoLabel, 'Edit Unit properties');
    expect(mapLayerController.state.selection?.object.recordIndex, 0);

    await tester.tap(find.byKey(const Key('map-layer-locations')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('object-create-location')));
    await tester.pump();
    expect(objectEditingController.state.isCreatingLocation, isTrue);
    expect(find.byKey(const Key('location-creation-active')), findsOneWidget);
    final locationDrag = await tester.startGesture(
      _mapPixelOffset(tester, pixelX: 160, pixelY: 160),
    );
    await locationDrag.moveTo(
      _mapPixelOffset(tester, pixelX: 224, pixelY: 224),
    );
    await locationDrag.up();
    await tester.pump();

    var location = openMapController
        .state
        .session!
        .objectViews
        .locationSections
        .single
        .locations[1];
    expect(
      (location.left, location.top, location.right, location.bottom),
      (160, 160, 224, 224),
    );
    expect(find.text('Location 2'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('location-inspector-name')))
          .enabled,
      isTrue,
    );
    await tester.enterText(
      find.byKey(const Key('location-inspector-name')),
      'Spawn Area',
    );
    await tester.enterText(
      find.byKey(const Key('location-inspector-right')),
      '240',
    );
    await tester.tap(find.byKey(const Key('location-inspector-apply')));
    await tester.pump();

    location = openMapController
        .state
        .session!
        .objectViews
        .locationSections
        .single
        .locations[1];
    expect((location.right, location.stringId), (240, 2));
    expect(
      const ChkStringViewDecoder()
          .decode(openMapController.state.session!.rawDocument)
          .legacyTables
          .single
          .entries[1]
          .rawBytes,
      utf8.encode('Spawn Area'),
    );

    await tester.tap(find.byKey(const Key('object-create-location')));
    await tester.pump();
    expect(objectEditingController.state.isCreatingLocation, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(objectEditingController.state.isCreatingLocation, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the saved Korean language on the start screen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _createTestApp(
        settingsStore: InMemorySettingsStore({
          AppLanguageController.settingsKey: 'ko',
        }),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('맵을 열어 시작하세요'), findsOneWidget);
    expect(find.text('프로젝트 / 레이어'), findsOneWidget);
    expect(find.text('속성'), findsOneWidget);
    expect(find.text('맵 열기'), findsOneWidget);
    expect(find.text('Open a map to begin'), findsNothing);
  });

  testWidgets('follows a Korean system language and falls back to English', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.localesTestValue = const [Locale('ko', 'KR')];

    await tester.pumpWidget(_createTestApp());
    await tester.pumpAndSettle();
    expect(find.text('맵을 열어 시작하세요'), findsOneWidget);

    tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
    await tester.pumpAndSettle();
    expect(find.text('Open a map to begin'), findsOneWidget);
  });

  testWidgets('switches the display language and remembers the choice', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final settings = InMemorySettingsStore();

    await tester.pumpWidget(_createTestApp(settingsStore: settings));
    await tester.pumpAndSettle();
    expect(find.text('Open a map to begin'), findsOneWidget);

    await tester.tap(find.byKey(const Key('toolbar-language')));
    await tester.pumpAndSettle();
    expect(find.text('System default (English)'), findsOneWidget);
    expect(find.text('한국어'), findsOneWidget);
    await tester.tap(find.byKey(const Key('toolbar-language-ko')));
    await tester.pumpAndSettle();

    expect(find.text('맵을 열어 시작하세요'), findsOneWidget);
    expect(find.text('StarCraft 맵 에디터'), findsOneWidget);
    expect(await settings.readString(AppLanguageController.settingsKey), 'ko');

    await tester.tap(find.byKey(const Key('toolbar-language')));
    await tester.pumpAndSettle();
    expect(find.text('시스템 언어 따르기 (English)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('toolbar-language-system')));
    await tester.pumpAndSettle();

    expect(find.text('Open a map to begin'), findsOneWidget);
    expect(
      await settings.readString(AppLanguageController.settingsKey),
      isNull,
    );
  });
}

Future<void> _tapMapPixel(
  WidgetTester tester, {
  required int pixelX,
  required int pixelY,
}) async {
  await tester.tapAt(_mapPixelOffset(tester, pixelX: pixelX, pixelY: pixelY));
  await tester.pump();
}

Offset _mapPixelOffset(
  WidgetTester tester, {
  required int pixelX,
  required int pixelY,
}) {
  final painter =
      tester
              .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
              .painter!
          as MapCanvasPainter;
  final canvasTopLeft = tester.getTopLeft(find.byKey(const Key('map-canvas')));
  return canvasTopLeft +
      painter.layout.mapRect.topLeft +
      Offset(
        (pixelX + 0.5) / 32 * painter.layout.tileExtent,
        (pixelY + 0.5) / 32 * painter.layout.tileExtent,
      );
}

final class _PointHoverCatalog implements StarCraftPlacementCatalogGateway {
  const _PointHoverCatalog({this.building = false});
  final bool building;
  @override
  Future<void> cancel(String operationId) async {}
  @override
  Future<StarCraftPlacementCatalogPage> list(
    StarCraftPlacementCatalogRequest request,
  ) async => StarCraftPlacementCatalogPage(
    request: request,
    totalEntries: request.unitMetadataOnly ? 228 : 1,
    storageProduct: 's1',
    storageBuildNumber: 13515,
    helperVersion: '0.3.0',
    cascLibRevision: 'pinned-casc',
    entries: [
      for (var id = 0; id < (request.unitMetadataOnly ? 228 : 1); id++)
        StarCraftPlacementCatalogEntry(
          key: request.kind == StarCraftPlacementKind.unit
              ? StarCraftPlacementCatalogKey.unit(id)
              : request.kind == StarCraftPlacementKind.spriteUnit
              ? StarCraftPlacementCatalogKey.spriteUnit(0)
              : StarCraftPlacementCatalogKey.pureSprite(0),
          source: StarCraftPlacementCatalogSource.localData,
          availability: StarCraftPlacementAvailability.placeable,
          unitCapability: request.kind == StarCraftPlacementKind.pureSprite
              ? null
              : UnitPlacementCapability(
                  resourceProfile: const UnitResourceProfile(
                    isDepot: false,
                    isResource: false,
                  ),
                  unitId: id,
                  collisionProfile: UnitCollisionProfile(
                    left: 0,
                    up: 0,
                    right: 0,
                    down: 0,
                    isFlyer: false,
                  ),
                  placementBox: building
                      ? BuildingPlacementBox(width: 128, height: 96)
                      : null,
                  isSpellcaster: false,
                  hasShields: false,
                  isResourceContainer: false,
                  isGasResourceContainer: false,
                  hasHangar: false,
                  isFlyingBuilding: false,
                  isBurrowable: false,
                  isCloakable: false,
                  isInvincible: false,
                  isBuilding: building,
                  requiresRelationLink: false,
                ),
        ),
    ],
  );
}

final class _HoverTerrainGateway implements TerrainPlacementSnapshotGateway {
  bool blocked = false;
  @override
  void cancel(String operationId) {}
  @override
  Future<TerrainPlacementReadResult> readPlacement({
    required String operationId,
    required String installationPath,
    required int tileset,
  }) async => TerrainPlacementReadResult(
    source: TerrainPlacementSource(
      snapshot: TerrainPlacementSnapshot(
        tileset: tileset,
        groupBuildable: List.filled(4096, true),
        megaTileReferences: List.generate(4096, (_) => List.filled(16, 0)),
        walkableMasks: [blocked ? 0 : 65535],
      ),
      revision: 'synthetic-shell-$blocked',
      helperVersion: '0.3.0',
      cascLibRevision: 'pinned-casc',
      storageProduct: 's1',
      storageBuildNumber: 13515,
      assets: [],
    ),
  );
}

final class _RefusalDoodadCatalog implements StarCraftPlacementCatalogGateway {
  const _RefusalDoodadCatalog();
  @override
  Future<void> cancel(String operationId) async {}
  @override
  Future<StarCraftPlacementCatalogPage> list(
    StarCraftPlacementCatalogRequest request,
  ) async => StarCraftPlacementCatalogPage(
    request: request,
    totalEntries: 1,
    entries: [
      StarCraftPlacementCatalogEntry(
        key: StarCraftPlacementCatalogKey.doodad(
          tileset: request.tileset,
          doodadId: 0,
          startTileGroup: 200,
        ),
        source: StarCraftPlacementCatalogSource.localData,
        availability: StarCraftPlacementAvailability.placeable,
        doodadRecipe: DoodadPlacementRecipe(
          tileset: request.tileset,
          startTileGroup: 200,
          doodadType: 0,
          width: 1,
          height: 1,
          centerOffsetX: 16,
          centerOffsetY: 16,
          footprint: [
            DoodadFootprintCell(
              x: 0,
              y: 0,
              rawTileValue: 3200,
              requiredTileGroup: 200,
            ),
          ],
        ),
      ),
    ],
  );
}

Widget _createTestApp({
  EudProjectWorkspace? eudProjectWorkspace,
  EditorCommandDispatcher? dispatcher,
  OpenMapController? openMapController,
  SaveMapController? saveMapController,
  EudSourceController? eudSourceController,
  EudBuildController? eudBuildController,
  OperationProgressController? operationProgressController,
  RecentProjectsService? recentProjectsService,
  InMemorySettingsStore? settingsStore,
  StarCraftDataAssetSettingsController? starCraftDataAssetSettingsController,
  TerrainEditingController? terrainEditingController,
  MapLayerController? mapLayerController,
  ObjectEditingController? objectEditingController,
  ObjectPaletteController? objectPaletteController,
  PlacementCatalogController? placementCatalogController,
  TerrainTileTextureController? terrainTileTextureController,
  ObjectSpriteTextureController? objectSpriteTextureController,
}) {
  final resolvedSettingsStore = settingsStore ?? InMemorySettingsStore();
  final resolvedProgressController =
      operationProgressController ?? OperationProgressController();
  final resolvedRecentProjectsService =
      recentProjectsService ?? RecentProjectsService(resolvedSettingsStore);
  final resolvedEudSourceController =
      eudSourceController ?? EudSourceController();
  final resolvedEudBuildController =
      eudBuildController ??
      EudBuildController(
        buildGateway: _UnusedEudCompilerGateway(),
        diagnosticParser: const IgnoreEudCompilerDiagnostics(),
        operationProgressController: resolvedProgressController,
      );
  final resolvedFingerprintGateway = _FakeMapFileFingerprintGateway();
  final resolvedOpenMapController =
      openMapController ??
      OpenMapController(
        archiveGateway: _UnusedMapArchiveGateway(),
        filePicker: _FakeMapFilePicker(null),
        fingerprintGateway: resolvedFingerprintGateway,
        recentProjectsService: resolvedRecentProjectsService,
        operationProgressController: resolvedProgressController,
      );
  final resolvedTerrainEditingController =
      terrainEditingController ??
      TerrainEditingController(openMapController: resolvedOpenMapController);
  final resolvedMapLayerController = mapLayerController ?? MapLayerController();
  final resolvedObjectEditingController =
      objectEditingController ??
      ObjectEditingController(
        openMapController: resolvedOpenMapController,
        mapLayerController: resolvedMapLayerController,
      );
  final resolvedObjectPaletteController =
      objectPaletteController ??
      ObjectPaletteController(
        objectEditingController: resolvedObjectEditingController,
        mapLayerController: resolvedMapLayerController,
      );
  final resolvedTerrainTileTextureController =
      terrainTileTextureController ??
      TerrainTileTextureController(
        loader: TerrainTileAtlasLoader(
          gateway: _UnusedStarCraftTileAtlasGateway(),
        ),
      );
  final resolvedObjectSpriteTextureController =
      objectSpriteTextureController ??
      ObjectSpriteTextureController(
        loader: ObjectSpriteAtlasLoader(
          gateway: _UnusedStarCraftObjectAtlasGateway(),
        ),
      );
  final resolvedSaveMapController =
      saveMapController ??
      SaveMapController(
        archiveGateway: _UnusedMapArchiveGateway(),
        filePicker: _FakeMapFilePicker(null),
        fingerprintGateway: resolvedFingerprintGateway,
        saveFileGateway: _UnusedMapSaveFileGateway(),
        openMapController: resolvedOpenMapController,
        operationProgressController: resolvedProgressController,
      );
  final resolvedDispatcher =
      dispatcher ??
      EditorCommandDispatcher({
        EditorCommandId.openMap: (argument) async {
          await resolvedOpenMapController.open(
            sourcePath: argument is String ? argument : null,
          );
        },
        EditorCommandId.saveAs: (_) async {
          await resolvedSaveMapController.saveAs();
        },
        EditorCommandId.newEudSource: (_) {
          resolvedEudSourceController.createUntitled();
        },
        EditorCommandId.buildEud: (_) async {
          await resolvedEudBuildController.start();
        },
        EditorCommandId.cancelEudBuild: (_) async {
          await resolvedEudBuildController.cancel();
        },
      });
  final resolvedStarCraftDataAssetSettingsController =
      starCraftDataAssetSettingsController ??
      StarCraftDataAssetSettingsController(
        settingsStore: resolvedSettingsStore,
        directoryPicker: const _FakeDirectoryPicker(),
        inspector: const _FakeStarCraftDataAssetInspector(),
      );
  final resolvedPlacementCatalogController =
      placementCatalogController ??
      PlacementCatalogController(
        openMapController: resolvedOpenMapController,
        objectEditingController: resolvedObjectEditingController,
        terrainEditingController: resolvedTerrainEditingController,
      );
  return StarCraftMapEditorApp(
    dependencies: EditorAppDependencies(
      commandDispatcher: resolvedDispatcher,
      openMapController: resolvedOpenMapController,
      saveMapController: resolvedSaveMapController,
      eudBuildController: resolvedEudBuildController,
      eudSourceController: resolvedEudSourceController,
      eudProjectWorkspace: eudProjectWorkspace,
      operationProgressController: resolvedProgressController,
      recentProjectsService: resolvedRecentProjectsService,
      settingsStore: resolvedSettingsStore,
      starCraftDataAssetSettingsController:
          resolvedStarCraftDataAssetSettingsController,
      terrainEditingController: resolvedTerrainEditingController,
      mapLayerController: resolvedMapLayerController,
      objectEditingController: resolvedObjectEditingController,
      objectPaletteController: resolvedObjectPaletteController,
      placementCatalogController: resolvedPlacementCatalogController,
      terrainTileTextureController: resolvedTerrainTileTextureController,
      objectSpriteTextureController: resolvedObjectSpriteTextureController,
    ),
  );
}

EudBuildPlan _eudBuildRequest(String buildId) {
  return EudBuildPlan(
    buildId: buildId,
    configuration: EudBuildConfiguration(
      baseMapPath: r'C:\Project\base\Base.scx',
      sourceRootPath: r'C:\Project\src',
      entrySourcePath: r'C:\Project\src\main.eps',
      outputMapPath: r'C:\Project\build\Output.scx',
    ),
    tool: EudToolInfo(
      pathSource: EudToolPathSource.projectProfile,
      installationPath: r'C:\Tools\euddraft',
      executablePath: r'C:\Tools\euddraft\euddraft.exe',
      versionFilePath: r'C:\Tools\euddraft\VERSION',
      version: EudToolVersion.parse('0.10.2.5'),
      companionPaths: const [r'C:\Tools\euddraft\python3.dll'],
    ),
    timeout: const Duration(minutes: 2),
  );
}

final class _FakeDirectoryPicker implements DirectoryPicker {
  const _FakeDirectoryPicker([this.path]);

  final String? path;

  @override
  Future<String?> pickStarCraftInstallationDirectory() async => path;
}

final class _FakeStarCraftDataAssetInspector
    implements StarCraftDataAssetInspector {
  const _FakeStarCraftDataAssetInspector({this.ready = true});

  final bool ready;

  @override
  Future<StarCraftDataAssetInspection> inspect(String installationPath) async {
    if (!ready) {
      return StarCraftDataAssetInspection(
        installationPath: installationPath,
        requiredAssetCount: 40,
        foundAssetCount: 39,
        storageProduct: 's1',
        storageBuildNumber: 13515,
        helperVersion: '0.1.0',
        cascLibRevision: '4971d363e665551ac4142f541e5f2d71f1cda653',
        totalAssetBytes: 1024,
        missingRelativePaths: const [r'tileset\badlands.cv5'],
        diagnostics: const [
          EditorDiagnostic(
            code: StarCraftDataAssetDiagnosticCodes.filesMissing,
            message: 'One required StarCraft tileset asset file is missing.',
            severity: DiagnosticSeverity.warning,
            stage: DiagnosticStage.validate,
          ),
        ],
      );
    }
    return StarCraftDataAssetInspection(
      installationPath: installationPath,
      requiredAssetCount: 0,
      foundAssetCount: 0,
    );
  }
}

final class _RenderableStarCraftDataAssetInspector
    implements StarCraftDataAssetInspector {
  const _RenderableStarCraftDataAssetInspector();

  @override
  Future<StarCraftDataAssetInspection> inspect(String installationPath) async {
    return StarCraftDataAssetInspection(
      installationPath: installationPath,
      requiredAssetCount: 40,
      foundAssetCount: 40,
      storageProduct: 's1',
      storageBuildNumber: 13515,
      helperVersion: '0.3.0',
      cascLibRevision: 'pinned-casc',
      totalAssetBytes: 1024,
    );
  }
}

final class _RenderingStarCraftTileAtlasGateway
    implements StarCraftTileAtlasGateway {
  final List<StarCraftTileAtlasRequest> requests = [];

  @override
  Future<StarCraftTileAtlasResult> render(
    StarCraftTileAtlasRequest request,
  ) async {
    requests.add(request);
    return StarCraftTileAtlasResult(
      request: request,
      tileSize: 32,
      columns: request.rawValues.length,
      rows: 1,
      rawValues: request.rawValues,
      rgbaBytes: Uint8List(request.rawValues.length * 32 * 32 * 4),
      unsupportedRawValues: const [],
      storageProduct: 's1',
      storageBuildNumber: 13515,
      helperVersion: '0.3.0',
      cascLibRevision: 'pinned-casc',
      totalAssetBytes: 1024,
    );
  }
}

final class _RenderingStarCraftObjectAtlasGateway
    implements StarCraftObjectAtlasGateway {
  final List<StarCraftObjectAtlasRequest> requests = [];

  @override
  Future<void> cancel(String operationId) async {}

  @override
  Future<StarCraftObjectAtlasResult> render(
    StarCraftObjectAtlasRequest request,
  ) async {
    requests.add(request);
    return StarCraftObjectAtlasResult(
      request: request,
      entries: [
        for (final key in request.objects)
          StarCraftObjectAtlasEntry(
            key: key,
            spriteId: 1,
            imageId: 2,
            width: 8,
            height: 8,
            anchorX: 4,
            anchorY: 4,
            frameIndex: 0,
            rgbaBytes: Uint8List(8 * 8 * 4),
          ),
      ],
      unsupportedObjects: const [],
      storageProduct: 's1',
      storageBuildNumber: 13515,
      helperVersion: '0.3.0',
      cascLibRevision: 'pinned-casc',
      totalAssetBytes: 1024,
    );
  }
}

final class _BorrowedTerrainTextureFactory
    implements TerrainTileTextureFactory {
  _BorrowedTerrainTextureFactory(this.image);

  final ui.Image image;
  int disposedTextures = 0;

  @override
  Future<TerrainTileTexture> create(Uint8List rgbaBytes) async {
    return _BorrowedTerrainTexture(image, () => disposedTextures++);
  }
}

final class _BorrowedTerrainTexture implements TerrainTileTexture {
  _BorrowedTerrainTexture(this.image, this.onDispose);

  @override
  final ui.Image image;
  final VoidCallback onDispose;
  bool _disposed = false;

  @override
  int get width => image.width;

  @override
  int get height => image.height;

  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    onDispose();
  }
}

final class _BorrowedObjectTextureFactory
    implements ObjectSpriteTextureFactory {
  _BorrowedObjectTextureFactory(this.image);

  final ui.Image image;
  int disposedTextures = 0;

  @override
  Future<ObjectSpriteTexture> create(ObjectSpriteRgbaFrame frame) async {
    return _BorrowedObjectTexture(
      frame: frame,
      image: image,
      onDispose: () => disposedTextures++,
    );
  }
}

final class _BorrowedObjectTexture implements ObjectSpriteTexture {
  _BorrowedObjectTexture({
    required ObjectSpriteRgbaFrame frame,
    required this.image,
    required this.onDispose,
  }) : spriteId = frame.spriteId,
       imageId = frame.imageId,
       width = frame.width,
       height = frame.height,
       anchorX = frame.anchorX,
       anchorY = frame.anchorY,
       frameIndex = frame.frameIndex;

  @override
  final int spriteId;
  @override
  final int imageId;
  @override
  final int width;
  @override
  final int height;
  @override
  final int anchorX;
  @override
  final int anchorY;
  @override
  final int frameIndex;
  @override
  final ui.Image image;
  final VoidCallback onDispose;
  bool _disposed = false;

  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    onDispose();
  }
}

final class _UnusedEudCompilerGateway implements EudBuildGateway {
  @override
  Stream<EudBuildEvent> build(EudBuildPlan request) {
    throw StateError('The EUD compiler gateway is not used by this test.');
  }

  @override
  Future<bool> cancel(String buildId) async => false;
}

final class _UnusedStarCraftTileAtlasGateway
    implements StarCraftTileAtlasGateway {
  @override
  Future<StarCraftTileAtlasResult> render(StarCraftTileAtlasRequest request) {
    throw StateError('The StarCraft tile gateway is not used by this test.');
  }
}

final class _UnusedStarCraftObjectAtlasGateway
    implements StarCraftObjectAtlasGateway {
  @override
  Future<void> cancel(String operationId) async {}

  @override
  Future<StarCraftObjectAtlasResult> render(
    StarCraftObjectAtlasRequest request,
  ) {
    throw StateError('The StarCraft object gateway is not used by this test.');
  }
}

final class _ScriptedEudCompilerGateway implements EudBuildGateway {
  @override
  Stream<EudBuildEvent> build(EudBuildPlan request) {
    return Stream.fromIterable([
      EudBuildEvent.started(
        buildId: request.buildId,
        toolVersion: request.tool.version,
      ),
      EudBuildEvent.stdoutLine(
        buildId: request.buildId,
        text: 'Compiling main.eps',
      ),
      EudBuildEvent.stderrLine(buildId: request.buildId, text: 'Test warning'),
      EudBuildEvent.finalizing(buildId: request.buildId),
      EudBuildEvent.succeeded(buildId: request.buildId, exitCode: 0),
    ]);
  }

  @override
  Future<bool> cancel(String buildId) async => false;
}

final class _DiagnosticEudCompilerGateway implements EudBuildGateway {
  @override
  Stream<EudBuildEvent> build(EudBuildPlan request) {
    return Stream.fromIterable([
      EudBuildEvent.started(
        buildId: request.buildId,
        toolVersion: request.tool.version,
      ),
      EudBuildEvent.stderrLine(
        buildId: request.buildId,
        text:
            r'[Error 7041] Module "C:\Project\EUD Source\main.eps" '
            'Line 14 : Undefined function SpawnBoss',
      ),
      EudBuildEvent.failed(
        buildId: request.buildId,
        diagnostic: const EditorDiagnostic(
          code: 'EUD_TEST_PYTHON_FAILURE',
          message: 'A Python helper failed.',
          severity: DiagnosticSeverity.error,
          stage: DiagnosticStage.compile,
          filePath: r'C:\Project\EUD Source\helpers.py',
          sourceLine: 8,
          sourceColumn: 5,
        ),
        exitCode: 1,
      ),
    ]);
  }

  @override
  Future<bool> cancel(String buildId) async => false;
}

final class _CancellableEudCompilerGateway implements EudBuildGateway {
  final StreamController<EudBuildEvent> _events =
      StreamController<EudBuildEvent>();

  String? cancelledBuildId;

  @override
  Stream<EudBuildEvent> build(EudBuildPlan request) {
    scheduleMicrotask(() {
      _events.add(
        EudBuildEvent.started(
          buildId: request.buildId,
          toolVersion: request.tool.version,
        ),
      );
    });
    return _events.stream;
  }

  @override
  Future<bool> cancel(String buildId) async {
    cancelledBuildId = buildId;
    _events.add(
      EudBuildEvent.cancelled(
        buildId: buildId,
        diagnostic: const EditorDiagnostic(
          code: 'EUD_TEST_CANCELLED',
          message: 'Test build cancelled.',
          severity: DiagnosticSeverity.error,
          stage: DiagnosticStage.compile,
        ),
      ),
    );
    await _events.close();
    return true;
  }
}

class _FakeMapFilePicker implements MapFilePicker {
  _FakeMapFilePicker(this.path);

  final String? path;

  @override
  Future<String?> pickMapPath() async => path;

  @override
  Future<String?> pickSaveMapPath({required String suggestedName}) async =>
      null;
}

class _FakeMapArchiveGateway implements MapArchiveGateway {
  _FakeMapArchiveGateway(this.result);

  final MapArchiveOpenResult result;

  @override
  Future<MapArchiveOpenResult> open(MapArchiveOpenRequest request) async {
    return result;
  }

  @override
  Future<MapArchiveWriteResult> writeTemporary(MapArchiveWriteRequest request) {
    throw UnimplementedError();
  }

  @override
  Future<bool> cancel(String operationId) async => false;
}

class _UnusedMapArchiveGateway implements MapArchiveGateway {
  @override
  Future<MapArchiveOpenResult> open(MapArchiveOpenRequest request) {
    throw StateError('The archive gateway is not used by this test.');
  }

  @override
  Future<MapArchiveWriteResult> writeTemporary(MapArchiveWriteRequest request) {
    throw StateError('The archive gateway is not used by this test.');
  }

  @override
  Future<bool> cancel(String operationId) async => false;
}

class _UnusedMapSaveFileGateway implements MapSaveFileGateway {
  @override
  Future<void> cleanup(MapSaveWorkspace workspace) async {}

  @override
  Future<MapSaveWorkspace> createWorkspace(String destinationPath) {
    throw StateError('The save file gateway is not used by this test.');
  }

  @override
  Future<bool> destinationExists(String path) async => false;

  @override
  Future<MapSavePromotionResult> promote({
    required MapSaveWorkspace workspace,
    required String destinationPath,
    required bool replaceExisting,
  }) {
    throw StateError('The save file gateway is not used by this test.');
  }

  @override
  Future<bool> refersToSameLocation(String leftPath, String rightPath) async =>
      false;
}

class _FakeMapFileFingerprintGateway implements MapFileFingerprintGateway {
  @override
  Future<MapFileFingerprint> fingerprint(String path) async {
    return MapFileFingerprint(
      sizeBytes: 4096,
      modifiedAt: DateTime.utc(2026, 7, 26, 12),
      sha256Digest:
          '1111111111111111111111111111111111111111111111111111111111111111',
    );
  }
}

ExtractedMap _createExtractedMap({
  bool includeMapInformation = false,
  bool activeP8 = false,
  int unitOwner = 0,
}) {
  const mapWidth = 64;
  const mapHeight = 96;
  final terrainPayload = Uint8List(mapWidth * mapHeight * 2);
  final terrainData = ByteData.sublistView(terrainPayload);
  for (var index = 0; index < mapWidth * mapHeight; index++) {
    terrainData.setUint16(
      index * 2,
      index == 1 ? 0x4000 : index % 32,
      Endian.little,
    );
  }
  final locationPayload = Uint8List(
    ChkLocationSectionView.originalLocationCount * ChkLocation.recordLength,
  );
  ByteData.sublistView(locationPayload)
    ..setUint32(0, 32, Endian.little)
    ..setUint32(4, 32, Endian.little)
    ..setUint32(8, 96, Endian.little)
    ..setUint32(12, 96, Endian.little)
    ..setUint16(16, 1, Endian.little)
    ..setUint16(18, 0x3f, Endian.little);
  final chkBytes = _chkBytes([
    _section('TYPE', [0x52, 0x41, 0x57, 0x53]),
    _section('VER ', [206, 0]),
    _section('IVER', [10, 0]),
    _section('DIM ', [mapWidth, 0, mapHeight, 0]),
    _section('ERA ', [4, 0]),
    _section('MTXM', terrainPayload),
    _section('UNIT', _unitRecord(64, 64)..[16] = unitOwner),
    _section('DD2 ', _doodadRecord(64, 64)),
    _section('THG2', _spriteRecord(64, 64)),
    _section('MRGN', locationPayload),
    _section('STR ', _legacyStringTable(['Existing'])),
    if (includeMapInformation) _section('SPRP', [1, 0, 1, 0]),
    if (includeMapInformation)
      _section('OWNR', List.filled(12, 0)..[7] = activeP8 ? 6 : 0),
    if (includeMapInformation) _section('SIDE', List.filled(12, 1)),
    if (includeMapInformation) _section('COLR', [0, 1, 2, 3, 4, 5, 6, 7]),
    if (includeMapInformation) _section('UNIx', List<int>.filled(4168, 0)),
    if (includeMapInformation) _section('PUNI', List<int>.filled(5700, 0)),
    if (includeMapInformation) _section('UPGx', List<int>.filled(794, 0)),
    if (includeMapInformation) _section('PUPx', List<int>.filled(2318, 0)),
    if (includeMapInformation) _section('TECx', List<int>.filled(396, 0)),
    if (includeMapInformation)
      _section(
        'PTEx',
        List<int>.filled(1672, 0)
          ..[2] = 7
          ..[1146] = 9,
      ),
    if (includeMapInformation) _section('FORC', List<int>.filled(20, 0)),
  ]);
  return ExtractedMap(
    sourcePath: r'C:\Maps\Arena.scx',
    scenarioChkBytes: chkBytes,
    metadata: MapArchiveMetadata(
      archiveSizeBytes: 4096,
      formatVersion: 1,
      totalEntryCount: 1,
      listingComplete: true,
      entries: [
        MapArchiveEntryMetadata(
          path: MapArchiveEntryPaths.scenarioChk,
          uncompressedSizeBytes: chkBytes.length,
          compressedSizeBytes: chkBytes.length,
          flags: 0x80000000,
          locale: 0,
          nameIsSynthetic: false,
        ),
      ],
    ),
  );
}

Uint8List _legacyStringTable(List<String> strings) {
  final encoded = strings.map(utf8.encode).toList(growable: false);
  final headerLength = 2 + strings.length * 2;
  final payloadLength =
      headerLength +
      encoded.fold<int>(0, (sum, bytes) => sum + bytes.length + 1);
  final payload = Uint8List(payloadLength);
  final data = ByteData.sublistView(payload)
    ..setUint16(0, strings.length, Endian.little);
  var offset = headerLength;
  for (var index = 0; index < encoded.length; index++) {
    data.setUint16(2 + index * 2, offset, Endian.little);
    payload.setAll(offset, encoded[index]);
    offset += encoded[index].length + 1;
  }
  return payload;
}

Uint8List _unitRecord(int x, int y) {
  final bytes = Uint8List(ChkUnitPlacement.recordLength);
  ByteData.sublistView(bytes)
    ..setUint16(4, x, Endian.little)
    ..setUint16(6, y, Endian.little)
    ..setUint16(8, 1, Endian.little);
  return bytes;
}

Uint8List _doodadRecord(int x, int y) {
  final bytes = Uint8List(ChkDoodadPlacement.recordLength);
  ByteData.sublistView(bytes)
    ..setUint16(0, 1, Endian.little)
    ..setUint16(2, x, Endian.little)
    ..setUint16(4, y, Endian.little);
  return bytes;
}

Uint8List _spriteRecord(int x, int y) {
  final bytes = Uint8List(ChkSpritePlacement.recordLength);
  ByteData.sublistView(bytes)
    ..setUint16(0, 1, Endian.little)
    ..setUint16(2, x, Endian.little)
    ..setUint16(4, y, Endian.little);
  return bytes;
}

Uint8List _section(String name, List<int> payload) {
  final bytes = Uint8List(8 + payload.length);
  bytes.setRange(0, 4, name.codeUnits);
  ByteData.sublistView(bytes).setUint32(4, payload.length, Endian.little);
  bytes.setRange(8, bytes.length, payload);
  return bytes;
}

Uint8List _chkBytes(List<Uint8List> sections) {
  final builder = BytesBuilder(copy: false);
  for (final section in sections) {
    builder.add(section);
  }
  return builder.takeBytes();
}
