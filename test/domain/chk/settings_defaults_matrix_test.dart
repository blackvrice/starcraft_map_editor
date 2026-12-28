import 'package:flutter_test/flutter_test.dart';
import 'package:starcraft_map_editor/domain/chk/chk.dart';
import 'package:starcraft_map_editor/domain/chk/typed/chk_player_colors.dart';
import 'package:starcraft_map_editor/domain/chk/typed/chk_unit_availability_editor.dart';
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
      if (expanded) {
        test('CRGB 205 to 206 preserves $player and $name edits', () {
          final doc = RawChkDocument(
            sourceLength: 0,
            sections: [
              section('VER ', [205, 0]),
              section('COLR', List.generate(8, (i) => i)),
              section(name, List.filled(size, 0)),
              section(player, List.generate(length, (i) => i % 2)),
              section('ZZZZ', [255, 0, 17]),
            ],
          );
          final original = const RawChkEncoder().encode(doc);
          final colors = ChkPlayerColors.edit(doc, {
            7: const ChkPlayerColor(2, 17, 34, 51),
          });
          expect(colors.sections.first.payload, [206, 0]);
          expect(colors.sections.last.name, 'CRGB');
          expect(ChkPlayerColors.read(colors).last.argb, 0xff112233);
          for (var i = 1; i < doc.sections.length; i++) {
            expect(colors.sections[i].payload, doc.sections[i].payload);
          }
          expect(edit(colors, 1).keys, [2]);
          expect(const RawChkEncoder().encode(doc), original);
        });
      }
      final count = kind == 'unit' ? 228 : length ~/ 38;
      Map<int, RawChkSection> inherit(RawChkDocument doc, int flag) =>
          switch (kind) {
            'unit' => const ChkUnitAvailabilityEditor().edit(doc, {
              (7, 227, ChkUnitAvailabilityField.inherit): flag,
            }),
            'upgrade' => const ChkUpgradeSettingsEditor().edit(doc, {
              (count - 1, 7, ChkUpgradeField.inherit): flag,
            }),
            _ => const ChkTechSettingsEditor().edit(doc, {
              (count - 1, 7, ChkTechField.inherit): flag,
            }),
          };
      for (final shape in ['valid', 'missing', 'duplicate', 'short', 'long']) {
        final delta = shape == 'short'
            ? -1
            : shape == 'long'
            ? 1
            : 0;
        test('$player P8 inheritance preserves $name ($shape)', () {
          final bytes = List.filled(length + delta, 0);
          final doc = RawChkDocument(
            sourceLength: 0,
            sections: [
              section('VER ', [expanded ? 206 : 63, 0]),
              section(name, List.filled(size, 0)),
              if (shape != 'missing') section(player, bytes),
              if (shape == 'duplicate') section(player, bytes),
              section('ZZZZ', [255, 1, 0]),
            ],
          );
          final before = const RawChkEncoder().encode(doc);
          if (shape == 'valid') {
            final set = inherit(doc, 1);
            expect(set.keys, [2]);
            final lastP8 = (kind == 'unit' ? 21 : 34) * count - 1;
            expect(set[2]!.payload, bytes.toList()..[lastP8] = 1);
            final changed = doc.replaceSection(2, set[2]!);
            expect(inherit(changed, 1), isEmpty);
            final reset = inherit(changed, 0);
            expect(reset.keys, [2]);
            expect(
              const RawChkEncoder().encode(
                changed.replaceSection(2, reset[2]!),
              ),
              before,
            );
          } else {
            expect(() => inherit(doc, 1), throwsStateError);
          }
          expect(const RawChkEncoder().encode(doc), before);
        });
        test('$name defaults preserve $player ($shape)', () {
          final data = List.filled(size + delta, 0)..[0] = 1;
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
