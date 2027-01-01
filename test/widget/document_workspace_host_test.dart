import 'dart:ui' show AppExitResponse;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starcraft_map_editor/app/app.dart';
import 'package:starcraft_map_editor/app/document_workspace_host.dart';
import 'package:starcraft_map_editor/domain/chk/typed/chk_scenario_text_editor.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/map_canvas.dart';
import '../fixtures/multi_map_fixture.dart';

Future<void> _dispose(WidgetTester tester, MultiMapFixture f) async {
  f.beforeDispose = null;
  await tester.pumpWidget(const SizedBox());
  var done = false;
  final task = f.dispose().whenComplete(() => done = true);
  for (var i = 0; i < 50 && !done; i++) {
    await tester.pump(const Duration(milliseconds: 1));
  }
  expect(done, isTrue, reason: 'All document resources must finish disposal.');
  await task;
}

void main() {
  testWidgets('applied map title survives undo and redo from the map tab', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final f = MultiMapFixture(), doc = f.addMap();
    f.beforeDispose = () => tester.binding.endOfFrame;
    addTearDown(() => _dispose(tester, f));
    await tester.pumpWidget(
      StarCraftMapEditorApp(dependencies: doc.value, workspace: f.workspace),
    );
    await tester.pumpAndSettle();
    String title() => const ChkScenarioTextEditor()
        .read(doc.maps.state.session!.rawDocument)
        .title;
    final before = title();
    Future<void> tap(String key) async {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    Future<void> control(LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
    }

    await tap('map-settings-tab');
    await tester.enterText(
      find.byKey(const Key('map-information-title')),
      'M8 확인',
    );
    await tester.pumpAndSettle();
    await tap('map-information-apply');
    expect(title(), 'M8 확인');
    await tap('map-document-tab');
    await control(LogicalKeyboardKey.keyZ);
    expect(title(), before);
    await control(LogicalKeyboardKey.keyY);
    expect(title(), 'M8 확인');
    await tap('map-settings-tab');
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('map-information-title')))
          .controller!
          .text,
      title(),
    );
  });
  testWidgets('keyboard creates a map, focuses its canvas and selects a tile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final f = MultiMapFixture(), a = f.workspace.addEmpty();
    addTearDown(() => _dispose(tester, f));
    await f.settings.writeString('starcraftInstallationPath', r'C:\SC');
    await tester.pumpWidget(
      StarCraftMapEditorApp(dependencies: a.value, workspace: f.workspace),
    );
    await f.assets.load();
    await tester.pumpAndSettle();
    Future<void> press(LogicalKeyboardKey key, {bool ctrl = false}) async {
      if (ctrl) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(key);
      if (ctrl) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.keyN, ctrl: true);
    expect(find.byKey(const Key('new-map-title')), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);
    tester.testTextInput.enterText('키보드 지도');
    await tester.pump();
    await press(LogicalKeyboardKey.enter, ctrl: true);
    expect(f.workspace.documents, hasLength(1));
    bool tileFocused() {
      final key = FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<InkWell>()
          ?.key;
      return key is ValueKey<String> && key.value.startsWith('new-map-tile-');
    }

    for (var i = 0; i < 60 && !tileFocused(); i++) {
      await press(LogicalKeyboardKey.tab);
    }
    expect(
      tileFocused(),
      isTrue,
      reason: FocusManager.instance.primaryFocus.toString(),
    );
    await press(LogicalKeyboardKey.enter);
    const title = TextEditingValue(
      text: '키보드 지ㄷ',
      selection: TextSelection.collapsed(offset: 6),
      composing: TextRange(start: 5, end: 6),
    );
    await tester.showKeyboard(find.byKey(const Key('new-map-title')));
    tester.testTextInput.updateEditingValue(title);
    await tester.pump();
    await press(LogicalKeyboardKey.enter, ctrl: true);
    expect(f.workspace.documents, hasLength(1));
    tester.testTextInput.updateEditingValue(
      title.copyWith(text: '키보드 지도', composing: TextRange.empty),
    );
    await tester.pump();
    await press(LogicalKeyboardKey.enter, ctrl: true);
    expect(f.workspace.documents, hasLength(2));
    final doc = f.workspace.active!;
    expect(doc.maps.state.session, isNotNull);
    final scenario = const ChkScenarioTextEditor().read(
      doc.maps.state.session!.rawDocument,
    );
    expect(scenario.title, '키보드 지도');
    final platform = tester.binding.platformDispatcher;
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    for (final contrast in [true, false]) {
      platform.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
        highContrast: contrast,
      );
      await tester.pumpAndSettle();
      final rail = tester.widget<ColoredBox>(
        find.byKey(const Key('rail-surface')),
      );
      expect(rail.color, contrast ? Colors.black : isNot(Colors.black));
      if (contrast) {
        final map = find.byKey(const Key('map-document-tab'));
        final catalog = find.byKey(const Key('placement-catalog-tab'));
        Focus.of(
          tester.element(
            find.descendant(of: map, matching: find.byType(Text)).first,
          ),
        ).requestFocus();
        await tester.pumpAndSettle();
        Color? outline(Finder destination) {
          final box = tester.widget<DecoratedBox>(
            find.descendant(
              of: destination,
              matching: find.byKey(const Key('contrast-focus-outline')),
            ),
          );
          return ((box.decoration as BoxDecoration).border as Border?)
              ?.top
              .color;
        }

        expect(outline(map), Colors.black);
        await press(LogicalKeyboardKey.tab);
        expect(outline(map), isNull);
        expect(outline(catalog), Colors.yellow);
      }
    }
    await press(LogicalKeyboardKey.f6);
    expect(find.byKey(const Key('map-canvas-focus')), findsOneWidget);
    await press(LogicalKeyboardKey.keyV);
    await press(LogicalKeyboardKey.home, ctrl: true);
    await press(LogicalKeyboardKey.arrowRight, ctrl: true);
    expect(find.byKey(const Key('map-keyboard-tile')), findsOneWidget);
    await press(LogicalKeyboardKey.enter);
    expect(doc.value.terrainEditingController.state.selectedTile, isNotNull);
    await press(LogicalKeyboardKey.keyW, ctrl: true);
    bool closeFocused() =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<TextButton>()
            ?.key ==
        const Key('workspace-close-discard');
    for (var i = 0; i < 4 && !closeFocused(); i++) {
      await press(LogicalKeyboardKey.tab);
    }
    expect(closeFocused(), isTrue);
    await press(LogicalKeyboardKey.enter);
    expect(f.workspace.documents, hasLength(1));
    await press(LogicalKeyboardKey.keyN, ctrl: true);
    expect(find.byKey(const Key('create-new-map')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'switching and closing an earlier map retain B canvas identity and unapplied settings draft',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final f = MultiMapFixture(), a = f.addMap(), b = f.addMap(tile: 2);
      f.beforeDispose = () => tester.binding.endOfFrame;
      addTearDown(() => _dispose(tester, f));
      await tester.pumpWidget(
        StarCraftMapEditorApp(dependencies: b.value, workspace: f.workspace),
      );
      await tester.pumpAndSettle();
      final beforeCanvas = tester.state(find.byType(MapCanvas).first),
          beforeB = b.maps.state.session;
      await tester.tap(find.byKey(const Key('map-settings-tab')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('map-information-title')),
        'B unapplied title',
      );
      await tester.pump();
      final field = tester
          .widget<TextField>(find.byKey(const Key('map-information-title')))
          .controller;
      await tester.tap(find.byKey(ValueKey('workspace-tab-${a.id}')));
      await tester.pumpAndSettle();
      expect(f.workspace.active, same(a));
      await tester.tap(find.byKey(ValueKey('workspace-tab-${b.id}')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('map-information-title')))
            .controller,
        same(field),
      );
      expect(field!.text, 'B unapplied title');
      expect(b.maps.state.session, same(beforeB));
      await tester.tap(find.byKey(ValueKey('workspace-close-${a.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('workspace-close-cancel')));
      await tester.pumpAndSettle();
      expect(f.workspace.documents.length, 2);
      await tester.tap(find.byKey(ValueKey('workspace-close-${a.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('workspace-close-discard')));
      await tester.pumpAndSettle();
      expect(f.workspace.documents, [b]);
      expect(field.text, 'B unapplied title');
      final canvasFinder = find.descendant(
        of: find.byKey(
          ValueKey('workspace-editor-${b.id}'),
          skipOffstage: false,
        ),
        matching: find.byType(MapCanvas, skipOffstage: false),
        skipOffstage: false,
      );
      expect(tester.state(canvasFinder.first), same(beforeCanvas));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'exit cancellation keeps every tab; later changed revisions cannot reuse old approval',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final f = MultiMapFixture(), a = f.addMap(), b = f.addMap();
      addTearDown(() => _dispose(tester, f));
      await tester.pumpWidget(
        StarCraftMapEditorApp(dependencies: b.value, workspace: f.workspace),
      );
      await tester.pumpAndSettle();
      final observer =
          tester.state(find.byType(DocumentWorkspaceHost))
              as WidgetsBindingObserver;
      final first = observer.didRequestAppExit();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('workspace-close-discard')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('workspace-close-cancel')));
      await tester.pumpAndSettle();
      expect(await first, AppExitResponse.cancel);
      expect(f.workspace.documents, [a, b]);
      final second = observer.didRequestAppExit();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('workspace-close-discard')));
      await tester.pumpAndSettle();
      a.sources.createUntitled(initialText: 'late A source');
      await tester.pump();
      await tester.tap(find.byKey(const Key('workspace-close-discard')));
      await tester.pumpAndSettle();
      expect(await second, AppExitResponse.cancel);
      expect(f.workspace.documents, [a, b]);
      final approved = observer.didRequestAppExit();
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(const Key('workspace-close-discard')));
        await tester.pumpAndSettle();
      }
      expect(await approved, AppExitResponse.exit);
    },
  );
  testWidgets('new map cancellation leaves both source documents unchanged', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final f = MultiMapFixture(), a = f.addMap(), b = f.addMap();
    final sa = a.maps.state.session, sb = b.maps.state.session;
    addTearDown(() => _dispose(tester, f));
    await tester.pumpWidget(
      StarCraftMapEditorApp(dependencies: b.value, workspace: f.workspace),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('workspace-new')));
    await tester.pumpAndSettle();
    expect(f.workspace.documents, [a, b]);
    // The wizard owns a separate unpublished controller, even before Create.
    final navigator = Navigator.of(tester.element(find.byType(Dialog).last));
    navigator.pop(false);
    await tester.pumpAndSettle();
    expect(a.maps.state.session, same(sa));
    expect(b.maps.state.session, same(sb));
    expect(f.workspace.documents, [a, b]);
    expect(tester.takeException(), isNull);
    await f.settings.writeString('starcraftInstallationPath', r'C:\SC');
    await f.assets.load();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('workspace-new')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('new-map-tile-1')));
    await tester.tap(find.byKey(const ValueKey('new-map-tile-1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('create-new-map')));
    await tester.pumpAndSettle();
    expect(f.workspace.documents.length, 3);
    expect(f.workspace.active!.maps.state.session, isNotNull);
    expect(a.maps.state.session, same(sa));
    expect(b.maps.state.session, same(sb));
  });
}
