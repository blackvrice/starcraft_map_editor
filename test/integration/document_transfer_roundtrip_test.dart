import 'dart:io';
import 'dart:convert';
import 'package:starcraft_map_editor/application/documents/acceptance_record.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_acceptance_store.dart';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:starcraft_map_editor/application/documents/save_map_controller.dart';
import 'package:starcraft_map_editor/application/documents/test_map_controller.dart';
import 'package:starcraft_map_editor/application/documents/map_test_artifact.dart';
import 'package:starcraft_map_editor/domain/chk/chk.dart';
import 'package:starcraft_map_editor/domain/chk/typed/chk_trigger_editor.dart';
import 'package:starcraft_map_editor/domain/chk/typed/chk_resource_editor.dart';
import 'package:starcraft_map_editor/infrastructure/archive/process_map_archive_gateway.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_map_file_fingerprint_gateway.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_map_resource_gateway.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_map_save_file_gateway.dart';
import '../fixtures/document_transfer_fixture.dart';
import '../fixtures/multi_map_fixture.dart';
import '../fixtures/pcm_sound_fixture.dart';

void main() {
  final helper = Platform.environment['MAP_ARCHIVE_HELPER_PATH'];
  test(
    'cross-map ordinary trigger closure and PCM sound survive native SaveAs/reopen while original MPQ hashes stay unchanged',
    () async {
      final root = await Directory.systemTemp.createTemp('document_transfer_');
      addTearDown(() => root.delete(recursive: true));
      final archive = ProcessMapArchiveGateway(helperExecutablePath: helper!),
          hashes = LocalMapFileFingerprintGateway();
      final opened = <String>[];
      final f = MultiMapFixture(
        observations: LocalAcceptanceStore(
          Directory('${root.path}/observations'),
        ),
        openOutputFolder: (path) async {
          opened.add(path);
          return true;
        },
        archive: archive,
        fingerprints: hashes,
        files: LocalMapSaveFileGateway(),
        resourceGateway: LocalMapResourceGateway(archive),
      );
      addTearDown(f.dispose);
      final a = f.addMap(), b = f.addMap();
      adoptTransferDocument(
        a.maps,
        transferSource(),
        resources: {transferSoundPath: pcmSoundFixture()},
      );
      final originalA = '${root.path}/원본A.scx',
          originalB = '${root.path}/원본B.scx',
          output = '${root.path}/복사결과.scx';
      expect(
        (await a.saves.saveAs(destinationPath: originalA)).status,
        SaveMapStatus.saved,
      );
      expect(
        (await b.saves.saveAs(destinationPath: originalB)).status,
        SaveMapStatus.saved,
      );
      final hashA = await hashes.fingerprint(originalA),
          hashB = await hashes.fingerprint(originalB);
      final before = const RawChkEncoder().encode(
        b.maps.state.session!.rawDocument,
      );
      final controller = transferController(f);
      addTearDown(controller.dispose);
      final source = a.maps.state.session!;
      final target = b.maps.state.session!;
      final cancelled = await controller.prepare(
        source: a,
        target: b,
        triggers: {0},
      );
      controller.invalidate();
      expect(() => controller.apply(cancelled), throwsStateError);
      expect(a.maps.state.session, same(source));
      expect(b.maps.state.session, same(target));
      expect(b.maps.editHistory.undoDepth, 0);

      final stale = await controller.prepare(
        source: a,
        target: b,
        triggers: {0},
      );
      final conflict = transferSoundPath.toUpperCase();
      b.value.objectEditingController.applyTriggerResources(
        expectedDocument: target.rawDocument,
        updatedDocument: ChkResourceEditor.registerSound(
          target.rawDocument,
          conflict,
        ),
        resourceEdits: {conflict: pcmSoundFixture()},
      );
      final changed = b.maps.state.session!;
      expect(() => controller.apply(stale), throwsStateError);
      await expectLater(
        controller.prepare(source: a, target: b, triggers: {0}),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'code',
            startsWith('TRANSFER_SOUND_CONFLICT'),
          ),
        ),
      );
      expect(b.maps.state.session, same(changed));
      expect(b.maps.editHistory.undoDepth, 1);
      expect(b.maps.editHistory.undo(), isTrue);
      expect(b.maps.state.session!.resourceEdits, isEmpty);
      final preview = await controller.prepare(
        source: a,
        target: b,
        selected: {
          'UNIT': {0, 1},
        },
        triggers: {0},
        briefings: {0},
        offsetX: 32,
      );
      controller.apply(preview);
      expect(a.maps.state.session, same(source));
      expect(a.maps.editHistory.undoDepth, 0);
      expect(b.maps.editHistory.undoDepth, 1);
      final expected = const RawChkEncoder().encode(
        b.maps.state.session!.rawDocument,
      );
      expect(b.maps.editHistory.undo(), isTrue);
      expect(
        const RawChkEncoder().encode(b.maps.state.session!.rawDocument),
        before,
      );
      expect(b.maps.state.session!.resourceEdits, isEmpty);
      expect(b.maps.editHistory.redo(), isTrue);
      final tests = TestMapController(b.saves, b.value.eudBuildController);
      final checked = await tests.run(
        MapArtifactKind.ordinary,
        active: () => identical(f.workspace.active, b),
        dispatch: () async {
          expect(
            (await b.saves.saveAs(destinationPath: output)).status,
            SaveMapStatus.saved,
          );
        },
      );
      expect(checked!.status, MapOutputStatus.matches);
      expect(checked.artifact.path, output);
      expect(checked.artifact.build, isNull);
      final observation = Observation(
        scenario: 'R04',
        environment: '테스트 환경',
        expected: '목표',
        observed: '모의 결과',
        evidence: 'fixture',
        result: ObservationResult.inconclusive,
      );
      final first = await checked.record(observation);
      final second = await checked.record(observation);
      expect(second, isNotNull);
      expect(second, isNot(first));
      final data =
          jsonDecode(await File(first!).readAsString()) as Map<String, dynamic>;
      expect(data['sha256'], checked.artifact.fingerprint.sha256Digest);
      expect(data['scenario'], 'R04');
      expect(data['result'], 'inconclusive');
      expect(data['observed'], '모의 결과');
      expect(data.containsKey('path'), isFalse);
      expect(await hashes.fingerprint(output), checked.artifact.fingerprint);
      expect(await checked.openFolder(), isTrue);
      expect(opened, [output]);
      final moved = await File(output).rename('$output.moved');
      expect(await checked.record(observation), isNull);
      expect(await checked.openFolder(), isFalse);
      expect(opened, [output]);
      await moved.rename(output);
      expect(
        await tests.run(
          MapArtifactKind.ordinary,
          active: () => true,
          dispatch: () async {},
        ),
        isNull,
      );
      expect(
        await archive.readResource(output, transferSoundPath),
        pcmSoundFixture(),
      );
      expect(
        await f.workspace.close(
          b,
          expectedRevision: b.revision,
          discardChanges: true,
        ),
        isTrue,
      );
      final reopened = (await f.workspace.open(path: output))!;
      final session = reopened.maps.state.session!;
      final copied = ChkTriggers.read(session.rawDocument).records.single;
      int argument(int slot, int offset) => ByteData.sublistView(
        Uint8List.fromList(copied.slot(true, slot)),
      ).getUint32(offset, Endian.little);
      final location = argument(0, 0);
      expect(location, preview.plan.locations[6]);
      expect(location, isNot(6));
      final region =
          session.objectViews.locationSections.single.locations[location - 1];
      expect(
        (region.left, region.top, region.right, region.bottom),
        (96, 96, 288, 288),
      );
      final strings = ChkResourceEditor.table(session.rawDocument);
      expect(argument(1, 4), region.stringId);
      expect(strings.entryForId(region.stringId)!.rawBytes, [4, 0x81, 0xff]);
      expect(
        strings.entryForId(argument(2, 8))!.rawBytes,
        transferSoundPath.codeUnits,
      );
      expect(
        const RawChkEncoder().encode(reopened.maps.state.session!.rawDocument),
        expected,
      );
      expect(await hashes.fingerprint(originalA), hashA);
      expect(await hashes.fingerprint(originalB), hashB);
      expect(await checked.record(observation), isNull);
      expect(await checked.openFolder(), isFalse);
      expect(opened, [output]);
    },
    skip: !Platform.isWindows || helper == null
        ? 'Requires MAP_ARCHIVE_HELPER_PATH on Windows.'
        : false,
  );
}
