import '../ports/eud_tool_inspector.dart';
import '../ports/map_file_fingerprint_gateway.dart';

enum MapArtifactKind { ordinary, eud }

enum MapOutputStatus { matches, replaced, unavailable, stale }

/// Evidence from a completed promotion. File identity alone does not establish
/// whether unsaved edits exist or whether the map has been observed in game.
final class MapTestArtifact {
  MapTestArtifact.ordinary({
    required this.path,
    required this.fingerprint,
    required this.createdAtUtc,
  }) : kind = MapArtifactKind.ordinary,
       build = null;

  MapTestArtifact.eud({
    required this.path,
    required this.fingerprint,
    required this.createdAtUtc,
    required String buildId,
    required EudToolVersion toolVersion,
    required MapFileFingerprint base,
    required MapFileFingerprint? entry,
    required Future<bool> Function() inputsCurrent,
  }) : kind = MapArtifactKind.eud,
       build = (
         inputsCurrent: inputsCurrent,
         id: buildId,
         toolVersion: toolVersion,
         base: base,
         entry: entry,
       );

  final MapArtifactKind kind;

  Future<MapOutputStatus> checkForTest(
    MapFileFingerprintGateway files, {
    required bool Function() isCurrent,
  }) async {
    if (!isCurrent()) return MapOutputStatus.stale;
    try {
      final inputsCurrent = build?.inputsCurrent;
      if (inputsCurrent != null && !await inputsCurrent()) {
        return MapOutputStatus.stale;
      }
    } on Exception {
      return MapOutputStatus.unavailable;
    }
    return checkOutput(files, isCurrent: isCurrent);
  }

  final String path;
  final DateTime createdAtUtc;
  final MapFileFingerprint fingerprint;
  final ({
    String id,
    Future<bool> Function() inputsCurrent,
    EudToolVersion toolVersion,
    MapFileFingerprint base,
    MapFileFingerprint? entry,
  })?
  build;

  /// The owner supplies its live document/build check. Recheck after the
  /// asynchronous read so switching tabs or editing cannot approve a stale map.
  Future<MapOutputStatus> checkOutput(
    MapFileFingerprintGateway files, {
    required bool Function() isCurrent,
  }) async {
    if (!isCurrent()) return MapOutputStatus.stale;
    late final MapFileFingerprint current;
    try {
      current = await files.fingerprint(path);
    } on MapFileChangedDuringFingerprintingException {
      return MapOutputStatus.replaced;
    } on Exception {
      return MapOutputStatus.unavailable;
    }
    if (!isCurrent()) return MapOutputStatus.stale;
    return current == fingerprint
        ? MapOutputStatus.matches
        : MapOutputStatus.replaced;
  }
}
