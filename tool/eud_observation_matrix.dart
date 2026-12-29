import 'dart:convert';
import 'dart:io';
import 'package:starcraft_map_editor/domain/eud/eud_field_manifest.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_acceptance_store.dart';
import 'package:starcraft_map_editor/application/documents/acceptance_record.dart';

/// A list of observations is never a compatibility verdict.
Future<Map<String, Object>> matrix(Directory root) async {
  final fields = {
    for (final field in EudFieldManifest.fields) field.key: field,
  };
  final rows = {
    for (final key in fields.keys)
      key: {
        for (final phase in ['init', 'runtime'])
          for (final mode in ['sp', 'mp'])
            '$phase/$mode': <Map<String, Object?>>[],
      },
  };
  var skipped = 0;
  if (await root.exists()) {
    await for (final folder in root.list(followLinks: false)) {
      if (folder is! Directory) continue;
      final file = File('${folder.path}/record.json');
      if (await FileSystemEntity.type(file.path, followLinks: false) !=
          FileSystemEntityType.file) {
        continue;
      }
      try {
        if (await file.length() > 262144) throw const FormatException();
        final data = jsonDecode(await file.readAsString());
        if (data is! Map<String, dynamic> || data['schema'] != 1) {
          throw const FormatException();
        }
        if (data['kind'] == 'ordinary') continue;
        if (data['kind'] != 'eud' ||
            [
              'scenario',
              'environment',
              'expected',
              'observed',
              'evidence',
              'result',
              'sha256',
              'toolVersion',
              'recordedUtc',
            ].any(
              (k) => data[k] is! String || (data[k] as String).trim().isEmpty,
            ) ||
            !RegExp(r'^[0-9a-f]{64}$').hasMatch(data['sha256']) ||
            !ObservationResult.values.any((r) => r.name == data['result'])) {
          throw const FormatException();
        }
        final parts = (data['scenario'] as String).split('/');
        if (parts.length != 5) throw const FormatException();
        final [key, target, phase, mode, variant] = parts;
        final field = fields[key];
        final id = int.tryParse(target);
        final bucket = rows[key]?['$phase/$mode'];
        if (field == null ||
            id == null ||
            id < 0 ||
            id >= field.targetCount ||
            bucket == null ||
            variant.trim().isEmpty ||
            (const ['unit.hasShield', 'unit.maxShield'].contains(key) &&
                !const [
                  'placed',
                  'created',
                  'morphed',
                  'recovered',
                ].contains(variant))) {
          throw const FormatException();
        }
        bucket.add({
          'target': id,
          'variant': variant,
          for (final k in [
            'sha256',
            'toolVersion',
            'environment',
            'result',
            'recordedUtc',
            'expected',
            'observed',
            'evidence',
          ])
            k: data[k],
        });
      } on FormatException {
        skipped++;
      } on FileSystemException {
        skipped++;
      }
    }
  }
  return {'skipped': skipped, 'fields': rows};
}

Future<void> main(List<String> args) async {
  if (args.length > 1) {
    throw ArgumentError('Expected at most one observation directory');
  }
  final root = args.isEmpty
      ? LocalAcceptanceStore.forCurrentUser().directory
      : Directory(args.single);
  final report = await matrix(root);
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(report));
}
