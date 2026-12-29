import 'dart:convert';
import 'dart:io';
import '../../application/documents/acceptance_record.dart';
import '../../application/documents/map_test_artifact.dart';

final class LocalAcceptanceStore implements AcceptanceStore {
  LocalAcceptanceStore(this.directory);
  factory LocalAcceptanceStore.forCurrentUser() {
    final root = Platform.environment['LOCALAPPDATA'];
    if (!Platform.isWindows || root == null || root.isEmpty) {
      throw UnsupportedError('Windows LOCALAPPDATA is required.');
    }
    return LocalAcceptanceStore(
      Directory('$root/blackvrice/StarCraftMapEditor/observations'),
    );
  }
  final Directory directory;

  @override
  Future<String> append(
    MapTestArtifact artifact,
    Observation observation,
  ) async {
    final now = DateTime.now().toUtc();
    final json = const JsonEncoder.withIndent('  ').convert({
      'schema': 1,
      'recordedUtc': now.toIso8601String(),
      'kind': artifact.kind.name,
      'createdUtc': artifact.createdAtUtc.toIso8601String(),
      'sha256': artifact.fingerprint.sha256Digest,
      'bytes': artifact.fingerprint.sizeBytes,
      if (artifact.build case final build?) ...{
        'buildId': build.id,
        'toolVersion': build.toolVersion.toString(),
        'baseSha256': build.base.sha256Digest,
        'entrySha256': build.entry?.sha256Digest,
      },
      'scenario': observation.scenario,
      'environment': observation.environment,
      'expected': observation.expected,
      'observed': observation.observed,
      'result': observation.result.name,
      'evidence': observation.evidence,
    });
    await directory.create(recursive: true);
    if (await FileSystemEntity.type(directory.path, followLinks: false) !=
        FileSystemEntityType.directory) {
      throw const FileSystemException('Invalid observations directory');
    }
    final folder = await directory.createTemp('${now.microsecondsSinceEpoch}-');
    final temp = File('${folder.path}/record.tmp');
    try {
      await temp.writeAsString(json, flush: true);
      if (await temp.readAsString() != json) {
        throw const FileSystemException('Observation verification failed');
      }
      return (await temp.rename('${folder.path}/record.json')).path;
    } on Exception {
      try {
        if (await temp.exists()) await temp.delete();
        await folder.delete();
      } on FileSystemException {
        // Keep the original error and never recursively remove other files.
      }
      rethrow;
    }
  }
}
