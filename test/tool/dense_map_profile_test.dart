import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/map_canvas.dart';
import 'package:starcraft_map_editor/presentation/map_canvas/terrain_tile_texture.dart';
import '../../tool/dense_map_fixture.dart';
import '../../tool/summarize_release_map_profile.dart';

void main() {
  test('stress cases isolate object spacing and terrain variety', () {
    final regular = denseMapFixture();
    final center = denseMapFixture(clustered: true);
    final varied = denseMapFixture(varied: true);
    for (final (i, section) in regular.sections.indexed) {
      if (section.name != 'UNIT') {
        expect(center.sections[i].payload, section.payload);
      }
      if (!{'MTXM', 'TILE'}.contains(section.name)) {
        expect(varied.sections[i].payload, section.payload);
      }
    }
    final units = ByteData.sublistView(
      Uint8List.fromList(
        center.sections.singleWhere((s) => s.name == 'UNIT').payload,
      ),
    );
    for (var i = 0; i < 4096; i++) {
      final offset = (i + 2) * 36;
      expect(units.getUint16(offset + 4, Endian.little), 2080 + i % 64 * 64);
      expect(units.getUint16(offset + 6, Endian.little), 2080 + i ~/ 64 * 64);
    }
    final tiles = varied.sections.singleWhere((s) => s.name == 'MTXM').payload;
    expect(tiles, varied.sections.singleWhere((s) => s.name == 'TILE').payload);
    expect(tiles.toSet(), {0, for (var i = 32; i < 160; i++) i});
  });
  test('dense fixture adds a complete numeric grid without asset bytes', () {
    final doc = denseMapFixture();
    final units = doc.sections.singleWhere((s) => s.name == 'UNIT').payload;
    expect(units.length, 4098 * 36);
    final tiles = doc.sections.singleWhere((s) => s.name == 'MTXM').payload;
    expect(tiles.length, 256 * 256 * 2);
    expect(tiles.toSet(), {0, for (var i = 32; i < 48; i++) i});
  });
  test('dense reports require real draws and identical asset context', () {
    final runs = List.generate(
      3,
      (_) => <String, dynamic>{
        'case': 'dense',
        'sizes': [256],
        'os': 'os',
        'dart': 'dart',
        'window': [800, 600],
        'zoom': 1.5625,
        'build': 13515,
        'points': 4098,
        'tiles': 16,
        'sprites': 18,
        'tileStatus': 'ready',
        'spriteStatus': 'ready',
        'textureTiles': 40000,
        'textureObjects': 2400,
        'markers': 0,
        'culled': 1698,
        'fallback': 0,
        for (final k in [
          'inspectUs',
          'tileUs',
          'spriteUs',
          'openUs',
          'saveUs',
          'startRss',
          'loadedRss',
          'peakRss',
          'endRss',
        ])
          k: 1,
        'dragUs': List.filled(60, 1),
        'paintUs': List.filled(60, 1),
      },
    );
    expect((summarize(runs)['dense'] as Map)['dragUs']['count'], 180);
    final groups = {
      'dense': runs,
      'clustered': [
        for (final r in runs)
          {...r, 'case': 'clustered', 'textureObjects': 4098, 'culled': 0},
      ],
      'varied': [
        for (final r in runs) {...r, 'case': 'varied', 'tiles': 128},
      ],
    };
    expect(compareDensity(groups), hasLength(3));
    for (final invalid in [
      {'fallback': 1},
      {'build': 1},
      {'tiles': 16},
      {'markers': 1},
      {'culled': 0},
    ]) {
      final original = groups['varied']!.first;
      groups['varied']![0] = {...original, ...invalid};
      expect(() => compareDensity(groups), throwsFormatException);
      groups['varied']![0] = original;
    }
    groups['clustered']!.removeLast();
    expect(() => compareDensity(groups), throwsFormatException);
    runs.first['build'] = 0;
    expect(() => summarize(runs), throwsFormatException);
    for (final r in runs) {
      r['textureObjects'] = 0;
      r['build'] = 13515;
    }
    expect(() => summarize(runs), throwsFormatException);
  });

  test(
    'atlas draws full and trailing batches at tile centers before fog',
    () async {
      Future<ui.Image> image(int color) async {
        final recorder = ui.PictureRecorder();
        ui.Canvas(recorder).drawColor(ui.Color(color), ui.BlendMode.src);
        final picture = recorder.endRecording();
        final result = await picture.toImage(32, 32);
        picture.dispose();
        addTearDown(result.dispose);
        return result;
      }

      const size = ui.Size(264, 264);
      final metrics = <MapCanvasPaintMetrics>[];
      final painter = MapCanvasPainter(
        layout: MapCanvasLayout.fit(
          viewportSize: size,
          mapWidth: 33,
          mapHeight: 33,
          contentPadding: 0,
        ),
        rawTileValues: List.generate(1089, (i) => i % 2),
        terrainTextures: {
          0: UiTerrainTileTexture(await image(0xffff0000)),
          1: UiTerrainTileTexture(await image(0xff00ff00)),
        },
        onPaintMeasured: metrics.add,
        gridVisible: false,
        fogPlayer: 0,
        fogValues: List.generate(1089, (i) => i == 1024 ? 1 : 0),
      );
      final recorder = ui.PictureRecorder();
      painter.paint(ui.Canvas(recorder), size);
      final picture = recorder.endRecording();
      final output = await picture.toImage(264, 264);
      addTearDown(output.dispose);
      picture.dispose();
      final pixels = (await output.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      expect(metrics.single.textureTileCount, 1089);
      for (var i = 0; i < 1089; i++) {
        final p = ((i ~/ 33 * 8 + 4) * 264 + i % 33 * 8 + 4) * 4;
        if (i == 1024) {
          expect(pixels.getUint8(p), inInclusiveRange(60, 130));
        } else {
          expect(
            pixels.getUint32(p),
            i.isEven ? 0xff0000ff : 0x00ff00ff,
            reason: 'tile $i',
          );
        }
      }
    },
  );
}
