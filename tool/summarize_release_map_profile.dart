import 'dart:convert';
import 'dart:io';

const dimensions = {
  'small': [32],
  'large': [256],
  'multi': [32, 256, 32, 256],
};

Map<String, Object> summarize(List<Map<String, dynamic>> runs) {
  final dense = runs.isNotEmpty && runs.first['case'] == 'dense';
  final cases = dense
      ? const {
          'dense': [256],
        }
      : dimensions;
  final shared = [
    'os',
    'dart',
    'window',
    'zoom',
    if (dense) ...[
      'build',
      'points',
      'tiles',
      'sprites',
      'tileStatus',
      'spriteStatus',
      'textureTiles',
      'textureObjects',
      'markers',
      'culled',
      'fallback',
    ],
  ];
  if (runs.length < 3 * cases.length || runs.length % cases.length != 0) {
    throw const FormatException('Unbalanced runs');
  }
  final groups = {
    for (final name in cases.keys) name: <Map<String, dynamic>>[],
  };
  for (final run in runs) {
    final group = groups[run['case']];
    if (group == null ||
        run.containsKey('error') ||
        jsonEncode(run['sizes']) != jsonEncode(cases[run['case']]) ||
        (dense &&
            ([
                  'tiles',
                  'sprites',
                  'textureTiles',
                  'textureObjects',
                ].any((k) => run[k] is! int || run[k] <= 0) ||
                run['points'] is! int ||
                run['points'] < 4096)) ||
        shared.any(
          (key) =>
              run[key] == null ||
              jsonEncode(run[key]) != jsonEncode(runs.first[key]),
        )) {
      throw const FormatException('Incompatible measurements');
    }
    group.add(run);
  }
  int percentile(List<int> samples, int p) {
    samples.sort();
    return samples[(samples.length * p / 100).ceil() - 1];
  }

  Map<String, int> describe(List<int> samples) => {
    'count': samples.length,
    'p50': percentile(samples, 50),
    'p95': percentile(samples, 95),
    'max': samples.last,
  };
  Map<String, Object> results(List<Map<String, dynamic>> group) {
    if (group.length != runs.length ~/ cases.length) {
      throw const FormatException('Missing case');
    }
    final metrics = <String, Object>{};
    for (final key in [
      'openUs',
      if (dense) ...['inspectUs', 'tileUs', 'spriteUs'],
      'saveUs',
      'dragUs',
      'paintUs',
      'startRss',
      'loadedRss',
      'endRss',
      'peakRss',
    ]) {
      final times = <int>[];
      for (final run in group) {
        final batch = key == 'dragUs' || key == 'paintUs';
        final list = batch ? run[key] : [run[key]];
        if (list is! List ||
            list.length != (batch ? 60 : 1) ||
            list.any((n) => n is! int || n <= 0)) {
          throw FormatException('Invalid $key');
        }
        times.addAll(list.cast<int>());
      }
      metrics[key] = describe(times);
    }
    return metrics;
  }

  return {
    for (final key in shared) key: runs.first[key] as Object,
    for (final entry in groups.entries) entry.key: results(entry.value),
  };
}

void main(List<String> args) {
  final reports = Directory(args.single)
      .listSync(followLinks: false)
      .whereType<File>()
      .where((file) => file.path.endsWith('.json'));
  final data = summarize([
    for (final file in reports)
      jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
  ]);
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(data));
}
