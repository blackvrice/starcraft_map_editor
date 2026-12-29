import 'map_test_artifact.dart';

enum ObservationResult { passed, failed, inconclusive }

final class Observation {
  Observation({
    required String scenario,
    required String environment,
    required String expected,
    required String observed,
    required String evidence,
    required this.result,
  }) : scenario = scenario.trim(),
       environment = environment.trim(),
       expected = expected.trim(),
       observed = observed.trim(),
       evidence = evidence.trim() {
    if (this.scenario.length > 80 ||
        [
          this.scenario,
          this.environment,
          this.expected,
          this.observed,
          this.evidence,
        ].any((value) => value.isEmpty || value.length > 2048)) {
      throw ArgumentError('Invalid observation');
    }
  }
  final String scenario, environment, expected, observed, evidence;
  final ObservationResult result;
}

abstract interface class AcceptanceStore {
  Future<String> append(MapTestArtifact artifact, Observation observation);
}
