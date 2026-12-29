import 'package:flutter_test/flutter_test.dart';
import '../../tool/summarize_release_map_profile.dart';

void main() {
  test('groups fresh processes and uses nearest rank for pooled drag p95', () {
    final runs = [
      for (final entry in dimensions.entries)
        for (var i = 1; i <= 3; i++)
          <String, dynamic>{
            'case': entry.key,
            'sizes': entry.value,
            'os': 'os',
            'dart': 'dart',
            'window': [800, 600],
            'zoom': 1.5625,
            for (final key in [
              'openUs',
              'saveUs',
              'startRss',
              'loadedRss',
              'endRss',
              'peakRss',
            ])
              key: i,
            for (final key in ['dragUs', 'paintUs'])
              key: List.generate(60, (j) => j + 1),
          },
    ];
    final data = summarize(runs);
    final small = data['small'] as Map;
    expect(small['openUs']['p50'], 2);
    expect(small['dragUs']['p95'], 57);
    expect(small['dragUs']['count'], 180);
    expect(() => summarize(runs.sublist(1)), throwsFormatException);
    runs.first['zoom'] = 1;
    expect(() => summarize(runs), throwsFormatException);
    runs.first['zoom'] = 1.5625;
    runs.first['dragUs'] = [1];
    expect(() => summarize(runs), throwsFormatException);
  });
}
