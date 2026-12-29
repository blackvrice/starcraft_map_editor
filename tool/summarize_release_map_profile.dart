import 'dart:convert';
import 'dart:io';

const dimensions = {
  'small': [32],
  'large': [256],
  'multi': [32, 256, 32, 256],
};

Map<String, Object> summarize(List<Map<String, dynamic>> runs) {
  if (runs.length < 9 || runs.length % 3 != 0) {
    throw const FormatException('Unbalanced runs');
  }
  final groups = {
    for (final name in dimensions.keys) name: <Map<String, dynamic>>[],
  };
  for (final run in runs) {
    final group = groups[run['case']];
    if (group == null ||
        run.containsKey('error') ||
        jsonEncode(run['sizes']) != jsonEncode(dimensions[run['case']]) ||
        ['os', 'dart', 'window', 'zoom'].any(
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
    if (group.length != runs.length ~/ 3) {
      throw const FormatException('Missing case');
    }
    final metrics = <String, Object>{};
    for (final key in [
      'openUs',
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
    for (final key in ['os', 'dart', 'window', 'zoom'])
      key: runs.first[key] as Object,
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
