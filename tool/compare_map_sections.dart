import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:starcraft_map_editor/application/ports/map_archive_gateway.dart';
import 'package:starcraft_map_editor/domain/chk/chk.dart';
import 'package:starcraft_map_editor/infrastructure/archive/process_map_archive_gateway.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_map_file_fingerprint_gateway.dart';

Map<String, Object> compareSections(RawChkDocument a, RawChkDocument b) {
  final left = a.sections, right = b.sections;
  Map<String, List<RawChkSection>> group(Iterable<RawChkSection> sections) {
    final groups = <String, List<RawChkSection>>{};
    for (final section in sections) {
      (groups[section.name] ??= []).add(section);
    }
    return groups;
  }

  final first = group(left), second = group(right);
  final changes = <Object>[];
  final dim = left.where((s) => s.name == 'DIM ').toList();
  final width = dim.length == 1 && dim.single.payload.length == 4
      ? ByteData.sublistView(dim.single.payload).getUint16(0, Endian.little)
      : 0;
  for (final name in {
    ...left.map((s) => s.name),
    ...right.map((s) => s.name),
  }) {
    final x = first[name] ?? const <RawChkSection>[];
    final y = second[name] ?? const <RawChkSection>[];
    for (var i = 0; i < x.length || i < y.length; i++) {
      final p = i < x.length ? x[i].payload : null,
          q = i < y.length ? y[i].payload : null;
      final oldHash = p == null ? null : sha256.convert(p).toString();
      final newHash = q == null ? null : sha256.convert(q).toString();
      if (oldHash == newHash) continue;
      final stride = const {
        'MTXM': 2,
        'TILE': 2,
        'DD2 ': 8,
        'THG2': 10,
        'UNIT': 36,
        'MRGN': 20,
        'TRIG': 2400,
      }[name];
      final samples = <Object>[];
      var count = 0;
      if (stride != null && p != null && q != null) {
        for (var j = 0; j < p.length && j < q.length; j += stride) {
          for (var k = j; k < j + stride && k < p.length && k < q.length; k++) {
            if (p[k] == q[k]) continue;
            count++;
            final index = j ~/ stride;
            if (samples.length < 32) {
              samples.add({
                'index': index,
                if (stride == 2 &&
                    width > 0 &&
                    j + 1 < p.length &&
                    j + 1 < q.length) ...{
                  'leftXY': [index % width, index ~/ width],
                  'before': p[j] + 256 * p[j + 1],
                  'after': q[j] + 256 * q[j + 1],
                },
              });
            }
            break;
          }
        }
      }
      changes.add({
        'section': name,
        'occurrence': i,
        'beforeBytes': p?.length,
        'afterBytes': q?.length,
        'beforeSHA256': oldHash,
        'afterSHA256': newHash,
        if (stride != null && p != null && q != null) ...{
          'changedCommonRecords': count,
          'samples': samples,
        },
      });
    }
  }
  return {
    'sectionSequenceChanged':
        jsonEncode(left.map((s) => s.name).toList()) !=
        jsonEncode(right.map((s) => s.name).toList()),
    'changes': changes,
  };
}

Future<void> main(List<String> args) async {
  final helper = Platform.environment['MAP_ARCHIVE_HELPER_PATH'];
  if (args.length != 2 || helper == null) {
    stderr.writeln('Set MAP_ARCHIVE_HELPER_PATH and pass two map paths.');
    exitCode = 64;
    return;
  }
  final gateway = ProcessMapArchiveGateway(helperExecutablePath: helper);
  final fingerprints = LocalMapFileFingerprintGateway();
  final hashes = <String>[];
  final docs = <RawChkDocument>[];
  for (final path in args) {
    final source = File(path).absolute.path;
    final before = await fingerprints.fingerprint(source);
    final result = await gateway.open(
      MapArchiveOpenRequest(
        operationId: 'compare-${docs.length}',
        sourcePath: source,
        timeout: const Duration(seconds: 30),
      ),
    );
    if (result.extractedMap == null ||
        before != await fingerprints.fingerprint(source)) {
      throw StateError('Unreadable or changed input ${docs.length}');
    }
    final parsed = const RawChkParser().parse(
      result.extractedMap!.scenarioChkBytes,
    );
    if (!parsed.isSuccess) {
      throw FormatException('Invalid CHK input ${docs.length}');
    }
    hashes.add(before.sha256Digest);
    docs.add(parsed.document!);
  }
  stdout.writeln(
    const JsonEncoder.withIndent('  ').convert({
      'archiveSHA256': hashes,
      ...compareSections(docs.first, docs.last),
    }),
  );
}
