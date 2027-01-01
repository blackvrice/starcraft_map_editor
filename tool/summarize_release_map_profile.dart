import 'dart:convert';
import 'dart:io';

const dimensions = {
  'small': [32],
  'large': [256],
  'multi': [32, 256, 32, 256],
};

Map<String, Object> summarize(List<Map<String, dynamic>> runs) {
  final name = runs.isEmpty ? null : runs.first['case'];
  final dense = const {'dense', 'clustered', 'varied'}.contains(name);
  final cases = dense
      ? {
          name as String: [256],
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

Map<String, Object> compareDensity(
  Map<String, List<Map<String, dynamic>>> groups,
) {
  final summaries = <String, Map<String, Object>>{};
  for (final name in ['dense', 'clustered', 'varied']) {
    final runs = groups[name];
    if (runs == null ||
        runs.length != groups['dense']?.length ||
        runs.any((r) => r['case'] != name)) {
      throw FormatException('Unbalanced $name');
    }
    final result = summarize(runs);
    final baseline = summaries['dense'] ?? result;
    for (final key in [
      'os',
      'dart',
      'window',
      'zoom',
      'build',
      'points',
      'sprites',
      'spriteStatus',
      'tileStatus',
      'textureTiles',
    ]) {
      if (jsonEncode(result[key]) != jsonEncode(baseline[key])) {
        throw FormatException('Different $key for $name');
      }
    }
    if (result['points'] != 4098 ||
        result['fallback'] != 0 ||
        result['markers'] != 0 ||
        result['tiles'] != (name == 'varied' ? 128 : 16) ||
        result['culled'] is! int ||
        (result['culled'] as int) < 0 ||
        (result['textureObjects'] as int) + (result['culled'] as int) != 4098 ||
        (name == 'clustered' &&
            (result['textureObjects'] as int) <=
                (baseline['textureObjects'] as int)) ||
        (name == 'varied' &&
            result['textureObjects'] != baseline['textureObjects'])) {
      throw FormatException('Unexpected draw coverage: $name');
    }
    summaries[name] = result;
  }
  return summaries;
}

List<Map<String, dynamic>> readRuns(String path) {
  final reports = Directory(path)
      .listSync(followLinks: false)
      .whereType<File>()
      .where((file) => file.path.endsWith('.json'));
  return [
    for (final file in reports)
      jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
  ];
}

void main(List<String> args) {
  final data = args.length == 2 && args.first == '--compare'
      ? compareDensity({
          for (final name in ['dense', 'clustered', 'varied'])
            name: readRuns('${args.last}/$name'),
        })
      : summarize(readRuns(args.single));
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(data));
}
