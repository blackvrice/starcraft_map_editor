import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:starcraft_map_editor/application/documents/open_map_controller.dart';
import 'package:starcraft_map_editor/application/documents/save_map_controller.dart';
import 'package:starcraft_map_editor/application/editing/basic_editing_controller.dart';
import 'package:starcraft_map_editor/application/editing/object_editing_controller.dart';
import 'package:starcraft_map_editor/application/layers/map_layer_controller.dart';
import 'package:starcraft_map_editor/application/operations/operation_progress_controller.dart';
import 'package:starcraft_map_editor/application/ports/map_archive_gateway.dart';
import 'package:starcraft_map_editor/application/ports/map_resource_gateway.dart';
import 'package:starcraft_map_editor/application/ports/map_save_file_gateway.dart';
import 'package:starcraft_map_editor/application/recent_projects/recent_projects_service.dart';
import 'package:starcraft_map_editor/application/terrain/terrain_editing_controller.dart';
import 'package:starcraft_map_editor/domain/chk/chk.dart';
import 'package:starcraft_map_editor/domain/chk/new_map_factory.dart';
import 'package:starcraft_map_editor/domain/chk/typed/chk_player_settings_editor.dart';
import 'package:starcraft_map_editor/domain/chk/typed/chk_resource_editor.dart';
import 'package:starcraft_map_editor/domain/chk/typed/chk_trigger_editor.dart';
import 'package:starcraft_map_editor/domain/placement/unit_placement_capability.dart';
import 'package:starcraft_map_editor/infrastructure/archive/process_map_archive_gateway.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_map_file_fingerprint_gateway.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_map_save_file_gateway.dart';
import 'package:starcraft_map_editor/infrastructure/settings/in_memory_settings_store.dart';

import '../fixtures/new_map_harness.dart';
import '../fixtures/pcm_sound_fixture.dart';

const _path = r'staredit\wav\goal.wav';
const _objective = '목표 지점으로 이동하세요';
const _encoder = RawChkEncoder();

class _Sounds implements MapResourceGateway {
  @override
  Future<({String name, List<int> bytes})?> importSound() async =>
      (name: 'goal.wav', bytes: pcmSoundFixture());
  @override
  Future<void> stopPreview() async {}
  @override
  Future<void> exportSound(String name, List<int> bytes) =>
      throw UnsupportedError('export');
  @override
  Future<void> preview(List<int> bytes) => throw UnsupportedError('preview');
  @override
  Future<List<int>?> readSound(String archive, String path) =>
      throw UnsupportedError('read');
}

NewMapOptions _options() => NewMapOptions(
  width: 32,
  height: 32,
  humanPlayers: 2,
  rawTileValue: 32,
  title: '두 사람의 통로',
  description: _objective,
);

void main() {
  test('R01 ordinary editing works without an archive helper', () async {
    final h = NewMapHarness();
    addTearDown(h.dispose);
    h.maps.createNew(_options(), expectedSession: null);
    final (layers, objects) = _editors(h.maps);
    await _author(h.maps, layers, objects);
    _verifyMission(h.maps);
    expect(h.maps.state.session!.resourceEdits[_path], pcmSoundFixture());
  });
  final helper = Platform.environment['MAP_ARCHIVE_HELPER_PATH'];
  for (final scenario in [
    'R01-new',
    'R01-existing',
    'R02-scm',
    'R02-scx',
    'R05-race',
    'R05-denied',
  ]) {
    test(
      '$scenario ordinary UMS Save As and reopen',
      () async {
        final root = await Directory.systemTemp.createTemp(
          'new_map_roundtrip_',
        );
        addTearDown(() => root.delete(recursive: true));
        final gateway = ProcessMapArchiveGateway(helperExecutablePath: helper!);
        final picker = NewMapPicker();
        final fingerprint = LocalMapFileFingerprintGateway();
        final progress = OperationProgressController();
        addTearDown(progress.dispose);
        final recent = RecentProjectsService(InMemorySettingsStore());
        final maps = OpenMapController(
          archiveGateway: gateway,
          filePicker: picker,
          fingerprintGateway: fingerprint,
          recentProjectsService: recent,
          operationProgressController: progress,
        );
        addTearDown(maps.dispose);
        var moves = 0;
        final files = switch (scenario) {
          'R05-race' => _ExternalChange(),
          'R05-denied' => LocalMapSaveFileGateway(
            fileMover: (from, to) async {
              // Allow backup, deny promotion, then allow rollback and retry.
              if (++moves == 2) {
                throw FileSystemException(
                  'Injected access denial',
                  to,
                  const OSError('Access denied', 5),
                );
              }
              await from.rename(to);
            },
          ),
          _ => LocalMapSaveFileGateway(),
        };
        final save = SaveMapController(
          archiveGateway: gateway,
          filePicker: picker,
          fingerprintGateway: fingerprint,
          saveFileGateway: files,
          openMapController: maps,
          operationProgressController: progress,
        );
        addTearDown(save.dispose);
        final failure = scenario.startsWith('R05');
        final preserve = scenario.startsWith('R02') || failure;
        final extension = scenario.endsWith('scm') ? 'scm' : 'scx';
        final input = '${root.path}/원본.$extension';
        final output = '${root.path}/완성 맵.$extension';
        if (scenario == 'R01-new') {
          maps.createNew(_options(), expectedSession: null);
        } else {
          final seed = preserve
              ? _preservationFixture(extension == 'scm')
              : const NewMapFactory().create(_options());
          final result = await gateway.writeTemporary(
            MapArchiveWriteRequest(
              operationId: 'create-$scenario',
              sourcePath: null,
              temporaryOutputPath: input,
              scenarioChkBytes: _encoder.encode(seed),
              timeout: const Duration(seconds: 30),
              resourceEdits: {if (preserve) _path: pcmSoundFixture()},
            ),
          );
          expect(result.isSuccess, isTrue);
          expect(
            (await maps.open(sourcePath: input)).status,
            OpenMapStatus.opened,
          );
          expect(
            _encoder.encode(maps.state.session!.rawDocument),
            _encoder.encode(seed),
          );
        }
        final original = scenario == 'R01-new'
            ? null
            : await fingerprint.fingerprint(input);
        final (layers, objects) = _editors(maps);
        final before = maps.state.session!;
        if (preserve) {
          objects.applyPlayerSettings(
            expectedDocument: before.rawDocument,
            changes: [const ChkPlayerChange(1, ChkPlayerField.race, 2)],
          );
          expect(maps.editHistory.undoDepth, 1);
        } else {
          await _author(maps, layers, objects);
        }
        final edited = maps.state.session!;
        final expected = _encoder.encode(edited.rawDocument);
        final depth = maps.editHistory.undoDepth;
        expect(depth, greaterThan(0));
        for (var i = 0; i < depth; i++) {
          expect(maps.editHistory.undo(), isTrue);
        }
        expect(
          _encoder.encode(maps.state.session!.rawDocument),
          _encoder.encode(before.rawDocument),
        );
        expect(maps.state.session!.resourceEdits, isEmpty);
        for (var i = 0; i < depth; i++) {
          expect(maps.editHistory.redo(), isTrue);
        }
        expect(_encoder.encode(maps.state.session!.rawDocument), expected);
        if (failure) {
          final pending = maps.state.session!;
          final previous = await File(input).readAsBytes();
          await File(output).writeAsBytes(previous, flush: true);
          final refused = await save.saveAs(
            destinationPath: output,
            replaceExisting: true,
          );
          expect(refused.status, SaveMapStatus.failed);
          expect(refused.outputPath, isNull);
          expect(
            refused.diagnostics.map((d) => d.code),
            contains(
              scenario == 'R05-race'
                  ? SaveMapDiagnosticCodes.destinationChangedDuringSave
                  : SaveMapDiagnosticCodes.promotionFailed,
            ),
          );
          expect(
            await File(output).readAsBytes(),
            scenario == 'R05-race'
                ? [...previous, ..._ExternalChange.suffix]
                : previous,
          );
          if (scenario == 'R05-denied') expect(moves, 3);
          expect(maps.state.session, same(pending));
          expect(maps.editHistory.undoDepth, depth);
          expect(await fingerprint.fingerprint(input), original);
        }
        final saved = await save.saveAs(
          destinationPath: output,
          replaceExisting: failure,
        );
        expect(
          saved.status,
          SaveMapStatus.saved,
          reason: saved.diagnostics.map((d) => d.message).join(', '),
        );
        expect(
          (await maps.open(sourcePath: output)).status,
          OpenMapStatus.opened,
        );
        final reopened = maps.state.session!;
        expect(reopened.isDirty, isFalse);
        expect(_encoder.encode(reopened.rawDocument), expected);
        expect(await gateway.readResource(output, _path), pcmSoundFixture());
        if (original != null) {
          expect(await fingerprint.fingerprint(input), original);
        }
        if (preserve) {
          final doc = before.rawDocument;
          final index = doc.sections.indexWhere((s) => s.name == 'SIDE');
          final side = doc.sections[index];
          expect(side.payload[1], 1);
          final onlyRace = doc.replaceSection(
            index,
            side.withPayload(side.payload.toList()..[1] = 2),
          );
          expect(expected, _encoder.encode(onlyRace));
          expect(await gateway.readResource(input, _path), pcmSoundFixture());
        } else {
          _verifyMission(maps);
        }
        final export = Platform.environment['UMS_ACCEPTANCE_DIR'];
        if (export != null && export.isNotEmpty) {
          final folder = await Directory(export).createTemp('$scenario-');
          if (original != null) {
            await File(input).copy('${folder.path}/original.$extension');
          }
          await File(output).copy('${folder.path}/result.$extension');
        }
      },
      skip: !Platform.isWindows || helper == null
          ? 'Requires Windows MAP_ARCHIVE_HELPER_PATH'
          : false,
    );
  }
}

(MapLayerController, ObjectEditingController) _editors(OpenMapController maps) {
  final layers = MapLayerController()..synchronizeSession(maps.state.session);
  addTearDown(layers.dispose);
  final objects = ObjectEditingController(
    openMapController: maps,
    mapLayerController: layers,
    resourceGateway: _Sounds(),
  )..synchronizeSession(maps.state.session);
  addTearDown(objects.dispose);
  return (layers, objects);
}

// Only operates on the private temporary destination created by this test.
class _ExternalChange extends LocalMapSaveFileGateway {
  static const suffix = [0x52, 0x30, 0x35];
  bool changed = false;
  @override
  Future<MapSaveWorkspace> createWorkspace(String destinationPath) async {
    if (!changed) {
      await File(
        destinationPath,
      ).writeAsBytes(suffix, mode: FileMode.append, flush: true);
      changed = true;
    }
    return super.createWorkspace(destinationPath);
  }
}

// Synthetic inputs for archive preservation. No external game assets.
RawChkDocument _preservationFixture(bool classic) {
  final seed = const NewMapFactory().create(_options());
  RawChkSection section(String id, List<int> bytes) => RawChkSection(
    nameBytes: id.codeUnits,
    declaredLength: bytes.length,
    payload: bytes,
    sourceOffset: 0,
  );
  final doc = RawChkDocument(
    sourceLength: 0,
    sections: [
      for (final s in seed.sections)
        if (!classic)
          s
        else
          ...switch (s.name) {
            'TYPE' => [section('TYPE', 'RAWS'.codeUnits)],
            'VER ' => [
              section('VER ', [63, 0]),
            ],
            'IVE2' => [
              section('IVER', [10, 0]),
            ],
            'MRGN' => [section('MRGN', s.payload.sublist(0, 64 * 20))],
            'PUPx' ||
            'PTEx' ||
            'UNIx' ||
            'UPGx' ||
            'TECx' ||
            'COLR' => <RawChkSection>[],
            _ => [s],
          },
      section('XTRA', [0xff, 0, 0x81]),
      section('ZZZZ', [0, 0, 1]),
      section('XTRA', [0x80, 0, 0xfe, 0xff]),
    ],
  );
  return ChkResourceEditor.registerSound(doc, _path);
}

Future<void> _author(
  OpenMapController maps,
  MapLayerController layers,
  ObjectEditingController objects,
) async {
  final basic = BasicEditingController(maps: maps, layers: layers);
  addTearDown(basic.dispose);
  final terrain = TerrainEditingController(openMapController: maps)
    ..synchronizeSession(maps.state.session);
  addTearDown(terrain.dispose);
  expect(terrain.selectCatalogTile(33), isTrue);
  expect(terrain.beginBrushStroke(), isTrue);
  expect(
    terrain.paintTiles([
      for (var x = 4; x <= 24; x++) TerrainTileCoordinate(x: x, y: 8),
    ]),
    isTrue,
  );
  expect(terrain.commitBrushStroke(), isTrue);
  basic.setStartLocation(player: 0, x: 128, y: 256);
  basic.setStartLocation(player: 1, x: 896, y: 768);
  basic.fillFog(
    TerrainTileRegion.fromCorners(
      TerrainTileCoordinate(x: 4, y: 8),
      TerrainTileCoordinate(x: 24, y: 8),
    ),
    player: 0,
    hidden: false,
  );
  expect(
    objects
        .placeCatalogUnit(
          capability: UnitPlacementCapability(
            unitId: 0,
            isSpellcaster: false,
            hasShields: false,
            isResourceContainer: false,
            isGasResourceContainer: false,
            hasHangar: false,
            isFlyingBuilding: false,
            isBurrowable: false,
            isCloakable: false,
            isInvincible: false,
            isBuilding: false,
            requiresRelationLink: false,
          ),
          unitId: 0,
          owner: 0,
          pixelX: 176,
          pixelY: 272,
        )
        .isPlaced,
    isTrue,
  );
  layers.setActiveLayer(MapLayerType.locations);
  expect(objects.startLocationCreation(), isTrue);
  expect(
    objects.createLocation(
      MapLayerPixelRegion.fromCorners(
        firstX: 736,
        firstY: 224,
        secondX: 800,
        secondY: 320,
      ),
    ),
    isTrue,
  );
  await objects.importSound();
  final doc = maps.state.session!.rawDocument;
  final sound = ChkResourceEditor.references(
    doc,
  ).uses.singleWhere((u) => u.registration && u.sound && u.id != 0).id;
  final trigger = ChkTrigger.create()
      .withSlot(
        false,
        0,
        ChkTrigger.makeSlot(false, TriggerOpcodes.find(false, 3)!, {
          'Player': 0,
          'Comparison': 0,
          'Amount': 1,
          'Unit ID': 0,
          'Location ID': 1,
        }, doc),
      )
      .withSlot(
        true,
        0,
        ChkTrigger.makeSlot(true, TriggerOpcodes.find(true, 1)!, {}, doc),
      );
  objects.applyTriggers(expectedDocument: doc, records: [trigger]);
  final updated = maps.state.session!.rawDocument;
  List<int> action(int type, Map<String, int> values) => ChkTrigger.makeSlot(
    true,
    TriggerOpcodes.find(true, type, briefing: true)!,
    values,
    updated,
    briefing: true,
  );
  final briefing = ChkTrigger.create(briefing: true)
      .withOwner(1, true)
      .withSlot(true, 0, action(3, {'String ID': 2, 'Duration (ms)': 1500}))
      .withSlot(
        true,
        1,
        action(2, {'Sound string ID': sound, 'Duration (ms)': 10}),
      )
      .withSlot(true, 2, action(1, {'Duration (ms)': 1500}));
  objects.applyTriggers(
    expectedDocument: updated,
    records: [briefing],
    briefing: true,
  );
}

void _verifyMission(OpenMapController maps) {
  final session = maps.state.session!;
  final doc = session.rawDocument;
  final units = session.objectViews.unitSections.single.units;
  expect(units.map((u) => (u.unitType, u.owner, u.x, u.y)), [
    (214, 0, 128, 256),
    (214, 1, 896, 768),
    (0, 0, 176, 272),
  ]);
  expect(
    session.diagnostics.where(
      (d) => d.code.startsWith('CHK_PLAYER_SETTINGS_START_'),
    ),
    isEmpty,
  );
  final goal = session.objectViews.locationSections.single.locations.first;
  expect(
    (goal.locationId, goal.left, goal.top, goal.right, goal.bottom),
    (1, 736, 224, 800, 320),
  );
  for (var x = 4; x <= 24; x++) {
    expect(session.terrainViews.tileMaps.single.rawTileValueAt(x: x, y: 8), 33);
    expect(
      doc.sections.singleWhere((s) => s.name == 'MASK').payload[8 * 32 + x] & 3,
      2,
    );
  }
  final rule = ChkTriggers.read(doc).records.single;
  final briefing = ChkTriggers.read(doc, briefing: true).records.single;
  expect(rule.enabled, isTrue);
  expect(rule.bytes.sublist(2372, 2399), [1, ...List.filled(26, 0)]);
  final bring = ByteData.sublistView(Uint8List.fromList(rule.slot(false, 0)));
  expect(bring.getUint8(15), 3);
  expect(bring.getUint32(0, Endian.little), goal.locationId);
  expect(bring.getUint32(4, Endian.little), 0);
  expect(bring.getUint32(8, Endian.little), 1);
  expect(bring.getUint16(12, Endian.little), 0);
  expect(bring.getUint8(14), 0);
  expect(ChkTrigger.type(true, rule.slot(true, 0)), 1);
  expect(briefing.enabled, isTrue);
  expect(briefing.bytes.sublist(2372, 2399), [1, 1, ...List.filled(25, 0)]);
  expect(ChkTrigger.type(false, briefing.slot(false, 0)), 13);
  expect(
    [for (var i = 0; i < 4; i++) ChkTrigger.type(true, briefing.slot(true, i))],
    [3, 2, 1, 0],
  );
  int field(int slot, int offset) => ByteData.sublistView(
    Uint8List.fromList(briefing.slot(true, slot)),
  ).getUint32(offset, Endian.little);
  final strings = ChkResourceEditor.table(doc);
  expect(strings.entryForId(field(0, 4))!.rawBytes, utf8.encode(_objective));
  final soundId = field(1, 8);
  expect(strings.entryForId(soundId)!.rawBytes, utf8.encode(_path));
  expect(
    ChkResourceEditor.references(
      doc,
    ).uses.where((u) => u.id == soundId && u.sound),
    hasLength(2),
  );
  expect([for (var i = 0; i < 3; i++) field(i, 12)], [1500, 10, 1500]);
}
