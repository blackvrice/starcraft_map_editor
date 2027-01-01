import 'dart:typed_data';
import 'package:starcraft_map_editor/domain/chk/chk.dart';
import 'package:starcraft_map_editor/domain/chk/new_map_factory.dart';

/// Render stress fixture, not a playable map. Contains numeric CHK data only.
RawChkDocument denseMapFixture({bool clustered = false, bool varied = false}) {
  const types = [0, 1, 2, 7, 8, 9, 11, 12, 32, 34, 37, 38, 41, 43, 64, 65];
  final seed = const NewMapFactory().create(
    NewMapOptions(
      width: 256,
      height: 256,
      humanPlayers: 2,
      rawTileValue: 32,
      title: 'M8 dense',
      description: 'Render stress',
    ),
  );
  final units = ByteData(4096 * 36);
  final spacing = clustered ? 64 : 128;
  final first = (8192 - 63 * spacing) ~/ 2;
  for (var i = 0; i < 4096; i++) {
    final p = i * 36;
    units
      ..setUint32(p, i + 100, Endian.little)
      ..setUint16(p + 4, first + i % 64 * spacing, Endian.little)
      ..setUint16(p + 6, first + i ~/ 64 * spacing, Endian.little)
      ..setUint16(p + 8, types[i % types.length], Endian.little)
      ..setUint8(p + 16, i % 2)
      ..setUint8(p + 17, 100)
      ..setUint8(p + 18, 100)
      ..setUint8(p + 19, 100);
  }
  final tiles = ByteData(256 * 256 * 2);
  for (var i = 0; i < 65536; i++) {
    tiles.setUint16(
      i * 2,
      32 + (i + i ~/ 256) % (varied ? 128 : 16),
      Endian.little,
    );
  }
  return RawChkDocument(
    sourceLength: seed.sourceLength,
    sections: [
      for (final s in seed.sections)
        switch (s.name) {
          'UNIT' => s.withPayload([
            ...s.payload,
            ...units.buffer.asUint8List(),
          ]),
          'MTXM' || 'TILE' => s.withPayload(tiles.buffer.asUint8List()),
          _ => s,
        },
    ],
  );
}
