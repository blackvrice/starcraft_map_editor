import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starcraft_map_editor/application/layers/map_layer_controller.dart';
import 'package:starcraft_map_editor/application/layers/selection_navigation_controller.dart';
import 'package:starcraft_map_editor/domain/chk/new_map_factory.dart';
import 'package:starcraft_map_editor/application/objects/object_sprite_atlas_loader.dart';
import 'package:starcraft_map_editor/application/ports/starcraft_object_atlas_gateway.dart';
import 'package:starcraft_map_editor/application/terrain/terrain_editing_controller.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/map_canvas.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/object_sprite_texture.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/terrain_tile_texture.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/terrain_tile_texture_controller.dart';

void main() {
  testWidgets(
    'keyboard brush clamps to map, ignores held Enter and cancels cursor during placement',
    (tester) async {
      final events = <String>[];
      Widget canvas({bool placing = false}) => MaterialApp(
        home: MapCanvas(
          mapWidth: 2,
          mapHeight: 2,
          rawTileValues: const [1, 2, 3, 4],
          editingTool: TerrainEditingTool.brush,
          isObjectPlacementActive: placing,
          onBrushStrokeStarted: () => events.add('begin'),
          onBrushStroke: (cells) =>
              events.add('${cells.single.x},${cells.single.y}'),
          onBrushStrokeEnded: () => events.add('end'),
        ),
      );
      await tester.pumpWidget(canvas());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-canvas-focus')), findsOneWidget);
      Future<void> move() async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        for (final key in [
          LogicalKeyboardKey.arrowUp,
          LogicalKeyboardKey.arrowLeft,
          LogicalKeyboardKey.arrowLeft,
        ]) {
          await tester.sendKeyEvent(key);
          await tester.pump();
        }
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      }

      await move();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      expect(events, ['begin', '0,0', 'end']);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.byKey(const Key('map-keyboard-tile')), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await move();
      await tester.pumpWidget(canvas(placing: true));
      await move();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(events, hasLength(3));
    },
  );
  testWidgets(
    'building ghost paints the verified box around an aligned center',
    (tester) async {
      final recorder = ui.PictureRecorder();
      final painter = MapCanvasPainter(
        layout: MapCanvasLayout.fit(
          viewportSize: const Size(256, 256),
          mapWidth: 8,
          mapHeight: 8,
          contentPadding: 0,
        ),
        rawTileValues: null,
        gridVisible: false,
        placementGhost: MapCanvasPlacementGhost(
          pointAt: (x, y) => (x: 96, y: 80),
          pointWidthPixels: 128,
          pointHeightPixels: 96,
        ),
        placementGhostTile: const TerrainTileCoordinate(x: 3, y: 2),
        placementGhostPixel: (x: 96, y: 80),
      );
      painter.paint(Canvas(recorder), const Size(256, 256));
      final picture = recorder.endRecording();
      final image = await tester.runAsync(() => picture.toImage(256, 256));
      final data = await tester.runAsync(
        () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
      );
      image!.dispose();
      picture.dispose();
      int green(int x, int y) => data!.getUint8((y * 256 + x) * 4 + 1);
      expect(green(32, 60), greaterThan(green(16, 60)));
      expect(green(160, 60), greaterThan(green(176, 60)));
      expect(green(90, 32), greaterThan(green(90, 16)));
      expect(green(90, 128), greaterThan(green(90, 144)));
    },
  );
  testWidgets(
    'grid visibility and spacing repaint pixels without changing click coordinates',
    (tester) async {
      final layout = MapCanvasLayout.fit(
        viewportSize: const Size(128, 128),
        mapWidth: 4,
        mapHeight: 4,
        contentPadding: 0,
      );
      Future<ByteData> render(bool visible, int spacing) async {
        final recorder = ui.PictureRecorder();
        final painter = MapCanvasPainter(
          layout: layout,
          rawTileValues: null,
          gridVisible: visible,
          gridSpacingPixels: spacing,
        );
        painter.paint(Canvas(recorder), const Size(128, 128));
        final picture = recorder.endRecording();
        final image = await tester.runAsync(() => picture.toImage(128, 128));
        final bytes = await tester.runAsync(
          () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
        );
        image!.dispose();
        picture.dispose();
        return bytes!;
      }

      final hidden = await render(false, 16);
      final visible = await render(true, 16);
      final wide = await render(true, 64);
      int green(ByteData data, int x, int y) =>
          data.getUint8((y * 128 + x) * 4 + 1);
      expect(green(visible, 16, 7), isNot(green(hidden, 16, 7)));
      expect(green(wide, 16, 7), green(hidden, 16, 7));
      expect(green(wide, 64, 7), isNot(green(hidden, 64, 7)));
      expect(
        MapCanvasPainter(
          layout: layout,
          rawTileValues: null,
          gridVisible: false,
        ).shouldRepaint(MapCanvasPainter(layout: layout, rawTileValues: null)),
        isTrue,
      );
      expect(layout.coordinateAt(const Offset(31, 63))!.pixelX, 31);
    },
  );
  testWidgets(
    'point ghost renders around aligned center instead of the raw tile',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MapCanvas(
              mapWidth: 4,
              mapHeight: 4,
              placementGhost: MapCanvasPlacementGhost(
                pointAt: (x, y) => (x: 64, y: 32),
              ),
            ),
          ),
        ),
      );
      final paintFinder = find.byKey(const Key('map-canvas-paint'));
      final first =
          tester.widget<CustomPaint>(paintFinder).painter! as MapCanvasPainter;
      final origin = tester.getTopLeft(find.byKey(const Key('map-canvas')));
      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await pointer.addPointer(location: origin);
      await pointer.moveTo(
        origin + first.layout.mapRect.topLeft + const Offset(17, 19),
      );
      await tester.pump();
      final painter =
          tester.widget<CustomPaint>(paintFinder).painter! as MapCanvasPainter;
      expect(painter.placementGhostPixel, (x: 64, y: 32));
      expect(
        painter.placementGhostTile,
        const TerrainTileCoordinate(x: 0, y: 0),
      );
      await pointer.removePointer();
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'point ghost preview receives the same exact pixels as the canvas click',
    (tester) async {
      final points = <(int, int)>[];
      (int, int)? click;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MapCanvas(
              mapWidth: 32,
              mapHeight: 32,
              isObjectPlacementActive: true,
              placementGhost: MapCanvasPlacementGhost(
                issueCodeAt: (_, _) =>
                    throw StateError('Point preview must not snap to tiles.'),
                issueCodeAtPixel: (x, y) {
                  points.add((x, y));
                  return 'LOCKED';
                },
                issueText: (_) => 'Layer locked',
              ),
              onSelectionRequested: (r) =>
                  click = (r.coordinate.pixelX, r.coordinate.pixelY),
            ),
          ),
        ),
      );
      final paint =
          tester
                  .widget<CustomPaint>(
                    find.byKey(const Key('map-canvas-paint')),
                  )
                  .painter!
              as MapCanvasPainter;
      final origin = tester.getTopLeft(find.byKey(const Key('map-canvas')));
      final target =
          origin +
          paint.layout.mapRect.topLeft +
          Offset(
            paint.layout.tileExtent * 3.23,
            paint.layout.tileExtent * 4.71,
          );
      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await pointer.addPointer(location: origin);
      await pointer.moveTo(target);
      await tester.pump();
      expect(points, isNotEmpty);
      expect(points.last.$1 % 32, isNot(0));
      expect(points.last.$2 % 32, isNot(0));
      expect(
        find.byKey(const Key('map-canvas-placement-issue')),
        findsOneWidget,
      );
      await tester.tapAt(target);
      await tester.pump();
      expect(click, points.last);
      await pointer.removePointer();
      expect(tester.takeException(), isNull);
    },
  );
  for (final size in [const Size(320, 240), const Size(800, 600)]) {
    testWidgets(
      'placement hover validates and clears without consuming input at $size',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var blocked = true;
        var active = true;
        var clicks = 0;
        final origins = <(int, int)>[];
        late StateSetter update;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  update = setState;
                  return MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(2)),
                    child: MapCanvas(
                      mapWidth: 32,
                      mapHeight: 32,
                      isObjectPlacementActive: active,
                      onSelectionRequested: (_) => clicks++,
                      placementGhost: active
                          ? MapCanvasPlacementGhost(
                              tileWidth: 2,
                              tileHeight: 2,
                              issueCodeAt: (x, y) {
                                origins.add((x, y));
                                return blocked ? 'TERRAIN_MISMATCH' : null;
                              },
                              issueText: (_) =>
                                  '이 두다드에 필요한 지형과 맞지 않습니다. 일치하는 지형을 선택하세요.',
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
          ),
        );
        MapCanvasPainter painter() =>
            tester
                    .widget<CustomPaint>(
                      find.byKey(const Key('map-canvas-paint')),
                    )
                    .painter!
                as MapCanvasPainter;
        final canvasOrigin = tester.getTopLeft(
          find.byKey(const Key('map-canvas')),
        );
        final target =
            canvasOrigin +
            painter().layout.mapRect.topLeft +
            Offset(
              painter().layout.tileExtent * 3.5,
              painter().layout.tileExtent * 3.5,
            );
        final pointer = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await pointer.addPointer(location: canvasOrigin);
        await pointer.moveTo(target);
        await tester.pump();
        expect(origins.last, (2, 2));
        expect(clicks, 0);
        expect(painter().placementIsBlocked, isTrue);
        final notice = find.byKey(const Key('map-canvas-placement-issue'));
        expect(notice, findsOneWidget);
        final noticeRect = tester.getRect(notice);
        expect(
          noticeRect.bottom,
          lessThan(
            tester.getRect(find.byKey(const Key('map-canvas-coordinate'))).top,
          ),
        );
        if (size.width >= 480) {
          expect(
            noticeRect.overlaps(
              tester.getRect(find.byKey(const Key('map-minimap'))),
            ),
            isFalse,
          );
        }
        await tester.tapAt(tester.getCenter(notice));
        await tester.pump();
        expect(clicks, 1);
        update(() => blocked = false);
        await tester.pump();
        expect(notice, findsNothing);
        expect(painter().placementIsBlocked, isFalse);
        update(() {
          blocked = true;
          active = false;
        });
        await tester.pump();
        expect(notice, findsNothing);
        update(() => active = true);
        await tester.pump();
        await pointer.moveTo(canvasOrigin + const Offset(1, 1));
        await tester.pump();
        expect(notice, findsNothing);
        await pointer.removePointer();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'placement painter draws rejected footprints red and accepted footprints green',
    (tester) async {
      Future<ByteData> render(bool blocked) async {
        final recorder = ui.PictureRecorder();
        final painter = MapCanvasPainter(
          layout: MapCanvasLayout.fit(
            viewportSize: const Size(128, 128),
            mapWidth: 4,
            mapHeight: 4,
            contentPadding: 0,
          ),
          rawTileValues: List.filled(16, 0),
          placementGhost: const MapCanvasPlacementGhost(
            tileWidth: 2,
            tileHeight: 2,
          ),
          placementGhostTile: const TerrainTileCoordinate(x: 2, y: 2),
          placementIsBlocked: blocked,
        );
        painter.paint(Canvas(recorder), const Size(128, 128));
        final picture = recorder.endRecording();
        final image = await tester.runAsync(() => picture.toImage(128, 128));
        picture.dispose();
        final pixels = await tester.runAsync(
          () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
        );
        image!.dispose();
        return pixels!;
      }

      final rejected = await render(true);
      final allowed = await render(false);
      final index = (48 * 128 + 32) * 4;
      expect(
        rejected.getUint8(index),
        greaterThan(rejected.getUint8(index + 1)),
      );
      expect(allowed.getUint8(index + 1), greaterThan(allowed.getUint8(index)));
    },
  );

  testWidgets(
    'navigation fits a 256 map, centers a pixel target and does not reapply on rebuild',
    (tester) async {
      tester.view.physicalSize = const Size(640, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final doc = const NewMapFactory().create(
        NewMapOptions(width: 256, height: 256, rawTileValue: 1),
      );
      MapNavigationTarget? target;
      var revision = 0, regions = 0;
      late StateSetter update;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                update = setState;
                return MapCanvas(
                  mapWidth: 256,
                  mapHeight: 256,
                  navigationTarget: target,
                  interactionRevision: revision,
                  onSelectionRegionRequested: (_) => regions++,
                );
              },
            ),
          ),
        ),
      );
      MapCanvasLayout layout() =>
          (tester
                      .widget<CustomPaint>(
                        find.byKey(const Key('map-canvas-paint')),
                      )
                      .painter!
                  as MapCanvasPainter)
              .layout;
      update(
        () => target = MapNavigationTarget(
          document: doc,
          left: 0,
          top: 0,
          right: 8192,
          bottom: 8192,
          fit: true,
        ),
      );
      await tester.pump();
      expect(layout().visibleTiles.left, 0);
      expect(layout().visibleTiles.rightExclusive, 256);
      expect(layout().visibleTiles.bottomExclusive, 256);
      update(
        () => target = MapNavigationTarget(
          document: doc,
          left: 4000,
          top: 4000,
          right: 4032,
          bottom: 4032,
          fit: true,
        ),
      );
      await tester.pump();
      final pixel = layout().coordinateAt(const Offset(320, 240))!;
      expect(pixel.pixelX, closeTo(4016, 1));
      expect(pixel.pixelY, closeTo(4016, 1));
      await tester.tap(find.byKey(const Key('map-canvas-zoom-out')));
      await tester.pump();
      final changed = layout().tileExtent;
      update(() {});
      await tester.pump();
      expect(layout().tileExtent, changed);
      final drag = await tester.startGesture(const Offset(320, 240));
      await drag.moveBy(const Offset(20, 20));
      await tester.pump();
      update(() => revision++);
      await tester.pump();
      await drag.up();
      await tester.pump();
      expect(regions, 0);
      expect(layout().tileExtent, changed);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'right click requests overlap choice and escape clears only canvas selection',
    (tester) async {
      var choices = 0, clears = 0, paints = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MapCanvas(
              mapWidth: 8,
              mapHeight: 8,
              onOverlapSelectionRequested: (_) => choices++,
              onSelectionCleared: () => clears++,
              onBrushStroke: (_) => paints++,
            ),
          ),
        ),
      );
      final location = _tileCenter(tester, x: 2, y: 2);
      final gesture = await tester.startGesture(
        location,
        buttons: kSecondaryMouseButton,
        kind: PointerDeviceKind.mouse,
      );
      await gesture.up();
      await tester.pump();
      expect(choices, 1);
      expect(paints, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(clears, 1);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'minimap navigates without painting and canvas tool shortcuts preserve text modifiers',
    (tester) async {
      tester.view.physicalSize = const Size(640, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var strokes = 0;
      TerrainEditingTool? tool;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MapCanvas(
              mapWidth: 128,
              mapHeight: 128,
              rawTileValues: List.filled(128 * 128, 1),
              editingTool: TerrainEditingTool.brush,
              onBrushStrokeStarted: () => strokes++,
              onBrushStroke: (_) {},
              onEditingToolRequested: (v) => tool = v,
            ),
          ),
        ),
      );
      MapCanvasPainter painter() =>
          tester
                  .widget<CustomPaint>(
                    find.byKey(const Key('map-canvas-paint')),
                  )
                  .painter!
              as MapCanvasPainter;
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const Key('map-canvas-zoom-in')));
        await tester.pump();
      }
      final before = painter().layout.visibleTiles.left;
      await tester.tapAt(
        tester.getTopLeft(find.byKey(const Key('map-minimap'))) +
            const Offset(136, 54),
      );
      await tester.pump();
      expect(painter().layout.visibleTiles.left, greaterThan(before));
      expect(strokes, 0);
      await tester.tapAt(const Offset(320, 240));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
      await tester.pump();
      expect(tool, TerrainEditingTool.rectangle);
      tool = null;
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(tool, isNull);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('renders map bounds, grid, visible range, and terrain mode', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(480, 320);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MapCanvas(
            mapWidth: 4,
            mapHeight: 2,
            rawTileValues: [1, 2, 3, 4, 5, 6, 7, 8],
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('map-canvas')), findsOneWidget);
    expect(find.byKey(const Key('map-canvas-paint')), findsOneWidget);
    expect(
      find.byKey(const Key('map-canvas-repaint-boundary')),
      findsOneWidget,
    );
    expect(find.text('Visible 0,0–4,2'), findsOneWidget);
    expect(find.text('Grid 1 tile'), findsOneWidget);
    expect(find.text('Raw fallback'), findsOneWidget);
    expect(find.text('Tile — · Pixel —'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final customPaint = tester.widget<CustomPaint>(
      find.byKey(const Key('map-canvas-paint')),
    );
    final painter = customPaint.painter! as MapCanvasPainter;
    expect(painter.layout.mapRect, const Rect.fromLTWH(176, 128, 128, 64));
    expect(painter.layout.tileExtent, 32);
    expect(painter.layout.visibleTiles.left, 0);
    expect(painter.layout.visibleTiles.top, 0);
    expect(painter.layout.visibleTiles.rightExclusive, 4);
    expect(painter.layout.visibleTiles.bottomExclusive, 2);
  });

  testWidgets('reports helper-rejected raw values as unsupported', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: MapCanvas(
            mapWidth: 2,
            mapHeight: 2,
            rawTileValues: [0, 0x3fff, 0x4000, 0xffff],
            terrainTextureState: TerrainTileTextureState(
              status: TerrainTileTextureStatus.unavailable,
              requestedRawValueCount: 4,
              unsupportedRawValues: [0x4000, 0xffff],
              fallbackRawValues: [0x4000, 0xffff],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Raw fallback · 2 unsupported'), findsOneWidget);
    final customPaint = tester.widget<CustomPaint>(
      find.byKey(const Key('map-canvas-paint')),
    );
    final painter = customPaint.painter! as MapCanvasPainter;
    expect(painter.rawTileValues, [0, 0x3fff, 0x4000, 0xffff]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('paints extended CV5 images before per-tile fallback', (
    tester,
  ) async {
    final rgba = Uint8List(32 * 32 * 4);
    for (var offset = 0; offset < rgba.length; offset += 4) {
      rgba[offset] = 255;
      rgba[offset + 3] = 255;
    }
    final texture = await tester.runAsync(
      () => const UiTerrainTileTextureFactory().create(rgba),
    );
    expect(texture, isNotNull);
    final resolvedTexture = texture!;
    addTearDown(resolvedTexture.dispose);
    final textureState = TerrainTileTextureState(
      status: TerrainTileTextureStatus.partial,
      requestedRawValueCount: 2,
      textures: {1: resolvedTexture},
      unsupportedRawValues: const [0x4000],
      fallbackRawValues: const [0x4000],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: MapCanvas(
            mapWidth: 2,
            mapHeight: 1,
            rawTileValues: const [1, 0x4000],
            terrainTextureState: textureState,
          ),
        ),
      ),
    );

    expect(find.text('StarCraft tiles · 1 fallback'), findsOneWidget);
    final widgetPainter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    expect(widgetPainter.terrainTextures[1], same(resolvedTexture));

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final layout = MapCanvasLayout.fit(
      viewportSize: const Size(64, 32),
      mapWidth: 2,
      mapHeight: 1,
      contentPadding: 0,
    );
    MapCanvasPainter(
      layout: layout,
      rawTileValues: const [1, 0x4000],
      terrainTextures: {1: resolvedTexture, 0x4000: resolvedTexture},
    ).paint(canvas, const Size(64, 32));
    final rendered = await tester.runAsync(
      () => recorder.endRecording().toImage(64, 32),
    );
    expect(rendered, isNotNull);
    final resolvedRendered = rendered!;
    addTearDown(resolvedRendered.dispose);
    final pixels = await tester.runAsync(
      () => resolvedRendered.toByteData(format: ui.ImageByteFormat.rawRgba),
    );
    expect(pixels, isNotNull);

    final imagePixel = (16 * 64 + 16) * 4;
    expect(pixels!.getUint8(imagePixel), 255);
    expect(pixels.getUint8(imagePixel + 1), 0);
    expect(pixels.getUint8(imagePixel + 2), 0);
    expect(pixels.getUint8(imagePixel + 3), 255);
    final extendedImagePixel = (8 * 64 + 48) * 4;
    expect(pixels.getUint8(extendedImagePixel), 255);
    expect(pixels.getUint8(extendedImagePixel + 1), 0);
    expect(pixels.getUint8(extendedImagePixel + 2), 0);
    expect(pixels.getUint8(extendedImagePixel + 3), 255);
  });

  testWidgets(
    'paints anchored object images, moves selections, and keeps marker fallback',
    (tester) async {
      const unitKey = StarCraftObjectGraphicKey(
        kind: StarCraftObjectGraphicKind.unit,
        id: 7,
        playerColor: 0,
      );
      const spriteKey = StarCraftObjectGraphicKey(
        kind: StarCraftObjectGraphicKind.sprite,
        id: 9,
      );
      final rgba = Uint8List(8 * 8 * 4);
      for (var offset = 0; offset < rgba.length; offset += 4) {
        rgba[offset] = 255;
        rgba[offset + 3] = 255;
      }
      final texture = await tester.runAsync(
        () => const UiObjectSpriteTextureFactory().create(
          ObjectSpriteRgbaFrame(
            key: unitKey,
            spriteId: 11,
            imageId: 12,
            width: 8,
            height: 8,
            anchorX: 4,
            anchorY: 4,
            frameIndex: 0,
            rgbaBytes: rgba,
          ),
        ),
      );
      expect(texture, isNotNull);
      final resolvedTexture = texture!;
      addTearDown(resolvedTexture.dispose);

      const unitObject = MapLayerObjectRef(
        layer: MapLayerType.units,
        sectionIndex: 1,
        recordIndex: 0,
      );
      const spriteObject = MapLayerObjectRef(
        layer: MapLayerType.sprites,
        sectionIndex: 2,
        recordIndex: 0,
      );
      final scene = MapLayerScene(
        points: const [
          MapLayerPointObject(
            object: unitObject,
            pixelX: 32,
            pixelY: 32,
            graphicKey: unitKey,
          ),
          MapLayerPointObject(
            object: spriteObject,
            pixelX: 80,
            pixelY: 32,
            graphicKey: spriteKey,
          ),
        ],
        regions: const [],
        objectCounts: const {MapLayerType.units: 1, MapLayerType.sprites: 1},
        selections: const [
          MapLayerSelection(object: unitObject, pixelX: 32, pixelY: 32),
        ],
      );
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final layout = MapCanvasLayout.fit(
        viewportSize: const Size(128, 64),
        mapWidth: 4,
        mapHeight: 2,
        contentPadding: 0,
      );
      final textures = {unitKey: resolvedTexture};
      MapCanvasPainter(
        layout: layout,
        rawTileValues: null,
        objectTextures: textures,
        layerScene: scene,
        selectionMovePreview: const MapCanvasMoveRequest(dx: 32, dy: 0),
      ).paint(canvas, const Size(128, 64));
      final rendered = await tester.runAsync(
        () => recorder.endRecording().toImage(128, 64),
      );
      expect(rendered, isNotNull);
      final resolvedRendered = rendered!;
      addTearDown(resolvedRendered.dispose);
      final pixels = await tester.runAsync(
        () => resolvedRendered.toByteData(format: ui.ImageByteFormat.rawRgba),
      );
      expect(pixels, isNotNull);

      int redAt(int x, int y) => pixels!.getUint8((y * 128 + x) * 4);
      int greenAt(int x, int y) => pixels!.getUint8((y * 128 + x) * 4 + 1);
      expect(redAt(64, 32), 255);
      expect(greenAt(64, 32), 0);
      expect(redAt(32, 32), isNot(255));
      expect(redAt(80, 32), 255);
      expect(greenAt(80, 32), 139);

      final original = MapCanvasPainter(
        layout: layout,
        rawTileValues: null,
        objectTextures: textures,
      );
      final changed = MapCanvasPainter(
        layout: layout,
        rawTileValues: null,
        objectTextures: Map.unmodifiable(textures),
      );
      expect(changed.shouldRepaint(original), isTrue);
    },
  );

  testWidgets('shows terrain-backed doodad markers only while selected', (
    tester,
  ) async {
    const doodadObject = MapLayerObjectRef(
      layer: MapLayerType.doodads,
      sectionIndex: 3,
      recordIndex: 0,
    );
    const doodadPoint = MapLayerPointObject(
      object: doodadObject,
      pixelX: 16,
      pixelY: 16,
    );
    final layout = MapCanvasLayout.fit(
      viewportSize: const Size(32, 32),
      mapWidth: 1,
      mapHeight: 1,
      contentPadding: 0,
    );

    Future<(MapCanvasPaintMetrics, ByteData)> paint(MapLayerScene scene) async {
      final measurements = <MapCanvasPaintMetrics>[];
      final recorder = ui.PictureRecorder();
      MapCanvasPainter(
        layout: layout,
        rawTileValues: null,
        layerScene: scene,
        onPaintMeasured: measurements.add,
      ).paint(Canvas(recorder), const Size(32, 32));
      final picture = recorder.endRecording();
      final image = await tester.runAsync(() => picture.toImage(32, 32));
      picture.dispose();
      expect(image, isNotNull);
      final resolvedImage = image!;
      final pixels = await tester.runAsync(
        () => resolvedImage.toByteData(format: ui.ImageByteFormat.rawRgba),
      );
      resolvedImage.dispose();
      expect(pixels, isNotNull);
      return (measurements.single, pixels!);
    }

    final (unselected, unselectedPixels) = await paint(
      MapLayerScene(
        points: const [doodadPoint],
        regions: const [],
        objectCounts: const {MapLayerType.doodads: 1},
      ),
    );
    expect(unselected.objectMarkerCount, 0);
    expect(unselected.paintedObjectCount, 0);
    final centerOffset = (16 * 32 + 16) * 4;
    expect(unselectedPixels.getUint8(centerOffset), 0x17);
    expect(unselectedPixels.getUint8(centerOffset + 1), 0x20);
    expect(unselectedPixels.getUint8(centerOffset + 2), 0x2a);

    final (selected, selectedPixels) = await paint(
      MapLayerScene(
        points: const [doodadPoint],
        regions: const [],
        objectCounts: const {MapLayerType.doodads: 1},
        selections: const [
          MapLayerSelection(object: doodadObject, pixelX: 16, pixelY: 16),
        ],
      ),
    );
    expect(selected.objectMarkerCount, 1);
    expect(selected.paintedObjectCount, 1);
    expect(selectedPixels.getUint8(centerOffset), 0xff);
    expect(selectedPixels.getUint8(centerOffset + 1), 0xb4);
    expect(selectedPixels.getUint8(centerOffset + 2), 0x54);
  });

  testWidgets('shows loading mode before the first StarCraft tile is ready', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: MapCanvas(
            mapWidth: 1,
            mapHeight: 1,
            rawTileValues: const [1],
            terrainTextureState: TerrainTileTextureState(
              status: TerrainTileTextureStatus.loading,
              requestedRawValueCount: 1,
              fallbackRawValues: const [1],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Loading StarCraft tiles'), findsOneWidget);
  });

  testWidgets('falls back to geometry when tile data is missing or invalid', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: MapCanvas(mapWidth: 2, mapHeight: 2, rawTileValues: [1, 2]),
        ),
      ),
    );

    expect(find.text('Geometry only'), findsOneWidget);
    final customPaint = tester.widget<CustomPaint>(
      find.byKey(const Key('map-canvas-paint')),
    );
    final painter = customPaint.painter! as MapCanvasPainter;
    expect(painter.rawTileValues, isNull);
  });

  testWidgets('zooms from controls and returns to fit', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 300);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 400,
          height: 300,
          child: MapCanvas(mapWidth: 256, mapHeight: 256),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('map-canvas-zoom-in')));
    await tester.pump();

    expect(find.text('125%'), findsOneWidget);
    var painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    expect(painter.layout.zoom, 1.25);
    expect(painter.layout.visibleTiles.bottomExclusive, lessThan(256));

    await tester.tap(find.byKey(const Key('map-canvas-fit')));
    await tester.pump();

    expect(find.text('100%'), findsOneWidget);
    painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    expect(painter.layout.zoom, 1);
    expect(painter.layout.panOffset, Offset.zero);
    expect(painter.layout.visibleTiles.rightExclusive, 256);
  });

  testWidgets('wheel zoom keeps the map coordinate under the pointer', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(300, 300);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 300,
          height: 300,
          child: MapCanvas(mapWidth: 64, mapHeight: 64),
        ),
      ),
    );

    final canvasTopLeft = tester.getTopLeft(
      find.byKey(const Key('map-canvas')),
    );
    final focalPoint = canvasTopLeft + const Offset(90, 100);
    var painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    final before = painter.layout.coordinateAt(focalPoint - canvasTopLeft)!;

    await tester.sendEventToBinding(
      PointerScrollEvent(
        position: focalPoint,
        scrollDelta: const Offset(0, -20),
      ),
    );
    await tester.pump();

    expect(find.text('125%'), findsOneWidget);
    painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    final after = painter.layout.coordinateAt(focalPoint - canvasTopLeft)!;
    expect(after.tileX, before.tileX);
    expect(after.tileY, before.tileY);
    expect(after.pixelX, before.pixelX);
    expect(after.pixelY, before.pixelY);
  });

  testWidgets('space drag pans a zoomed map', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 300);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 400,
          height: 300,
          child: MapCanvas(mapWidth: 256, mapHeight: 256),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('map-canvas-zoom-in')));
    await tester.tap(find.byKey(const Key('map-canvas-zoom-in')));
    await tester.pump();

    var painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    final before = painter.layout.mapRect;
    final center = tester.getCenter(find.byKey(const Key('map-canvas')));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    final gesture = await tester.startGesture(
      center,
      kind: PointerDeviceKind.mouse,
      buttons: kPrimaryMouseButton,
    );
    await gesture.moveBy(const Offset(30, 20));
    await gesture.up();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.pump();

    painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    expect(painter.layout.mapRect.left, greaterThan(before.left));
    expect(painter.layout.mapRect.top, greaterThan(before.top));
  });

  testWidgets('middle-button drag pans without a keyboard modifier', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 300);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(home: MapCanvas(mapWidth: 256, mapHeight: 256)),
    );
    await tester.tap(find.byKey(const Key('map-canvas-zoom-in')));
    await tester.tap(find.byKey(const Key('map-canvas-zoom-in')));
    await tester.pump();

    var painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    final before = painter.layout.mapRect;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('map-canvas'))),
      kind: PointerDeviceKind.mouse,
      buttons: kMiddleMouseButton,
    );
    await gesture.moveBy(const Offset(-25, -15));
    await gesture.up();
    await tester.pump();

    painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    expect(painter.layout.mapRect.left, lessThan(before.left));
    expect(painter.layout.mapRect.top, lessThan(before.top));
  });

  testWidgets('hover reports zero-based tile and StarCraft pixel coordinates', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(480, 320);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: MapCanvas(mapWidth: 4, mapHeight: 2)),
      ),
    );

    final painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    final canvasTopLeft = tester.getTopLeft(
      find.byKey(const Key('map-canvas')),
    );
    final pointer =
        canvasTopLeft +
        painter.layout.mapRect.topLeft +
        Offset(
          painter.layout.tileExtent * 1.5,
          painter.layout.tileExtent * 0.5,
        );
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: canvasTopLeft);
    await gesture.moveTo(pointer);
    await tester.pump();

    expect(find.text('Tile 1,0 · Pixel 48,16'), findsOneWidget);

    await gesture.moveTo(canvasTopLeft + const Offset(4, 4));
    await tester.pump();
    expect(find.text('Tile — · Pixel —'), findsOneWidget);
    await gesture.removePointer();
  });

  testWidgets('select tool reports the clicked terrain tile', (tester) async {
    TerrainTileCoordinate? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: MapCanvas(
            mapWidth: 4,
            mapHeight: 2,
            rawTileValues: const [1, 2, 3, 4, 5, 6, 7, 8],
            onTileSelected: (coordinate) => selected = coordinate,
          ),
        ),
      ),
    );

    final pointer = _tileCenter(tester, x: 2, y: 1);
    await tester.tapAt(pointer);
    await tester.pump();

    expect(selected, const TerrainTileCoordinate(x: 2, y: 1));
  });

  testWidgets('renders a layer scene and reports exact map pixel coordinates', (
    tester,
  ) async {
    MapCanvasPointerCoordinate? selected;
    const object = MapLayerObjectRef(
      layer: MapLayerType.units,
      sectionIndex: 3,
      recordIndex: 7,
    );
    const selection = MapLayerSelection(object: object, pixelX: 64, pixelY: 64);
    final scene = MapLayerScene(
      points: const [
        MapLayerPointObject(object: object, pixelX: 64, pixelY: 64),
      ],
      regions: const [
        MapLayerRegionObject(
          object: MapLayerObjectRef(
            layer: MapLayerType.locations,
            sectionIndex: 4,
            recordIndex: 0,
          ),
          left: 32,
          top: 32,
          right: 96,
          bottom: 96,
        ),
      ],
      objectCounts: const {
        MapLayerType.terrain: 16,
        MapLayerType.locations: 1,
        MapLayerType.doodads: 0,
        MapLayerType.sprites: 0,
        MapLayerType.units: 1,
      },
      selection: selection,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: MapCanvas(
            mapWidth: 4,
            mapHeight: 4,
            rawTileValues: List<int>.filled(16, 0),
            layerScene: scene,
            onCanvasSelected: (coordinate) => selected = coordinate,
          ),
        ),
      ),
    );

    final paint = tester.widget<CustomPaint>(
      find.byKey(const Key('map-canvas-paint')),
    );
    final painter = paint.painter! as MapCanvasPainter;
    expect(painter.layerScene, same(scene));

    final canvasTopLeft = tester.getTopLeft(
      find.byKey(const Key('map-canvas')),
    );
    await tester.tapAt(
      canvasTopLeft +
          painter.layout.mapRect.topLeft +
          Offset(
            64.5 / 32 * painter.layout.tileExtent,
            64.5 / 32 * painter.layout.tileExtent,
          ),
    );
    await tester.pump();

    expect(selected?.tileX, 2);
    expect(selected?.tileY, 2);
    expect(selected?.pixelX, 64);
    expect(selected?.pixelY, 64);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reports box selection and selected-object drag gestures', (
    tester,
  ) async {
    MapCanvasSelectionRegionRequest? regionRequest;
    MapCanvasMoveRequest? moveRequest;
    const object = MapLayerObjectRef(
      layer: MapLayerType.units,
      sectionIndex: 1,
      recordIndex: 0,
    );
    final scene = MapLayerScene(
      points: const [
        MapLayerPointObject(object: object, pixelX: 64, pixelY: 64),
      ],
      regions: const [],
      objectCounts: const {MapLayerType.units: 1},
      selections: const [
        MapLayerSelection(object: object, pixelX: 64, pixelY: 64),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: MapCanvas(
            mapWidth: 4,
            mapHeight: 4,
            rawTileValues: List<int>.filled(16, 0),
            layerScene: scene,
            onSelectionRegionRequested: (request) => regionRequest = request,
            onSelectedObjectsMoved: (request) => moveRequest = request,
          ),
        ),
      ),
    );

    var gesture = await tester.startGesture(
      _mapPixel(tester, pixelX: 5, pixelY: 5),
    );
    await gesture.moveTo(_mapPixel(tester, pixelX: 40, pixelY: 45));
    await gesture.up();
    await tester.pump();
    expect(regionRequest?.region.left, 5);
    expect(regionRequest?.region.top, 5);
    expect(regionRequest?.region.right, 40);
    expect(regionRequest?.region.bottom, 45);
    expect(moveRequest, isNull);

    gesture = await tester.startGesture(
      _mapPixel(tester, pixelX: 64, pixelY: 64),
    );
    await gesture.moveTo(_mapPixel(tester, pixelX: 80, pixelY: 75));
    await gesture.up();
    await tester.pump();
    expect(moveRequest?.dx, 16);
    expect(moveRequest?.dy, 11);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'creation drag over selected object creates a region instead of moving it',
    (tester) async {
      MapCanvasSelectionRegionRequest? region;
      MapCanvasMoveRequest? move;
      const object = MapLayerObjectRef(
        layer: MapLayerType.units,
        sectionIndex: 1,
        recordIndex: 0,
      );
      final scene = MapLayerScene(
        points: const [
          MapLayerPointObject(object: object, pixelX: 64, pixelY: 64),
        ],
        regions: const [],
        objectCounts: const {MapLayerType.units: 1},
        selections: const [
          MapLayerSelection(object: object, pixelX: 64, pixelY: 64),
        ],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 320,
            height: 240,
            child: MapCanvas(
              mapWidth: 4,
              mapHeight: 4,
              layerScene: scene,
              isObjectPlacementActive: true,
              onSelectionRegionRequested: (r) => region = r,
              onSelectedObjectsMoved: (r) => move = r,
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        _mapPixel(tester, pixelX: 64, pixelY: 64),
      );
      await gesture.moveTo(_mapPixel(tester, pixelX: 95, pixelY: 96));
      await gesture.up();
      await tester.pump();
      expect(move, isNull);
      expect(region?.region.left, 64);
      expect(region?.region.right, 95);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('brush fills every crossed tile without gaps', (tester) async {
    final painted = <TerrainTileCoordinate>[];
    var started = 0;
    var ended = 0;
    var cancelled = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: MapCanvas(
            mapWidth: 4,
            mapHeight: 2,
            rawTileValues: const [1, 2, 3, 4, 5, 6, 7, 8],
            editingTool: TerrainEditingTool.brush,
            onBrushStrokeStarted: () => started++,
            onBrushStroke: painted.addAll,
            onBrushStrokeEnded: () => ended++,
            onBrushStrokeCancelled: () => cancelled++,
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      _tileCenter(tester, x: 0, y: 0),
      kind: PointerDeviceKind.mouse,
      buttons: kPrimaryMouseButton,
    );
    await gesture.moveTo(_tileCenter(tester, x: 3, y: 1));
    await gesture.up();
    await tester.pump();

    expect(painted, const [
      TerrainTileCoordinate(x: 0, y: 0),
      TerrainTileCoordinate(x: 1, y: 0),
      TerrainTileCoordinate(x: 2, y: 1),
      TerrainTileCoordinate(x: 3, y: 1),
    ]);
    expect(started, 1);
    expect(ended, 1);
    expect(cancelled, 0);
  });

  testWidgets('escape cancels one active brush gesture', (tester) async {
    var started = 0;
    var ended = 0;
    var cancelled = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: MapCanvas(
            mapWidth: 4,
            mapHeight: 2,
            editingTool: TerrainEditingTool.brush,
            onBrushStrokeStarted: () => started++,
            onBrushStroke: (_) {},
            onBrushStrokeEnded: () => ended++,
            onBrushStrokeCancelled: () => cancelled++,
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      _tileCenter(tester, x: 0, y: 0),
      kind: PointerDeviceKind.mouse,
      buttons: kPrimaryMouseButton,
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
    await gesture.up();
    await tester.pump();

    expect(started, 1);
    expect(ended, 0);
    expect(cancelled, 1);
  });

  testWidgets('rectangle previews normalized bounds and commits on release', (
    tester,
  ) async {
    TerrainTileRegion? filled;
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: MapCanvas(
            mapWidth: 4,
            mapHeight: 2,
            rawTileValues: const [1, 2, 3, 4, 5, 6, 7, 8],
            editingTool: TerrainEditingTool.rectangle,
            selectedTile: const TerrainTileCoordinate(x: 1, y: 0),
            onRectangleFilled: (region) => filled = region,
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      _tileCenter(tester, x: 3, y: 1),
      kind: PointerDeviceKind.mouse,
      buttons: kPrimaryMouseButton,
    );
    await gesture.moveTo(_tileCenter(tester, x: 1, y: 0));
    await tester.pump();

    var painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    expect(painter.selectedTile, const TerrainTileCoordinate(x: 1, y: 0));
    expect(painter.rectanglePreview?.left, 1);
    expect(painter.rectanglePreview?.top, 0);
    expect(painter.rectanglePreview?.right, 3);
    expect(painter.rectanglePreview?.bottom, 1);

    await gesture.up();
    await tester.pump();

    expect(filled?.left, 1);
    expect(filled?.top, 0);
    expect(filled?.right, 3);
    expect(filled?.bottom, 1);
    painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    expect(painter.rectanglePreview, isNull);
  });

  testWidgets('escape cancels a rectangle without committing it', (
    tester,
  ) async {
    TerrainTileRegion? filled;
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 320,
          height: 240,
          child: MapCanvas(
            mapWidth: 4,
            mapHeight: 2,
            editingTool: TerrainEditingTool.rectangle,
            onRectangleFilled: (region) => filled = region,
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      _tileCenter(tester, x: 0, y: 0),
      kind: PointerDeviceKind.mouse,
      buttons: kPrimaryMouseButton,
    );
    await gesture.moveTo(_tileCenter(tester, x: 2, y: 1));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
    await gesture.up();
    await tester.pump();

    expect(filled, isNull);
    final painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
                .painter!
            as MapCanvasPainter;
    expect(painter.rectanglePreview, isNull);
  });

  test('fit layout centers a small map and caps tile extent', () {
    final layout = MapCanvasLayout.fit(
      viewportSize: const Size(400, 300),
      mapWidth: 4,
      mapHeight: 2,
    );

    expect(layout.tileExtent, 32);
    expect(layout.mapRect, const Rect.fromLTWH(136, 118, 128, 64));
    expect(layout.visibleTiles.isEmpty, isFalse);
    expect(layout.gridStep, 1);
  });

  test('fit layout coarsens the grid for a 256 by 256 map', () {
    final layout = MapCanvasLayout.fit(
      viewportSize: const Size(400, 300),
      mapWidth: 256,
      mapHeight: 256,
    );

    expect(layout.mapRect.left, greaterThanOrEqualTo(0));
    expect(layout.mapRect.top, greaterThanOrEqualTo(0));
    expect(layout.mapRect.right, lessThanOrEqualTo(400));
    expect(layout.mapRect.bottom, lessThanOrEqualTo(300));
    expect(layout.visibleTiles.left, 0);
    expect(layout.visibleTiles.top, 0);
    expect(layout.visibleTiles.rightExclusive, 256);
    expect(layout.visibleTiles.bottomExclusive, 256);
    expect(layout.gridStep, 16);
  });

  test('view layout constrains pan and computes map coordinates', () {
    final fitted = MapCanvasLayout.view(
      viewportSize: const Size(200, 200),
      mapWidth: 10,
      mapHeight: 10,
      panOffset: const Offset(100, -100),
    );
    expect(fitted.panOffset, Offset.zero);

    final zoomed = MapCanvasLayout.view(
      viewportSize: const Size(200, 200),
      mapWidth: 10,
      mapHeight: 10,
      zoom: 2,
      panOffset: const Offset(1000, -1000),
    );
    expect(zoomed.panOffset, const Offset(228, -228));
    expect(zoomed.mapRect.left, 176);
    expect(zoomed.mapRect.bottom, 24);

    final coordinate = zoomed.coordinateAt(
      zoomed.mapRect.topLeft + Offset(zoomed.tileExtent * 2.5, 10),
    )!;
    expect(coordinate.tileX, 2);
    expect(coordinate.tileY, 0);
    expect(coordinate.pixelX, 80);
    expect(coordinate.pixelY, 10);
    expect(zoomed.coordinateAt(const Offset(10, 100)), isNull);
  });

  test('fit layout rejects invalid dimensions and viewport values', () {
    expect(
      () => MapCanvasLayout.fit(
        viewportSize: const Size(100, 100),
        mapWidth: 0,
        mapHeight: 1,
      ),
      throwsRangeError,
    );
    expect(
      () => MapCanvasLayout.fit(
        viewportSize: Size.zero,
        mapWidth: 1,
        mapHeight: 1,
      ),
      throwsArgumentError,
    );
    expect(
      () => MapCanvasLayout.fit(
        viewportSize: const Size(100, 100),
        mapWidth: 1,
        mapHeight: 1,
        contentPadding: -1,
      ),
      throwsRangeError,
    );
    expect(
      () => MapCanvasLayout.view(
        viewportSize: const Size(100, 100),
        mapWidth: 1,
        mapHeight: 1,
        zoom: 0,
      ),
      throwsRangeError,
    );
    expect(
      () => MapCanvasLayout.view(
        viewportSize: const Size(100, 100),
        mapWidth: 1,
        mapHeight: 1,
        panOffset: const Offset(double.infinity, 0),
      ),
      throwsArgumentError,
    );
  });

  test('painter repaints only when geometry or terrain identity changes', () {
    final values = <int>[1, 2, 3, 4];
    final layout = MapCanvasLayout.fit(
      viewportSize: const Size(200, 200),
      mapWidth: 2,
      mapHeight: 2,
    );
    final original = MapCanvasPainter(layout: layout, rawTileValues: values);
    final unchanged = MapCanvasPainter(layout: layout, rawTileValues: values);
    final changedTerrain = MapCanvasPainter(
      layout: layout,
      rawTileValues: List<int>.from(values),
    );
    final changedGeometry = MapCanvasPainter(
      layout: MapCanvasLayout.fit(
        viewportSize: const Size(240, 200),
        mapWidth: 2,
        mapHeight: 2,
      ),
      rawTileValues: values,
    );

    expect(unchanged.shouldRepaint(original), isFalse);
    expect(changedTerrain.shouldRepaint(original), isTrue);
    expect(changedGeometry.shouldRepaint(original), isTrue);
    final changedSelection = MapCanvasPainter(
      layout: layout,
      rawTileValues: values,
      selectedTile: const TerrainTileCoordinate(x: 0, y: 0),
    );
    expect(changedSelection.shouldRepaint(original), isTrue);
    final changedTextures = MapCanvasPainter(
      layout: layout,
      rawTileValues: values,
      terrainTextures: Map<int, TerrainTileTexture>.unmodifiable(const {}),
    );
    expect(changedTextures.shouldRepaint(original), isTrue);
    final changedObserver = MapCanvasPainter(
      layout: layout,
      rawTileValues: values,
      onPaintMeasured: (_) {},
    );
    expect(changedObserver.shouldRepaint(original), isTrue);
    final changedLayers = MapCanvasPainter(
      layout: layout,
      rawTileValues: values,
      layerScene: MapLayerScene(
        points: const [],
        regions: const [],
        objectCounts: const {},
        selection: null,
      ),
    );
    expect(changedLayers.shouldRepaint(original), isTrue);
  });
}

Offset _tileCenter(WidgetTester tester, {required int x, required int y}) {
  final paintFinder = find.byKey(const Key('map-canvas-paint'));
  final painter =
      tester.widget<CustomPaint>(paintFinder).painter! as MapCanvasPainter;
  return tester.getTopLeft(find.byKey(const Key('map-canvas'))) +
      painter.layout.mapRect.topLeft +
      Offset(
        (x + 0.5) * painter.layout.tileExtent,
        (y + 0.5) * painter.layout.tileExtent,
      );
}

Offset _mapPixel(
  WidgetTester tester, {
  required int pixelX,
  required int pixelY,
}) {
  final painter =
      tester
              .widget<CustomPaint>(find.byKey(const Key('map-canvas-paint')))
              .painter!
          as MapCanvasPainter;
  return tester.getTopLeft(find.byKey(const Key('map-canvas'))) +
      painter.layout.mapRect.topLeft +
      Offset(
        (pixelX + 0.5) / 32 * painter.layout.tileExtent,
        (pixelY + 0.5) / 32 * painter.layout.tileExtent,
      );
}
