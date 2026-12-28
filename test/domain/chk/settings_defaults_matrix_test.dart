import 'package:flutter_test/flutter_test.dart';
import 'package:starcraft_map_editor/domain/chk/chk.dart';
import 'package:starcraft_map_editor/domain/chk/typed/chk_unit_settings_editor.dart';
import 'package:starcraft_map_editor/domain/chk/typed/chk_upgrade_settings_editor.dart';
import 'package:starcraft_map_editor/domain/chk/typed/chk_tech_settings_editor.dart';

void main() {
  for (final expanded in [false, true]) {
    for (final kind in ['unit', 'upgrade', 'tech']) {
      final (name, size, player, length) = switch (kind) {
        'unit' =>
          expanded
              ? ('UNIx', 4168, 'PUNI', 5700)
              : ('UNIS', 4048, 'PUNI', 5700),
        'upgrade' =>
          expanded ? ('UPGx', 794, 'PUPx', 2318) : ('UPGS', 598, 'UPGR', 1748),
        _ =>
          expanded ? ('TECx', 396, 'PTEx', 1672) : ('TECS', 216, 'PTEC', 912),
      };
      RawChkSection section(String id, List<int> bytes) => RawChkSection(
        nameBytes: id.codeUnits,
        declaredLength: bytes.length,
        payload: bytes,
        sourceOffset: 0,
      );
      Map<int, RawChkSection> edit(RawChkDocument doc, int flag) =>
          switch (kind) {
            'unit' => const ChkUnitSettingsEditor().edit(
              doc,
              values: {(0, ChkUnitSettingField.useDefault): flag},
            ),
            'upgrade' => const ChkUpgradeSettingsEditor().edit(doc, {
              (0, null, ChkUpgradeField.useDefault): flag,
            }),
            _ => const ChkTechSettingsEditor().edit(doc, {
              (0, null, ChkTechField.useDefault): flag,
            }),
          };
      for (final shape in ['valid', 'missing', 'duplicate', 'short', 'long']) {
        test('$name defaults preserve $player ($shape)', () {
          final data = List.filled(
            size +
                (shape == 'short'
                    ? -1
                    : shape == 'long'
                    ? 1
                    : 0),
            0,
          )..[0] = 1;
          final doc = RawChkDocument(
            sourceLength: 0,
            sections: [
              section('VER ', [expanded ? 206 : 63, 0]),
              if (shape != 'missing') section(name, data),
              if (shape == 'duplicate') section(name, data),
              section(player, List.generate(length, (i) => i % 2)),
            ],
          );
          final before = const RawChkEncoder().encode(doc);
          if (shape == 'valid') {
            final custom = edit(doc, 0);
            expect(custom.keys, [1]);
            expect(custom[1]!.payload, [0, ...data.skip(1)]);
            final changed = doc.replaceSection(1, custom[1]!);
            final reset = edit(changed, 1);
            expect(reset.keys, [1]);
            expect(
              const RawChkEncoder().encode(
                changed.replaceSection(1, reset[1]!),
              ),
              before,
            );
          } else {
            expect(() => edit(doc, 0), throwsStateError);
          }
          expect(const RawChkEncoder().encode(doc), before);
        });
      }
    }
  }
}
