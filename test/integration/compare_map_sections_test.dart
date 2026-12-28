import 'package:flutter_test/flutter_test.dart';
import 'package:starcraft_map_editor/domain/chk/chk.dart';
import '../../tool/compare_map_sections.dart';

void main() {
  RawChkSection section(String id, List<int> bytes) => RawChkSection(
    nameBytes: id.codeUnits,
    declaredLength: bytes.length,
    payload: bytes,
    sourceOffset: 0,
  );
  RawChkDocument doc(List<RawChkSection> parts) =>
      RawChkDocument(sourceLength: 0, sections: parts);
  final dim = section('DIM ', [2, 0, 2, 0]);
  final unknown = section('ZZZZ', [1]);
  test('section order alone does not report payload changes', () {
    expect(compareSections(doc([dim, unknown]), doc([unknown, dim])), {
      'sectionSequenceChanged': true,
      'changes': [],
    });
  });
  test(
    'tracks duplicate occurrences, missing payloads and little endian tiles',
    () {
      final result = compareSections(
        doc([
          dim,
          unknown,
          unknown,
          section('MTXM', [0, 0, 0, 0, 1, 0, 0, 0]),
        ]),
        doc([
          dim,
          unknown,
          section('MTXM', [0, 0, 0, 0, 0, 1, 0, 0]),
        ]),
      );
      final changes = (result['changes']! as List).cast<Map>();
      expect(changes, hasLength(2));
      expect(changes.first['occurrence'], 1);
      expect(changes.first['afterBytes'], isNull);
      expect(changes.last['samples'], [
        {
          'index': 2,
          'leftXY': [0, 1],
          'before': 1,
          'after': 256,
        },
      ]);
    },
  );
}
