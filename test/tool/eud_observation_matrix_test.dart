import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:starcraft_map_editor/application/documents/acceptance_record.dart';
import 'package:starcraft_map_editor/application/documents/map_test_artifact.dart';
import 'package:starcraft_map_editor/application/ports/eud_tool_inspector.dart';
import 'package:starcraft_map_editor/application/ports/map_file_fingerprint_gateway.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_acceptance_store.dart';
import '../../tool/eud_observation_matrix.dart';

void main() {
  test(
    'keeps independent field observations and rejects ambiguous shield cases',
    () async {
      final root = await Directory.systemTemp.createTemp('matrix');
      addTearDown(() => root.delete(recursive: true));
      final store = LocalAcceptanceStore(root);
      final now = DateTime.now().toUtc();
      final fingerprint = MapFileFingerprint(
        sizeBytes: 1,
        modifiedAt: now,
        sha256Digest: 'a' * 64,
      );
      final artifact = MapTestArtifact.eud(
        path: 'private.scx',
        fingerprint: fingerprint,
        createdAtUtc: now,
        buildId: 'test',
        toolVersion: EudToolVersion.parse('0.10.2.5'),
        base: fingerprint,
        entry: null,
        inputsCurrent: () async => true,
      );
      for (final scenario in [
        'unit.maxShield/0/init/sp/placed',
        'unit.maxShield/0/init/sp/created',
        'unit.maxShield/0/init/mp/all',
        'weapon.cooldown/130/runtime/mp/shared',
        'weapon.cooldown/1/runtime/mp/shared',
      ]) {
        await store.append(
          artifact,
          Observation(
            scenario: scenario,
            environment: 'fixture',
            expected: 'expected',
            observed: 'observed',
            evidence: 'control',
            result: ObservationResult.failed,
          ),
        );
      }
      final broken = await root.createTemp('broken');
      await File('${broken.path}/record.json').writeAsString('{');
      final report = await matrix(root);
      expect(report['skipped'], 3);
      final fields = report['fields'] as Map;
      expect(fields.length, 61);
      expect(fields['unit.maxShield']['init/sp'], hasLength(2));
      expect(fields['unit.maxShield']['init/mp'], isEmpty);
      expect(
        fields['weapon.cooldown']['runtime/mp'].single['result'],
        'failed',
      );
      expect(
        fields['weapon.cooldown']['runtime/mp'].single['toolVersion'],
        '0.10.2.5',
      );
      expect(report.toString(), isNot(contains('private.scx')));
    },
  );
}
