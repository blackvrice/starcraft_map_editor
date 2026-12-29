import '../eud/eud_build_controller.dart';
import '../ports/eud_compiler_models.dart';
import 'map_test_artifact.dart';
import 'save_map_controller.dart';
import 'acceptance_record.dart';

/// Runs the existing save/build command and accepts only this attempt's output.
final class TestMapController {
  TestMapController(this.saves, this.builds);
  final SaveMapController saves;
  final EudBuildController builds;

  Future<
    ({
      MapTestArtifact artifact,
      MapOutputStatus status,
      Future<bool> Function() openFolder,
      Future<String?> Function(Observation) record,
    })?
  >
  run(
    MapArtifactKind kind, {
    required Future<void> Function() dispatch,
    required bool Function() active,
  }) async {
    if (!active() || saves.isSaving || builds.state.isActive) return null;
    final previousSave = saves.state;
    final previousBuild = builds.state;
    final previousSession = saves.openMapController.state.session;
    await dispatch();
    if (!active()) return null;
    final session = saves.openMapController.state.session;
    final save = saves.state;
    final build = builds.state;
    final isEud = kind == MapArtifactKind.eud;
    final artifact = isEud ? build.events.lastOrNull?.artifact : save.artifact;
    if (artifact == null || artifact.kind != kind) return null;
    if (isEud) {
      if (identical(previousBuild, build) ||
          build.status != EudBuildStatus.succeeded ||
          build.events.last.kind != EudBuildEventKind.succeeded ||
          build.plan?.buildId != artifact.build?.id ||
          build.plan?.configuration.outputMapPath != artifact.path ||
          !identical(previousBuild.plan, build.plan)) {
        return null;
      }
    } else if (identical(previousSave, save) ||
        save.status != SaveMapStatus.saved) {
      return null;
    }
    bool current() {
      if (!active() ||
          session == null ||
          session.isDirty ||
          !identical(saves.openMapController.state.session, session)) {
        return false;
      }
      if (isEud) {
        return identical(session, previousSession) &&
            identical(builds.state, build) &&
            (build.plan?.contextIsCurrent?.call() ?? false);
      }
      return identical(saves.state, save) &&
          session.sourcePath == artifact.path &&
          session.sourceFingerprint == artifact.fingerprint;
    }

    final status = await artifact.checkForTest(
      saves.fingerprintGateway,
      isCurrent: current,
    );
    Future<bool> verified() async =>
        status == MapOutputStatus.matches &&
        await artifact.checkForTest(
              saves.fingerprintGateway,
              isCurrent: current,
            ) ==
            MapOutputStatus.matches &&
        current();

    Future<String?> record(Observation observation) async {
      final store = saves.observations;
      if (store == null || !await verified()) return null;
      return store.append(artifact, observation);
    }

    Future<bool> openFolder() async {
      final open = saves.openOutputFolder;
      if (open == null || !await verified()) return false;
      try {
        return await open(artifact.path);
      } on Exception {
        return false;
      }
    }

    return (
      artifact: artifact,
      status: status,
      openFolder: openFolder,
      record: record,
    );
  }
}
