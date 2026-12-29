import '../../domain/chk/chk.dart';
import '../../domain/diagnostics/editor_diagnostic.dart';
import '../ports/eud_build_file_gateway.dart';
import '../ports/eud_build_gateway.dart';
import '../ports/eud_compiler_gateway.dart';
import '../ports/eud_tool_inspector.dart';
import '../ports/map_archive_gateway.dart';
import '../ports/map_file_fingerprint_gateway.dart';
import '../documents/map_test_artifact.dart';

abstract final class EudBuildPipelineDiagnosticCodes {
  static const duplicateBuildId = 'EUD_BUILD_DUPLICATE_ID';
  static const toolChanged = 'EUD_BUILD_TOOL_CHANGED';
  static const invalidInputs = 'EUD_BUILD_INVALID_INPUTS';
  static const inputOutputSame = 'EUD_BUILD_INPUT_OUTPUT_SAME';
  static const inputFingerprintFailed = 'EUD_BUILD_INPUT_FINGERPRINT_FAILED';
  static const sourceFingerprintFailed = 'EUD_BUILD_SOURCE_FINGERPRINT_FAILED';
  static const destinationExists = 'EUD_BUILD_DESTINATION_EXISTS';
  static const destinationFingerprintFailed =
      'EUD_BUILD_DESTINATION_FINGERPRINT_FAILED';
  static const workspaceFailed = 'EUD_BUILD_WORKSPACE_FAILED';
  static const processStreamEnded = 'EUD_BUILD_PROCESS_STREAM_ENDED';
  static const eventBuildIdMismatch = 'EUD_BUILD_EVENT_ID_MISMATCH';
  static const outputInvalid = 'EUD_BUILD_OUTPUT_INVALID';
  static const outputArchiveInvalid = 'EUD_BUILD_OUTPUT_ARCHIVE_INVALID';
  static const outputChkInvalid = 'EUD_BUILD_OUTPUT_CHK_INVALID';
  static const outputStructureInvalid = 'EUD_BUILD_OUTPUT_STRUCTURE_INVALID';
  static const inputChanged = 'EUD_BUILD_INPUT_CHANGED';
  static const sourceChanged = 'EUD_BUILD_SOURCE_CHANGED';
  static const destinationChanged = 'EUD_BUILD_DESTINATION_CHANGED';
  static const promotionFailed = 'EUD_BUILD_PROMOTION_FAILED';
  static const promotionRecoveryRequired =
      'EUD_BUILD_PROMOTION_RECOVERY_REQUIRED';
  static const backupCreated = 'EUD_BUILD_BACKUP_CREATED';
  static const cleanupFailed = 'EUD_BUILD_CLEANUP_FAILED';
  static const unexpectedFailure = 'EUD_BUILD_UNEXPECTED_FAILURE';
  static const projectChanged = 'EUD_BUILD_PROJECT_CHANGED';
}

final class SafeEudBuildPipeline implements EudBuildGateway {
  SafeEudBuildPipeline({
    required this.toolInspector,
    required this.compilerGateway,
    required this.archiveGateway,
    required this.fingerprintGateway,
    required this.buildFileGateway,
    this.validateOutput,
    this.rawChkParser = const RawChkParser(),
    this.metadataViewDecoder = const ChkMetadataViewDecoder(),
    this.archiveTimeout = const Duration(seconds: 30),
  }) {
    if (archiveTimeout <= Duration.zero) {
      throw ArgumentError.value(
        archiveTimeout,
        'archiveTimeout',
        'The archive timeout must be positive.',
      );
    }
  }

  final EudToolInspector toolInspector;
  final EudCompilerGateway compilerGateway;
  final MapArchiveGateway archiveGateway;
  final MapFileFingerprintGateway fingerprintGateway;
  final EudBuildFileGateway buildFileGateway;
  final Future<void> Function(String path)? validateOutput;
  final RawChkParser rawChkParser;
  final ChkMetadataViewDecoder metadataViewDecoder;
  final Duration archiveTimeout;
  final Set<String> _activeBuildIds = {};
  final Set<String> _activeCompilerBuildIds = {};

  @override
  Stream<EudBuildEvent> build(EudBuildPlan plan) async* {
    if (!_activeBuildIds.add(plan.buildId)) {
      yield EudBuildEvent.failed(
        buildId: plan.buildId,
        diagnostic: _diagnostic(
          code: EudBuildPipelineDiagnosticCodes.duplicateBuildId,
          message: 'A build with this ID is already active.',
          messageId: 'editorABuildWithThisIDIsAlreadyActive',
          filePath: plan.configuration.entrySourcePath,
          remediation: 'Wait for the active build to finish and retry.',
          remediationId: 'editorWaitForTheActiveBuildToFinishAndRetry',
        ),
      );
      return;
    }

    EudBuildWorkspace? workspace;
    EudBuildEvent? terminalEvent;
    final trailingDiagnostics = <EditorDiagnostic>[];
    try {
      _requireCurrentContext(plan);
      final inspected = await _inspectUnchangedTool(plan);
      for (final diagnostic in inspected.diagnostics) {
        yield EudBuildEvent.diagnostic(
          buildId: plan.buildId,
          diagnostic: diagnostic,
        );
      }

      try {
        await buildFileGateway.validateInputs(plan.configuration);
      } on Object catch (error, stackTrace) {
        throw _EudBuildFailure(
          _diagnostic(
            code: EudBuildPipelineDiagnosticCodes.invalidInputs,
            message: 'The EUD build inputs are not safe regular files.',
            messageId: 'editorTheEUDBuildInputsAreNotSafeRegularFiles',
            filePath: plan.configuration.entrySourcePath,
            remediation:
                'Check the base map, source root, entry source, and output '
                'folder.',
            remediationId: 'editorCheckTheBaseMapSourceRootEntrySourceAnd',
            rawDetails: '$error\n$stackTrace',
          ),
        );
      }

      final sameInputAndOutput = await buildFileGateway.refersToSameLocation(
        plan.configuration.baseMapPath,
        plan.configuration.outputMapPath,
      );
      if (sameInputAndOutput) {
        throw _EudBuildFailure(
          _diagnostic(
            code: EudBuildPipelineDiagnosticCodes.inputOutputSame,
            message: 'The EUD output resolves to the base map.',
            messageId: 'editorTheEUDOutputResolvesToTheBaseMap',
            filePath: plan.configuration.outputMapPath,
            remediation: 'Choose a separate output file.',
            remediationId: 'editorChooseASeparateOutputFile',
          ),
        );
      }

      final inputFingerprintAtStart = await _fingerprint(
        path: plan.configuration.baseMapPath,
        code: EudBuildPipelineDiagnosticCodes.inputFingerprintFailed,
        message: 'The EUD base map fingerprint could not be calculated.',
      );
      final generated = plan.configuration.generatedSettings;
      if (generated != null) {
        yield EudBuildEvent.stdoutLine(
          buildId: plan.buildId,
          text:
              'Generated settings manifest (runtime unverified):\n${generated.manifest}',
        );
      }
      if (generated != null &&
          inputFingerprintAtStart.sha256Digest != generated.mapSha256) {
        throw _EudBuildFailure(
          _diagnostic(
            code: EudBuildPipelineDiagnosticCodes.projectChanged,
            message: 'The base map does not match the EUD project binding.',
            messageId: 'editorTheBaseMapDoesNotMatchTheEUDProject',
            filePath: plan.configuration.baseMapPath,
            remediation: 'Open and verify the bound map, then prepare again.',
            remediationId: 'editorOpenAndVerifyTheBoundMapThenPrepareAgain',
          ),
        );
      }
      final sourceFingerprintAtStart = plan.configuration.settingsOnly
          ? null
          : await _fingerprint(
              path: plan.configuration.entrySourcePath,
              code: EudBuildPipelineDiagnosticCodes.sourceFingerprintFailed,
              message:
                  'The epScript entry source fingerprint could not be calculated.',
            );

      final destinationExistedAtStart = await buildFileGateway
          .destinationExists(plan.configuration.outputMapPath);
      if (destinationExistedAtStart && !plan.replaceExistingOutput) {
        throw _EudBuildFailure(
          _diagnostic(
            code: EudBuildPipelineDiagnosticCodes.destinationExists,
            message: 'The EUD output already exists.',
            messageId: 'editorTheEUDOutputAlreadyExists',
            filePath: plan.configuration.outputMapPath,
            remediation:
                'Choose a new output or explicitly confirm replacement.',
            remediationId:
                'editorChooseANewOutputOrExplicitlyConfirmReplacement',
          ),
        );
      }
      final destinationFingerprintAtStart = destinationExistedAtStart
          ? await _fingerprint(
              path: plan.configuration.outputMapPath,
              code:
                  EudBuildPipelineDiagnosticCodes.destinationFingerprintFailed,
              message:
                  'The existing EUD output fingerprint could not be '
                  'calculated.',
            )
          : null;

      try {
        workspace = await buildFileGateway.createWorkspace(plan.configuration);
      } on Object catch (error, stackTrace) {
        throw _EudBuildFailure(
          _diagnostic(
            code: EudBuildPipelineDiagnosticCodes.workspaceFailed,
            message: 'The temporary EUD build workspace could not be created.',
            messageId: 'editorTheTemporaryEUDBuildWorkspaceCouldNotBeCreated',
            filePath: plan.configuration.outputMapPath,
            remediation:
                'Check output folder permissions and available disk space.',
            remediationId:
                'editorCheckOutputFolderPermissionsAndAvailableDiskSpace',
            rawDetails: '$error\n$stackTrace',
          ),
        );
      }

      final compilerRequest = plan.configuration.createCompilerRequest(
        buildId: plan.buildId,
        tool: inspected.tool!,
        settingsFilePath: workspace.settingsFilePath,
        timeout: plan.timeout,
      );
      var processSucceeded = false;
      _activeCompilerBuildIds.add(plan.buildId);
      try {
        await for (final event in compilerGateway.build(compilerRequest)) {
          if (event.buildId != plan.buildId) {
            await compilerGateway.cancel(plan.buildId);
            throw _EudBuildFailure(
              _diagnostic(
                code: EudBuildPipelineDiagnosticCodes.eventBuildIdMismatch,
                message: 'euddraft returned an event for a different build.',
                messageId: 'editorEuddraftReturnedAnEventForADifferentBuild',
                filePath: workspace.settingsFilePath,
                remediation: 'Inspect the build log and retry.',
                remediationId: 'editorInspectTheBuildLogAndRetry',
                rawDetails: 'expected=${plan.buildId}; actual=${event.buildId}',
              ),
            );
          }

          if (event.kind == EudBuildEventKind.succeeded) {
            processSucceeded = true;
            break;
          }
          if (event.isTerminal) {
            terminalEvent = event;
            break;
          }
          yield event;
        }
      } finally {
        _activeCompilerBuildIds.remove(plan.buildId);
      }

      if (terminalEvent == null && !processSucceeded) {
        throw _EudBuildFailure(
          _diagnostic(
            code: EudBuildPipelineDiagnosticCodes.processStreamEnded,
            message: 'The euddraft event stream ended without a result.',
            messageId: 'editorTheEuddraftEventStreamEndedWithoutAResult',
            filePath: workspace.settingsFilePath,
            remediation: 'Inspect the build log and retry.',
            remediationId: 'editorInspectTheBuildLogAndRetry',
          ),
        );
      }

      if (processSucceeded) {
        yield EudBuildEvent.finalizing(buildId: plan.buildId);

        final outputFingerprint = await _fingerprint(
          path: workspace.temporaryOutputMapPath,
          code: EudBuildPipelineDiagnosticCodes.outputInvalid,
          message:
              'euddraft exited successfully but did not create a readable '
              'temporary map.',
          processExitCode: 0,
        );
        if (outputFingerprint.sizeBytes == 0) {
          throw _EudBuildFailure(
            _diagnostic(
              code: EudBuildPipelineDiagnosticCodes.outputInvalid,
              message:
                  'euddraft exited successfully but created an empty '
                  'temporary map.',
              messageId:
                  'editorEuddraftExitedSuccessfullyButCreatedAnEmptyTemporaryMap',
              filePath: workspace.temporaryOutputMapPath,
              remediation: 'Inspect the euddraft output and epScript source.',
              remediationId: 'editorInspectTheEuddraftOutputAndEpScriptSource',
            ),
            exitCode: 0,
          );
        }

        final archiveResult = await archiveGateway.open(
          MapArchiveOpenRequest(
            operationId: '${plan.buildId}-verify-output',
            sourcePath: workspace.temporaryOutputMapPath,
            timeout: archiveTimeout,
          ),
        );
        if (!archiveResult.isSuccess) {
          throw _EudBuildFailure(
            _diagnostic(
              code: EudBuildPipelineDiagnosticCodes.outputArchiveInvalid,
              message:
                  'The temporary EUD output is not a readable map archive.',
              messageId: 'editorTheTemporaryEUDOutputIsNotAReadableMap',
              filePath: workspace.temporaryOutputMapPath,
              remediation:
                  'Inspect the euddraft log and keep the base map unchanged.',
              remediationId: 'editorInspectTheEuddraftLogAndKeepTheBaseMap',
            ),
            diagnostics: archiveResult.diagnostics,
            exitCode: 0,
          );
        }
        for (final diagnostic in archiveResult.diagnostics) {
          yield EudBuildEvent.diagnostic(
            buildId: plan.buildId,
            diagnostic: diagnostic,
          );
        }

        final parseResult = rawChkParser.parse(
          archiveResult.extractedMap!.scenarioChkBytes,
        );
        if (!parseResult.isSuccess) {
          throw _EudBuildFailure(
            _diagnostic(
              code: EudBuildPipelineDiagnosticCodes.outputChkInvalid,
              message: 'The temporary EUD output contains an invalid CHK.',
              messageId: 'editorTheTemporaryEUDOutputContainsAnInvalidCHK',
              filePath: workspace.temporaryOutputMapPath,
              remediation:
                  'Inspect the euddraft log and keep the base map unchanged.',
              remediationId: 'editorInspectTheEuddraftLogAndKeepTheBaseMap',
            ),
            diagnostics: parseResult.diagnostics,
            exitCode: 0,
          );
        }

        final metadata = metadataViewDecoder.decode(parseResult.document!);
        if (metadata.hasBlockingDiagnostics) {
          throw _EudBuildFailure(
            _diagnostic(
              code: EudBuildPipelineDiagnosticCodes.outputStructureInvalid,
              message:
                  'The temporary EUD output failed CHK metadata validation.',
              messageId:
                  'editorTheTemporaryEUDOutputFailedCHKMetadataValidation',
              filePath: workspace.temporaryOutputMapPath,
              remediation:
                  'Inspect the map validation diagnostics and euddraft log.',
              remediationId:
                  'editorInspectTheMapValidationDiagnosticsAndEuddraftLog',
            ),
            diagnostics: metadata.diagnostics,
            exitCode: 0,
          );
        }
        for (final diagnostic in metadata.diagnostics) {
          yield EudBuildEvent.diagnostic(
            buildId: plan.buildId,
            diagnostic: diagnostic,
          );
        }
        final hasMinimumStructure =
            metadata.versions.isNotEmpty &&
            metadata.dimensions.isNotEmpty &&
            metadata.tilesets.isNotEmpty &&
            metadata.dimensions.any(
              (view) => view.width > 0 && view.height > 0,
            );
        if (!hasMinimumStructure) {
          throw _EudBuildFailure(
            _diagnostic(
              code: EudBuildPipelineDiagnosticCodes.outputStructureInvalid,
              message:
                  'The temporary EUD output is missing required VER, DIM, '
                  'or ERA map metadata.',
              messageId: 'editorTheTemporaryEUDOutputIsMissingRequiredVERDIM',
              filePath: workspace.temporaryOutputMapPath,
              remediation: 'Use an intact StarCraft map as the EUD base map.',
              remediationId: 'editorUseAnIntactStarCraftMapAsTheEUDBase',
            ),
            exitCode: 0,
          );
        }

        final inputFingerprintBeforePromotion = await _fingerprint(
          path: plan.configuration.baseMapPath,
          code: EudBuildPipelineDiagnosticCodes.inputFingerprintFailed,
          message: 'The EUD base map fingerprint could not be rechecked.',
          processExitCode: 0,
        );
        if (inputFingerprintBeforePromotion != inputFingerprintAtStart) {
          throw _EudBuildFailure(
            _diagnostic(
              code: EudBuildPipelineDiagnosticCodes.inputChanged,
              message:
                  'The base map changed during the EUD build, so the output '
                  'was not promoted.',
              messageId: 'editorTheBaseMapChangedDuringTheEUDBuildSo',
              filePath: plan.configuration.baseMapPath,
              remediation: 'Review the base map changes and rebuild.',
              remediationId: 'editorReviewTheBaseMapChangesAndRebuild',
              rawDetails:
                  'start=$inputFingerprintAtStart; '
                  'beforePromotion=$inputFingerprintBeforePromotion',
            ),
            exitCode: 0,
          );
        }

        final sourceFingerprintBeforePromotion = plan.configuration.settingsOnly
            ? null
            : await _fingerprint(
                path: plan.configuration.entrySourcePath,
                code: EudBuildPipelineDiagnosticCodes.sourceFingerprintFailed,
                message:
                    'The epScript entry fingerprint could not be rechecked.',
                processExitCode: 0,
              );
        if (sourceFingerprintBeforePromotion != sourceFingerprintAtStart) {
          throw _EudBuildFailure(
            _diagnostic(
              code: EudBuildPipelineDiagnosticCodes.sourceChanged,
              message:
                  'The epScript entry changed during the EUD build, so the '
                  'output was not promoted.',
              messageId: 'editorTheEpScriptEntryChangedDuringTheEUDBuildSo',
              filePath: plan.configuration.entrySourcePath,
              remediation: 'Save the source changes and rebuild.',
              remediationId: 'editorSaveTheSourceChangesAndRebuild',
              rawDetails:
                  'start=$sourceFingerprintAtStart; '
                  'beforePromotion=$sourceFingerprintBeforePromotion',
            ),
            exitCode: 0,
          );
        }

        if (plan.configuration.sourceRevisions.isNotEmpty) {
          await buildFileGateway.validateInputs(plan.configuration);
        }
        await _inspectUnchangedTool(plan, processExitCode: 0);

        await _verifyDestinationUnchanged(
          plan: plan,
          existedAtStart: destinationExistedAtStart,
          fingerprintAtStart: destinationFingerprintAtStart,
        );

        late final EudBuildPromotionResult promotion;
        _requireCurrentContext(plan);
        try {
          await validateOutput?.call(plan.configuration.outputMapPath);
          _requireCurrentContext(plan);
          promotion = await buildFileGateway.promote(
            workspace: workspace,
            destinationPath: plan.configuration.outputMapPath,
            replaceExisting: destinationExistedAtStart,
          );
        } on EudBuildPromotionRecoveryException catch (error, stackTrace) {
          throw _EudBuildFailure(
            _diagnostic(
              code: EudBuildPipelineDiagnosticCodes.promotionRecoveryRequired,
              message:
                  'The previous EUD output is safe in a backup, but automatic '
                  'restoration failed.',
              messageId: 'editorThePreviousEUDOutputIsSafeInABackup',
              filePath: error.backupPath,
              remediation:
                  'Restore the backup to ${error.destinationPath} before '
                  'building again.',
              remediationId: 'editorRestoreTheBackupToBeforeBuildingAgain',
              remediationArguments: [(error.destinationPath).toString()],
              rawDetails: '$error\n$stackTrace',
            ),
            exitCode: 0,
          );
        } on Object catch (error, stackTrace) {
          throw _EudBuildFailure(
            _diagnostic(
              code: EudBuildPipelineDiagnosticCodes.promotionFailed,
              message:
                  'The verified EUD map could not be promoted to its output.',
              messageId: 'editorTheVerifiedEUDMapCouldNotBePromotedTo',
              filePath: plan.configuration.outputMapPath,
              remediation:
                  'Check output folder permissions and choose a new name.',
              remediationId:
                  'editorCheckOutputFolderPermissionsAndChooseANewName',
              rawDetails: '$error\n$stackTrace',
            ),
            exitCode: 0,
          );
        }

        if (promotion.backupPath case final backupPath?) {
          yield EudBuildEvent.diagnostic(
            buildId: plan.buildId,
            diagnostic: EditorDiagnostic(
              code: EudBuildPipelineDiagnosticCodes.backupCreated,
              message:
                  'The previous EUD output was preserved as a recovery '
                  'backup.',
              messageId: 'editorThePreviousEUDOutputWasPreservedAsARecovery',
              severity: DiagnosticSeverity.info,
              stage: DiagnosticStage.compile,
              filePath: backupPath,
              remediation:
                  'Keep the backup until the generated map has been tested.',
              remediationId: 'editorKeepTheBackupUntilTheGeneratedMapHasBeen',
            ),
          );
        }
        terminalEvent = EudBuildEvent.succeeded(
          artifact: MapTestArtifact.eud(
            path: plan.configuration.outputMapPath,
            fingerprint: outputFingerprint,
            createdAtUtc: DateTime.now().toUtc(),
            buildId: plan.buildId,
            toolVersion: plan.tool.version,
            base: inputFingerprintAtStart,
            entry: sourceFingerprintAtStart,
            inputsCurrent: () async {
              final config = plan.configuration;
              if (!config.settingsOnly && config.sourceRevisions.isEmpty) {
                return false;
              }
              await buildFileGateway.validateInputs(config);
              if (await fingerprintGateway.fingerprint(config.baseMapPath) !=
                  inputFingerprintAtStart) {
                return false;
              }
              return config.settingsOnly ||
                  await fingerprintGateway.fingerprint(
                        config.entrySourcePath,
                      ) ==
                      sourceFingerprintAtStart;
            },
          ),
          buildId: plan.buildId,
          exitCode: 0,
        );
      }
    } on _EudBuildFailure catch (failure) {
      trailingDiagnostics.addAll(failure.diagnostics);
      terminalEvent = EudBuildEvent.failed(
        buildId: plan.buildId,
        diagnostic: failure.diagnostic,
        exitCode: failure.exitCode,
      );
    } on Object catch (error, stackTrace) {
      terminalEvent = EudBuildEvent.failed(
        buildId: plan.buildId,
        diagnostic: _diagnostic(
          code: EudBuildPipelineDiagnosticCodes.unexpectedFailure,
          message: 'The safe EUD build pipeline failed unexpectedly.',
          messageId: 'editorTheSafeEUDBuildPipelineFailedUnexpectedly',
          filePath: plan.configuration.outputMapPath,
          remediation: 'Inspect the build log and retry.',
          remediationId: 'editorInspectTheBuildLogAndRetry',
          rawDetails: '$error\n$stackTrace',
        ),
      );
    } finally {
      if (workspace != null) {
        try {
          await buildFileGateway.cleanup(workspace);
        } on Object catch (error, stackTrace) {
          trailingDiagnostics.add(
            EditorDiagnostic(
              code: EudBuildPipelineDiagnosticCodes.cleanupFailed,
              message: 'The temporary EUD build workspace was not removed.',
              messageId: 'editorTheTemporaryEUDBuildWorkspaceWasNotRemoved',
              severity: DiagnosticSeverity.warning,
              stage: DiagnosticStage.compile,
              filePath: workspace.directoryPath,
              remediation:
                  'Close processes using the folder, then remove it manually.',
              remediationId:
                  'editorCloseProcessesUsingTheFolderThenRemoveItManually',
              rawDetails: '$error\n$stackTrace',
            ),
          );
        }
      }
      _activeCompilerBuildIds.remove(plan.buildId);
      _activeBuildIds.remove(plan.buildId);
    }

    for (final diagnostic in trailingDiagnostics) {
      if (diagnostic != terminalEvent?.diagnostic) {
        yield EudBuildEvent.diagnostic(
          buildId: plan.buildId,
          diagnostic: diagnostic,
        );
      }
    }
    if (terminalEvent != null) {
      yield terminalEvent;
    }
  }

  void _requireCurrentContext(EudBuildPlan plan) {
    if (plan.contextIsCurrent?.call() == false) {
      throw _EudBuildFailure(
        _diagnostic(
          code: EudBuildPipelineDiagnosticCodes.projectChanged,
          message:
              'Map, source or EUD project changed. Prepare the build again.',
          messageId: 'editorMapSourceOrEUDProjectChangedPrepareTheBuild',
          filePath: plan.configuration.baseMapPath,
          remediation:
              'Save and verify the current inputs, then prepare again.',
          remediationId: 'editorSaveAndVerifyTheCurrentInputsThenPrepareAgain',
        ),
      );
    }
  }

  @override
  Future<bool> cancel(String buildId) async {
    if (!_activeCompilerBuildIds.contains(buildId)) {
      return false;
    }
    return compilerGateway.cancel(buildId);
  }

  Future<EudToolInspectionResult> _inspectUnchangedTool(
    EudBuildPlan plan, {
    int? processExitCode,
  }) async {
    late final EudToolInspectionResult inspected;
    try {
      inspected = await toolInspector.inspect(switch (plan.tool.pathSource) {
        EudToolPathSource.bundled => EudToolInspectionRequest(
          bundledPath: plan.tool.executablePath,
        ),
        EudToolPathSource.userSettings => EudToolInspectionRequest(
          userSettingsPath: plan.tool.executablePath,
        ),
        EudToolPathSource.projectProfile => EudToolInspectionRequest(
          projectProfilePath: plan.tool.executablePath,
        ),
      });
    } on Object catch (error, stackTrace) {
      throw _EudBuildFailure(
        _diagnostic(
          code: EudBuildPipelineDiagnosticCodes.toolChanged,
          message: 'The selected euddraft installation could not be rechecked.',
          messageId: 'editorTheSelectedEuddraftInstallationCouldNotBeRechecked',
          filePath: plan.tool.executablePath,
          remediation: 'Inspect the tool and prepare a new build.',
          remediationId: 'editorInspectTheToolAndPrepareANewBuild',
          rawDetails: '$error\n$stackTrace',
        ),
        exitCode: processExitCode,
      );
    }
    final actual = inspected.tool;
    final changedFiles =
        {...plan.tool.contentHashes.keys, ...?actual?.contentHashes.keys}
            .where(
              (path) =>
                  plan.tool.contentHashes[path] != actual?.contentHashes[path],
            )
            .toList()
          ..sort();
    if (!inspected.isReady ||
        actual == null ||
        actual.version != plan.tool.version ||
        actual.pathSource != plan.tool.pathSource ||
        changedFiles.isNotEmpty ||
        actual.executablePath.replaceAll('/', r'\').toLowerCase() !=
            plan.tool.executablePath.replaceAll('/', r'\').toLowerCase()) {
      throw _EudBuildFailure(
        _diagnostic(
          code: EudBuildPipelineDiagnosticCodes.toolChanged,
          message:
              'The selected euddraft installation changed or is not ready.',
          messageId: 'editorTheSelectedEuddraftInstallationChangedOrIsNotReady',
          filePath: plan.tool.executablePath,
          remediation: 'Inspect the tool and prepare a new build.',
          remediationId: 'editorInspectTheToolAndPrepareANewBuild',
          rawDetails:
              'expectedVersion=${plan.tool.version}; '
              'actualVersion=${actual?.version}; '
              'expectedExecutable=${plan.tool.executablePath}; '
              'actualExecutable=${actual?.executablePath}; '
              'changedFiles=${changedFiles.join(',')}',
        ),
        diagnostics: inspected.diagnostics,
        exitCode: processExitCode,
      );
    }
    return inspected;
  }

  Future<MapFileFingerprint> _fingerprint({
    required String path,
    required String code,
    required String message,
    int? processExitCode,
  }) async {
    try {
      return await fingerprintGateway.fingerprint(path);
    } on Object catch (error, stackTrace) {
      throw _EudBuildFailure(
        _diagnostic(
          code: code,
          message: message,
          filePath: path,
          remediation: 'Check that the file is readable and is not changing.',
          remediationId: 'editorCheckThatTheFileIsReadableAndIsNot',
          rawDetails: '$error\n$stackTrace',
        ),
        exitCode: processExitCode,
      );
    }
  }

  Future<void> _verifyDestinationUnchanged({
    required EudBuildPlan plan,
    required bool existedAtStart,
    required MapFileFingerprint? fingerprintAtStart,
  }) async {
    final existsBeforePromotion = await buildFileGateway.destinationExists(
      plan.configuration.outputMapPath,
    );
    if (existedAtStart) {
      if (!existsBeforePromotion) {
        throw _destinationChanged(
          plan.configuration.outputMapPath,
          'The existing output disappeared.',
        );
      }
      final fingerprintBeforePromotion = await _fingerprint(
        path: plan.configuration.outputMapPath,
        code: EudBuildPipelineDiagnosticCodes.destinationFingerprintFailed,
        message: 'The existing EUD output could not be rechecked.',
        processExitCode: 0,
      );
      if (fingerprintBeforePromotion != fingerprintAtStart) {
        throw _destinationChanged(
          plan.configuration.outputMapPath,
          'start=$fingerprintAtStart; '
          'beforePromotion=$fingerprintBeforePromotion',
        );
      }
    } else if (existsBeforePromotion) {
      throw _destinationChanged(
        plan.configuration.outputMapPath,
        'A new output appeared after the build started.',
      );
    }
  }

  _EudBuildFailure _destinationChanged(String path, String rawDetails) {
    return _EudBuildFailure(
      _diagnostic(
        code: EudBuildPipelineDiagnosticCodes.destinationChanged,
        message:
            'The EUD output changed while the map was being built, so the '
            'temporary output was not promoted.',
        messageId: 'editorTheEUDOutputChangedWhileTheMapWasBeing',
        filePath: path,
        remediation: 'Review the other program using the output and rebuild.',
        remediationId: 'editorReviewTheOtherProgramUsingTheOutputAndRebuild',
        rawDetails: rawDetails,
      ),
      exitCode: 0,
    );
  }

  EditorDiagnostic _diagnostic({
    required String code,
    required String message,
    required String remediation,
    String? filePath,
    String? rawDetails,
    String? messageId,
    List<String> messageArguments = const [],
    String? remediationId,
    List<String> remediationArguments = const [],
  }) {
    return EditorDiagnostic(
      code: code,
      message: message,
      messageId: messageId,
      messageArguments: messageArguments,
      severity: DiagnosticSeverity.error,
      stage: DiagnosticStage.compile,
      filePath: filePath,
      remediation: remediation,
      remediationId: remediationId,
      remediationArguments: remediationArguments,
      rawDetails: rawDetails,
    );
  }
}

final class _EudBuildFailure implements Exception {
  _EudBuildFailure(
    this.diagnostic, {
    Iterable<EditorDiagnostic> diagnostics = const [],
    this.exitCode,
  }) : diagnostics = List.unmodifiable(diagnostics);

  final EditorDiagnostic diagnostic;
  final List<EditorDiagnostic> diagnostics;
  final int? exitCode;
}
