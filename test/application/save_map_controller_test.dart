import 'package:starcraft_map_editor/domain/chk/new_map_factory.dart';
import 'dart:typed_data';
import 'package:starcraft_map_editor/application/ports/map_resource_gateway.dart';
import '../fixtures/pcm_sound_fixture.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:starcraft_map_editor/application/documents/open_map_controller.dart';
import 'package:starcraft_map_editor/application/documents/opened_map_session.dart';
import 'package:starcraft_map_editor/domain/chk/typed/chk_trigger_editor.dart';
import 'package:starcraft_map_editor/application/documents/save_map_controller.dart';
import 'package:starcraft_map_editor/application/operations/operation_progress.dart';
import 'package:starcraft_map_editor/application/operations/operation_progress_controller.dart';
import 'package:starcraft_map_editor/application/ports/map_archive_gateway.dart';
import 'package:starcraft_map_editor/application/ports/map_file_picker.dart';
import 'package:starcraft_map_editor/application/ports/map_file_fingerprint_gateway.dart';
import 'package:starcraft_map_editor/application/ports/map_save_file_gateway.dart';
import 'package:starcraft_map_editor/application/recent_projects/recent_projects_service.dart';
import 'package:starcraft_map_editor/application/terrain/terrain_editing_controller.dart';
import 'package:starcraft_map_editor/domain/chk/chk.dart';
import 'package:starcraft_map_editor/domain/diagnostics/editor_diagnostic.dart';
import 'package:starcraft_map_editor/infrastructure/settings/in_memory_settings_store.dart';

void main() {
  group('SaveMapController', () {
    late _FakeMapArchiveGateway archiveGateway;
    late _FakeMapFilePicker filePicker;
    late _FakeMapFileFingerprintGateway fingerprintGateway;
    late _FakeMapSaveFileGateway saveFileGateway;
    late OperationProgressController progressController;
    late RecentProjectsService recentProjectsService;
    late _CallbackSettingsStore recentSettings;
    late OpenMapController openMapController;
    late SaveMapController saveMapController;
    late ExtractedMap sourceMap;

    setUp(() async {
      sourceMap = _createExtractedMap(
        sourcePath: r'C:\Maps\Arena.scx',
        chkBytes: _validChkBytes(),
      );
      archiveGateway = _FakeMapArchiveGateway(sourceMap);
      filePicker = _FakeMapFilePicker(
        openPath: sourceMap.sourcePath!,
        savePath: r'C:\Maps\Arena Copy.scx',
      );
      saveFileGateway = _FakeMapSaveFileGateway();
      fingerprintGateway = _FakeMapFileFingerprintGateway(
        defaultResponses: {
          sourceMap.sourcePath!: _originalFingerprint(),
          saveFileGateway.workspace.temporaryOutputPath: _outputFingerprint(),
        },
      );
      progressController = OperationProgressController();
      recentSettings = _CallbackSettingsStore();
      recentProjectsService = RecentProjectsService(recentSettings);
      openMapController = OpenMapController(
        archiveGateway: archiveGateway,
        filePicker: filePicker,
        fingerprintGateway: fingerprintGateway,
        recentProjectsService: recentProjectsService,
        operationProgressController: progressController,
      );
      saveMapController = SaveMapController(
        archiveGateway: archiveGateway,
        filePicker: filePicker,
        fingerprintGateway: fingerprintGateway,
        saveFileGateway: saveFileGateway,
        openMapController: openMapController,
        operationProgressController: progressController,
      );
      await openMapController.open();
    });

    tearDown(() async {
      await saveMapController.dispose();
      await openMapController.dispose();
      await progressController.dispose();
    });
    test(
      'cancel and concurrent Save As never return the preceding output',
      () async {
        final saved = await saveMapController.saveAs();
        expect(saved.status, SaveMapStatus.saved);
        final pending = openMapController
            .createNew(
              NewMapOptions(rawTileValue: 32),
              expectedSession: openMapController.state.session,
            )
            .session!;
        filePicker.cancelSave = true;
        final first = saveMapController.saveAs();
        final duplicate = saveMapController.saveAs();
        for (final result in [
          await first,
          await duplicate,
          saveMapController.state,
        ]) {
          expect(result.status, SaveMapStatus.idle);
          expect(result.outputPath, isNull);
          expect(result.artifact, isNull);
          expect(result.backupPath, isNull);
        }
        expect(openMapController.state.session, same(pending));
        expect(pending.isDirty, isTrue);
        expect(archiveGateway.writeRequests, hasLength(1));
        expect(filePicker.saveSuggestedNames, hasLength(2));
      },
    );
    test('new map Save As never fingerprints a nonexistent source', () async {
      openMapController.createNew(
        NewMapOptions(rawTileValue: 32),
        expectedSession: openMapController.state.session,
      );
      fingerprintGateway.paths.clear();
      final result = await saveMapController.saveAs();
      expect(result.status, SaveMapStatus.saved);
      expect(archiveGateway.writeRequests.single.sourcePath, isNull);
      expect(
        fingerprintGateway.paths,
        everyElement(saveFileGateway.workspace.temporaryOutputPath),
      );
      expect(openMapController.state.session!.sourcePath, filePicker.savePath);
      expect(openMapController.state.session!.isNewMap, isFalse);
      expect(openMapController.state.session!.isDirty, isFalse);
      expect(filePicker.saveSuggestedNames.single, contains('Untitled'));
    });
    for (final failure in ['write', 'verify', 'promote', 'extension']) {
      test('new map $failure failure preserves unsaved session', () async {
        final session = openMapController
            .createNew(
              NewMapOptions(rawTileValue: 32),
              expectedSession: openMapController.state.session,
            )
            .session!;
        if (failure == 'write') {
          archiveGateway.writeFailure = EditorDiagnostic(
            code: 'FAIL',
            severity: DiagnosticSeverity.error,
            message: 'failed',
            stage: DiagnosticStage.save,
          );
        }
        if (failure == 'verify') {
          archiveGateway.verifiedChkBytes = _validChkBytes();
        }
        if (failure == 'promote') {
          saveFileGateway.promotionError = StateError('failed');
        }
        final result = await saveMapController.saveAs(
          destinationPath: failure == 'extension' ? r'C:\Maps\wrong.scm' : null,
        );
        expect(result.status, SaveMapStatus.failed);
        expect(openMapController.state.session, same(session));
        expect(session.isDirty, isTrue);
        expect(saveFileGateway.promotedDestination, isNull);
      });
    }

    test(
      'invalid briefing text reference stops before archive writing',
      () async {
        final before = openMapController.state.session!;
        final bytes = ChkTrigger.create(briefing: true).bytes.toList()
          ..[346] = 3
          ..[324] = 255;
        final doc = before.rawDocument.appendSection(
          RawChkSection(
            nameBytes: 'MBRF'.codeUnits,
            declaredLength: 2400,
            payload: bytes,
            sourceOffset: 0,
            isDirty: true,
          ),
        );
        openMapController.adoptEditedSession(
          OpenedMapSession(
            extractedMap: before.extractedMap,
            rawDocument: doc,
            metadataViews: before.metadataViews,
            stringViews: before.stringViews,
            terrainViews: before.terrainViews,
            objectViews: before.objectViews,
            sourceFingerprint: before.sourceFingerprint,
            diagnostics: before.diagnostics,
          ),
        );
        final result = await saveMapController.saveAs();
        expect(result.status, SaveMapStatus.failed);
        expect(
          result.diagnostics.single.code,
          SaveMapDiagnosticCodes.invalidTriggers,
        );
        expect(result.diagnostics.single.rawDetails, contains('Briefing 1'));
        expect(archiveGateway.writeRequests, isEmpty);
        expect(saveFileGateway.promotedDestination, isNull);
      },
    );
    for (final corrupt in [false, true]) {
      test(
        'pending sound byte verification before promotion (corrupt=$corrupt)',
        () async {
          final original = openMapController.state.session!;
          final sounds = {r'staredit\wav\own.wav': pcmSoundFixture()};
          openMapController.adoptEditedSession(
            OpenedMapSession(
              extractedMap: original.extractedMap,
              rawDocument: original.rawDocument,
              metadataViews: original.metadataViews,
              stringViews: original.stringViews,
              terrainViews: original.terrainViews,
              objectViews: original.objectViews,
              sourceFingerprint: original.sourceFingerprint,
              diagnostics: original.diagnostics,
              resourceEdits: sounds,
            ),
          );
          final pending = openMapController.state.session;
          archiveGateway.corruptResource = corrupt;
          final result = await saveMapController.saveAs();
          expect(archiveGateway.writeRequests.single.resourceEdits, sounds);
          if (corrupt) {
            expect(result.status, SaveMapStatus.failed);
            expect(saveFileGateway.promotedDestination, isNull);
            expect(openMapController.state.session, same(pending));
          } else {
            expect(result.status, SaveMapStatus.saved);
            expect(openMapController.state.session!.resourceEdits, isEmpty);
            expect(openMapController.state.session!.isDirty, isFalse);
          }
        },
      );
    }
    test(
      'invalid edited trigger references stop before archive writes',
      () async {
        final before = openMapController.state.session!;
        final bytes = ChkTrigger.create().bytes.toList()
          ..[346] = 9
          ..[324] = 255;
        final doc = before.rawDocument.appendSection(
          RawChkSection(
            nameBytes: 'TRIG'.codeUnits,
            declaredLength: 2400,
            payload: bytes,
            sourceOffset: 0,
            isDirty: true,
          ),
        );
        openMapController.adoptEditedSession(
          OpenedMapSession(
            extractedMap: before.extractedMap,
            rawDocument: doc,
            metadataViews: before.metadataViews,
            stringViews: before.stringViews,
            terrainViews: before.terrainViews,
            objectViews: before.objectViews,
            sourceFingerprint: before.sourceFingerprint,
            diagnostics: before.diagnostics,
          ),
        );
        final result = await saveMapController.saveAs();
        expect(result.status, SaveMapStatus.failed);
        expect(
          result.diagnostics.single.code,
          SaveMapDiagnosticCodes.invalidTriggers,
        );
        expect(archiveGateway.writeRequests, isEmpty);
      },
    );

    test(
      'writes, reopens, verifies, promotes, and adopts the saved map',
      () async {
        final state = await saveMapController.saveAs();

        expect(state.status, SaveMapStatus.saved);
        expect(state.outputPath, r'C:\Maps\Arena Copy.scx');
        expect(filePicker.saveSuggestedNames, ['Arena Copy.scx']);
        expect(archiveGateway.writeRequests, hasLength(1));
        expect(
          archiveGateway.writeRequests.single.sourcePath,
          sourceMap.sourcePath!,
        );
        expect(
          archiveGateway.writeRequests.single.temporaryOutputPath,
          saveFileGateway.workspace.temporaryOutputPath,
        );
        expect(
          archiveGateway.writeRequests.single.scenarioChkBytes,
          sourceMap.scenarioChkBytes,
        );
        expect(archiveGateway.openRequests, hasLength(2));
        expect(
          archiveGateway.openRequests.last.sourcePath,
          saveFileGateway.workspace.temporaryOutputPath,
        );
        expect(saveFileGateway.promotedDestination, state.outputPath);
        expect(saveFileGateway.cleanupCount, 1);
        expect(
          openMapController.state.session!.sourcePath,
          r'C:\Maps\Arena Copy.scx',
        );
        expect(
          openMapController.state.session!.sourceFingerprint,
          _outputFingerprint(),
        );
        expect(
          openMapController
              .state
              .session!
              .terrainViews
              .tileMaps
              .single
              .tileCount,
          64 * 96,
        );
        expect(fingerprintGateway.paths, [
          sourceMap.sourcePath!,
          sourceMap.sourcePath!,
          sourceMap.sourcePath!,
          saveFileGateway.workspace.temporaryOutputPath,
          sourceMap.sourcePath!,
        ]);
        expect(progressController.current!.phase, OperationPhase.succeeded);
        expect(
          (await recentProjectsService.load()).first.path,
          r'C:\Maps\Arena Copy.scx',
        );
      },
    );

    test(
      'writes the edited MTXM bytes and adopts a clean saved session',
      () async {
        final terrainEditingController = TerrainEditingController(
          openMapController: openMapController,
        );
        addTearDown(terrainEditingController.dispose);
        terrainEditingController.synchronizeSession(
          openMapController.state.session,
        );
        terrainEditingController.selectTileAt(
          const TerrainTileCoordinate(x: 1, y: 0),
        );

        expect(
          terrainEditingController.paintTiles(const [
            TerrainTileCoordinate(x: 2, y: 0),
          ]),
          isTrue,
        );
        expect(openMapController.state.session!.isDirty, isTrue);

        final state = await saveMapController.saveAs();

        expect(state.status, SaveMapStatus.saved);
        final writtenDocument = const RawChkParser()
            .parse(archiveGateway.writeRequests.single.scenarioChkBytes)
            .document!;
        final writtenTerrain = const ChkTerrainViewDecoder()
            .decode(writtenDocument)
            .tileMaps
            .single;
        expect(writtenTerrain.rawTileValueAt(x: 1, y: 0), 1);
        expect(writtenTerrain.rawTileValueAt(x: 2, y: 0), 1);
        expect(
          sourceMap.scenarioChkBytes,
          _validChkBytes(),
          reason: 'The input archive snapshot must remain byte-exact.',
        );
        expect(openMapController.state.session!.isDirty, isFalse);
        expect(
          openMapController.state.session!.terrainViews.tileMaps.single
              .rawTileValueAt(x: 2, y: 0),
          1,
        );
      },
    );

    test('refuses to overwrite the current source path', () async {
      final state = await saveMapController.saveAs(
        destinationPath: sourceMap.sourcePath!.toLowerCase(),
        replaceExisting: true,
      );

      expect(state.status, SaveMapStatus.failed);
      expect(
        state.diagnostics.single.code,
        SaveMapDiagnosticCodes.sourceDestinationSame,
      );
      expect(archiveGateway.writeRequests, isEmpty);
      expect(saveFileGateway.createWorkspaceCount, 0);
      expect(
        openMapController.state.session!.sourcePath,
        sourceMap.sourcePath!,
      );
    });

    for (final phase in ['write', 'promote', 'recent']) {
      test('preserves edits made during Save As $phase', () async {
        final terrain = TerrainEditingController(
          openMapController: openMapController,
        );
        addTearDown(terrain.dispose);
        terrain.synchronizeSession(openMapController.state.session);
        terrain.selectTileAt(const TerrainTileCoordinate(x: 1, y: 0));
        late OpenedMapSession edited;
        void edit() {
          expect(
            terrain.paintTiles(const [TerrainTileCoordinate(x: 2, y: 0)]),
            isTrue,
          );
          edited = openMapController.state.session!;
        }

        if (phase == 'write') archiveGateway.onWrite = edit;
        if (phase == 'promote') saveFileGateway.onPromote = edit;
        if (phase == 'recent') recentSettings.onWrite = edit;

        final saved = await saveMapController.saveAs();

        if (phase == 'write') {
          expect(saved.status, SaveMapStatus.failed);
          expect(saveFileGateway.promotedDestination, isNull);
        } else {
          expect(saved.status, SaveMapStatus.saved);
          expect(saveFileGateway.promotedDestination, saved.outputPath);
          expect(saved.artifact, isNull);
          expect(
            saved.diagnostics.any(
              (d) => d.code == SaveMapDiagnosticCodes.newerEditsPreserved,
            ),
            isTrue,
          );
        }
        expect(openMapController.state.session, same(edited));
        expect(edited.isDirty, isTrue);
        expect(terrain.canUndo, isTrue);
        expect(
          archiveGateway.writeRequests.single.scenarioChkBytes,
          sourceMap.scenarioChkBytes,
        );
        expect(terrain.undo(), isTrue);
        expect(openMapController.state.session!.isDirty, isFalse);
      });
    }

    test('refuses Save As during an active brush transaction', () async {
      final owner = Object();
      openMapController.editHistory.beginTransaction(owner);
      final result = await saveMapController.saveAs();
      expect(result.status, SaveMapStatus.failed);
      expect(
        result.diagnostics.single.code,
        SaveMapDiagnosticCodes.operationBusy,
      );
      expect(archiveGateway.writeRequests, isEmpty);
      expect(saveFileGateway.promotedDestination, isNull);
      expect(openMapController.editHistory.isTransactionActive, isTrue);
      openMapController.editHistory.endTransaction(owner);
    });

    test('refuses an existing destination without changing it', () async {
      saveFileGateway.destinationAlreadyExists = true;

      final state = await saveMapController.saveAs(
        destinationPath: r'C:\Maps\Existing.scx',
      );

      expect(state.status, SaveMapStatus.failed);
      expect(
        state.diagnostics.single.code,
        SaveMapDiagnosticCodes.destinationExists,
      );
      expect(archiveGateway.writeRequests, isEmpty);
      expect(saveFileGateway.createWorkspaceCount, 0);
      expect(saveFileGateway.promotedDestination, isNull);
    });

    test(
      'backs up and replaces a destination confirmed by the Save As dialog',
      () async {
        const destinationPath = r'C:\Maps\Arena Copy.scx';
        const backupPath = r'C:\Maps\Arena Copy.scx.backup-test.bak';
        saveFileGateway.destinationAlreadyExists = true;
        saveFileGateway.promotionResult = MapSavePromotionResult(
          backupPath: backupPath,
        );
        fingerprintGateway.defaultResponses[destinationPath] =
            _existingDestinationFingerprint();

        final state = await saveMapController.saveAs();

        expect(state.status, SaveMapStatus.saved);
        expect(state.outputPath, destinationPath);
        expect(state.backupPath, backupPath);
        expect(saveFileGateway.promotedDestination, destinationPath);
        expect(saveFileGateway.promotedReplaceExisting, isTrue);
        expect(
          state.diagnostics.last.code,
          SaveMapDiagnosticCodes.backupCreated,
        );
        expect(state.diagnostics.last.filePath, backupPath);
        expect(
          openMapController.state.session!.diagnostics
              .where(
                (diagnostic) =>
                    diagnostic.code == SaveMapDiagnosticCodes.backupCreated,
              )
              .toList(),
          isEmpty,
        );
      },
    );

    test('rejects a relative destination before filesystem access', () async {
      final state = await saveMapController.saveAs(
        destinationPath: 'relative.scx',
      );

      expect(state.status, SaveMapStatus.failed);
      expect(
        state.diagnostics.single.code,
        SaveMapDiagnosticCodes.invalidDestinationPath,
      );
      expect(saveFileGateway.createWorkspaceCount, 0);
      expect(archiveGateway.writeRequests, isEmpty);
    });

    test(
      'does not promote a temporary map with mismatched CHK bytes',
      () async {
        archiveGateway.verifiedChkBytes = _alternateValidChkBytes();

        final state = await saveMapController.saveAs(
          destinationPath: r'C:\Maps\Mismatch.scx',
        );

        expect(state.status, SaveMapStatus.failed);
        expect(
          state.diagnostics.single.code,
          SaveMapDiagnosticCodes.verificationBytesMismatch,
        );
        expect(saveFileGateway.promotedDestination, isNull);
        expect(saveFileGateway.cleanupCount, 1);
        expect(
          openMapController.state.session!.sourcePath,
          sourceMap.sourcePath!,
        );
        expect(progressController.current!.phase, OperationPhase.failed);
      },
    );

    test('does not promote when temporary archive writing fails', () async {
      archiveGateway.writeFailure = EditorDiagnostic(
        code: 'ARCHIVE_SCENARIO_REPLACE_FAILED',
        message: 'scenario.chk replacement failed.',
        severity: DiagnosticSeverity.error,
        stage: DiagnosticStage.save,
      );

      final state = await saveMapController.saveAs(
        destinationPath: r'C:\Maps\Write Failure.scx',
      );

      expect(state.status, SaveMapStatus.failed);
      expect(state.diagnostics.single.code, 'ARCHIVE_SCENARIO_REPLACE_FAILED');
      expect(saveFileGateway.promotedDestination, isNull);
      expect(saveFileGateway.cleanupCount, 1);
      expect(archiveGateway.openRequests, hasLength(1));
    });

    test('reports promotion failure and cleans the workspace', () async {
      saveFileGateway.promotionError = StateError('rename failed');

      final state = await saveMapController.saveAs(
        destinationPath: r'C:\Maps\Promotion Failure.scx',
      );

      expect(state.status, SaveMapStatus.failed);
      expect(
        state.diagnostics.single.code,
        SaveMapDiagnosticCodes.promotionFailed,
      );
      expect(saveFileGateway.cleanupCount, 1);
      expect(
        openMapController.state.session!.sourcePath,
        sourceMap.sourcePath!,
      );
    });

    test('does not replace a destination changed during Save As', () async {
      const destinationPath = r'C:\Maps\Externally Changed.scx';
      saveFileGateway.destinationAlreadyExists = true;
      fingerprintGateway.defaultResponses[destinationPath] =
          _existingDestinationFingerprint();
      fingerprintGateway.script(destinationPath, [
        _existingDestinationFingerprint(),
        _changedDestinationFingerprint(),
      ]);

      final state = await saveMapController.saveAs(
        destinationPath: destinationPath,
        replaceExisting: true,
      );

      expect(state.status, SaveMapStatus.failed);
      expect(
        state.diagnostics.single.code,
        SaveMapDiagnosticCodes.destinationChangedDuringSave,
      );
      expect(saveFileGateway.promotedDestination, isNull);
      expect(saveFileGateway.cleanupCount, 1);
      expect(
        openMapController.state.session!.sourcePath,
        sourceMap.sourcePath!,
      );
    });

    test('does not replace a destination created during Save As', () async {
      saveFileGateway.destinationExistenceResponses.addAll([false, true]);

      final state = await saveMapController.saveAs(
        destinationPath: r'C:\Maps\Created During Save.scx',
      );

      expect(state.status, SaveMapStatus.failed);
      expect(
        state.diagnostics.single.code,
        SaveMapDiagnosticCodes.destinationChangedDuringSave,
      );
      expect(saveFileGateway.promotedDestination, isNull);
      expect(saveFileGateway.cleanupCount, 1);
    });

    test('reports the backup path when automatic restoration fails', () async {
      const destinationPath = r'C:\Maps\Recovery Required.scx';
      const backupPath = r'C:\Maps\Recovery Required.scx.backup-recovery.bak';
      saveFileGateway.destinationAlreadyExists = true;
      fingerprintGateway.defaultResponses[destinationPath] =
          _existingDestinationFingerprint();
      saveFileGateway.promotionError = MapSavePromotionRecoveryException(
        destinationPath: destinationPath,
        backupPath: backupPath,
        promotionError: StateError('promotion failed'),
        restorationError: StateError('restoration failed'),
      );

      final state = await saveMapController.saveAs(
        destinationPath: destinationPath,
        replaceExisting: true,
      );

      expect(state.status, SaveMapStatus.failed);
      expect(
        state.diagnostics.single.code,
        SaveMapDiagnosticCodes.promotionRecoveryRequired,
      );
      expect(state.diagnostics.single.filePath, backupPath);
      expect(saveFileGateway.cleanupCount, 1);
      expect(
        openMapController.state.session!.sourcePath,
        sourceMap.sourcePath!,
      );
    });

    test('stops before writing when the opened source changed', () async {
      fingerprintGateway.defaultResponses[sourceMap.sourcePath!] =
          _changedFingerprint();

      final state = await saveMapController.saveAs(
        destinationPath: r'C:\Maps\Changed Before Save.scx',
      );

      expect(state.status, SaveMapStatus.failed);
      expect(
        state.diagnostics.single.code,
        SaveMapDiagnosticCodes.sourceChangedBeforeSave,
      );
      expect(saveFileGateway.createWorkspaceCount, 0);
      expect(archiveGateway.writeRequests, isEmpty);
      expect(saveFileGateway.promotedDestination, isNull);
      expect(
        openMapController.state.session!.sourcePath,
        sourceMap.sourcePath!,
      );
    });

    test('does not promote when the source changes during Save As', () async {
      fingerprintGateway.script(sourceMap.sourcePath!, [
        _originalFingerprint(),
        _changedFingerprint(),
      ]);

      final state = await saveMapController.saveAs(
        destinationPath: r'C:\Maps\Changed During Save.scx',
      );

      expect(state.status, SaveMapStatus.failed);
      expect(
        state.diagnostics.single.code,
        SaveMapDiagnosticCodes.sourceChangedDuringSave,
      );
      expect(archiveGateway.writeRequests, hasLength(1));
      expect(saveFileGateway.promotedDestination, isNull);
      expect(saveFileGateway.cleanupCount, 1);
      expect(
        openMapController.state.session!.sourcePath,
        sourceMap.sourcePath!,
      );
      expect(progressController.current!.phase, OperationPhase.failed);
    });

    test(
      'does not promote when the source disappears during Save As',
      () async {
        fingerprintGateway.script(sourceMap.sourcePath!, [
          _originalFingerprint(),
          StateError('source file disappeared'),
        ]);

        final state = await saveMapController.saveAs(
          destinationPath: r'C:\Maps\Deleted During Save.scx',
        );

        expect(state.status, SaveMapStatus.failed);
        expect(
          state.diagnostics.single.code,
          SaveMapDiagnosticCodes.sourceFingerprintFailed,
        );
        expect(archiveGateway.writeRequests, hasLength(1));
        expect(saveFileGateway.promotedDestination, isNull);
        expect(saveFileGateway.cleanupCount, 1);
        expect(
          openMapController.state.session!.sourcePath,
          sourceMap.sourcePath!,
        );
      },
    );
  });
}

class _FakeMapArchiveGateway
    implements MapArchiveGateway, MapArchiveResourceReader {
  bool corruptResource = false;
  @override
  Future<List<int>?> readResource(
    String archivePath,
    String resourcePath,
  ) async =>
      corruptResource ? [0] : writeRequests.single.resourceEdits[resourcePath];
  _FakeMapArchiveGateway(this.sourceMap);

  final ExtractedMap sourceMap;
  final List<MapArchiveOpenRequest> openRequests = [];
  final List<MapArchiveWriteRequest> writeRequests = [];
  Uint8List? verifiedChkBytes;
  EditorDiagnostic? writeFailure;
  void Function()? onWrite;

  @override
  Future<MapArchiveOpenResult> open(MapArchiveOpenRequest request) async {
    openRequests.add(request);
    if (request.sourcePath == sourceMap.sourcePath!) {
      return MapArchiveOpenResult.success(map: sourceMap);
    }
    final chkBytes =
        verifiedChkBytes ??
        Uint8List.fromList(writeRequests.single.scenarioChkBytes);
    return MapArchiveOpenResult.success(
      map: _createExtractedMap(
        sourcePath: request.sourcePath,
        chkBytes: chkBytes,
      ),
    );
  }

  @override
  Future<MapArchiveWriteResult> writeTemporary(
    MapArchiveWriteRequest request,
  ) async {
    writeRequests.add(request);
    onWrite?.call();
    final failure = writeFailure;
    if (failure != null) {
      return MapArchiveWriteResult.failure(diagnostics: [failure]);
    }
    return MapArchiveWriteResult.success(
      temporaryOutputPath: request.temporaryOutputPath,
    );
  }

  @override
  Future<bool> cancel(String operationId) async => false;
}

class _CallbackSettingsStore extends InMemorySettingsStore {
  void Function()? onWrite;

  @override
  Future<void> writeString(String key, String value) async {
    await super.writeString(key, value);
    onWrite?.call();
  }
}

class _FakeMapFilePicker implements MapFilePicker {
  _FakeMapFilePicker({required this.openPath, required this.savePath});

  final String? openPath;
  final String? savePath;
  bool cancelSave = false;
  final List<String> saveSuggestedNames = [];

  @override
  Future<String?> pickMapPath() async => openPath;

  @override
  Future<String?> pickSaveMapPath({required String suggestedName}) async {
    saveSuggestedNames.add(suggestedName);
    return cancelSave ? null : savePath;
  }
}

class _FakeMapFileFingerprintGateway implements MapFileFingerprintGateway {
  _FakeMapFileFingerprintGateway({
    required Map<String, MapFileFingerprint> defaultResponses,
  }) : defaultResponses = {...defaultResponses};

  final Map<String, MapFileFingerprint> defaultResponses;
  final Map<String, List<Object>> _scriptedResponses = {};
  final List<String> paths = [];

  void script(String path, List<Object> responses) {
    _scriptedResponses[path] = [...responses];
  }

  @override
  Future<MapFileFingerprint> fingerprint(String path) async {
    paths.add(path);
    final scripted = _scriptedResponses[path];
    final Object? response = scripted != null && scripted.isNotEmpty
        ? scripted.removeAt(0)
        : defaultResponses[path];
    if (response is MapFileFingerprint) {
      return response;
    }
    if (response != null) {
      throw response;
    }
    throw StateError('No fingerprint configured for $path.');
  }
}

class _FakeMapSaveFileGateway implements MapSaveFileGateway {
  final workspace = MapSaveWorkspace(
    directoryPath: r'C:\Maps\.starcraft_map_editor_save_test',
    temporaryOutputPath:
        r'C:\Maps\.starcraft_map_editor_save_test\temporary-map.scx',
  );

  bool destinationAlreadyExists = false;
  final List<bool> destinationExistenceResponses = [];
  Object? promotionError;
  void Function()? onPromote;
  MapSavePromotionResult promotionResult = MapSavePromotionResult();
  int createWorkspaceCount = 0;
  int cleanupCount = 0;
  String? promotedDestination;
  bool? promotedReplaceExisting;

  @override
  Future<void> cleanup(MapSaveWorkspace workspace) async {
    cleanupCount++;
  }

  @override
  Future<MapSaveWorkspace> createWorkspace(String destinationPath) async {
    createWorkspaceCount++;
    return workspace;
  }

  @override
  Future<bool> destinationExists(String path) async {
    if (destinationExistenceResponses.isNotEmpty) {
      return destinationExistenceResponses.removeAt(0);
    }
    return destinationAlreadyExists;
  }

  @override
  Future<MapSavePromotionResult> promote({
    required MapSaveWorkspace workspace,
    required String destinationPath,
    required bool replaceExisting,
  }) async {
    final error = promotionError;
    if (error != null) {
      throw error;
    }
    promotedDestination = destinationPath;
    promotedReplaceExisting = replaceExisting;
    onPromote?.call();
    return promotionResult;
  }

  @override
  Future<bool> refersToSameLocation(String leftPath, String rightPath) async {
    String normalize(String path) => path.replaceAll('/', r'\').toLowerCase();
    return normalize(leftPath) == normalize(rightPath);
  }
}

MapFileFingerprint _originalFingerprint() {
  return MapFileFingerprint(
    sizeBytes: 4096,
    modifiedAt: DateTime.utc(2026, 7, 26, 12),
    sha256Digest:
        '1111111111111111111111111111111111111111111111111111111111111111',
  );
}

MapFileFingerprint _changedFingerprint() {
  return MapFileFingerprint(
    sizeBytes: 4096,
    modifiedAt: DateTime.utc(2026, 7, 26, 12),
    sha256Digest:
        '2222222222222222222222222222222222222222222222222222222222222222',
  );
}

MapFileFingerprint _outputFingerprint() {
  return MapFileFingerprint(
    sizeBytes: 4352,
    modifiedAt: DateTime.utc(2026, 7, 26, 12, 1),
    sha256Digest:
        '3333333333333333333333333333333333333333333333333333333333333333',
  );
}

MapFileFingerprint _existingDestinationFingerprint() {
  return MapFileFingerprint(
    sizeBytes: 2048,
    modifiedAt: DateTime.utc(2026, 7, 26, 11),
    sha256Digest:
        '4444444444444444444444444444444444444444444444444444444444444444',
  );
}

MapFileFingerprint _changedDestinationFingerprint() {
  return MapFileFingerprint(
    sizeBytes: 2048,
    modifiedAt: DateTime.utc(2026, 7, 26, 11),
    sha256Digest:
        '5555555555555555555555555555555555555555555555555555555555555555',
  );
}

ExtractedMap _createExtractedMap({
  required String sourcePath,
  required Uint8List chkBytes,
}) {
  return ExtractedMap(
    sourcePath: sourcePath,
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

Uint8List _validChkBytes() {
  return _chkBytes([
    _section('TYPE', [0x52, 0x41, 0x57, 0x53]),
    _section('VER ', [206, 0]),
    _section('IVER', [10, 0]),
    _section('DIM ', [64, 0, 96, 0]),
    _section('ERA ', [4, 0]),
    _section('MTXM', _terrainPayload(width: 64, height: 96)),
  ]);
}

Uint8List _alternateValidChkBytes() {
  return _chkBytes([
    _section('TYPE', [0x52, 0x41, 0x57, 0x53]),
    _section('VER ', [205, 0]),
    _section('IVER', [10, 0]),
    _section('DIM ', [64, 0, 96, 0]),
    _section('ERA ', [4, 0]),
    _section('MTXM', _terrainPayload(width: 64, height: 96)),
  ]);
}

List<int> _terrainPayload({required int width, required int height}) {
  return List<int>.generate(
    width * height * 2,
    (index) => index.isEven ? (index ~/ 2) % 32 : 0,
    growable: false,
  );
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
