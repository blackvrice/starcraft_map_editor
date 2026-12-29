import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starcraft_map_editor/application/documents/acceptance_record.dart';
import 'package:starcraft_map_editor/presentation/shell/observation_dialog.dart';

void main() {
  testWidgets(
    'requires explicit result, retains failed submission and shows local path',
    (tester) async {
      final submitted = <Observation>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ObservationDialog(
              record: (value) async {
                submitted.add(value);
                if (submitted.length == 1) throw Exception('storage');
                return 'record.json';
              },
            ),
          ),
        ),
      );
      Future<void> save() async {
        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();
      }

      for (var i = 0; i < 5; i++) {
        await tester.enterText(find.byType(TextFormField).at(i), 'value $i');
      }
      await save();
      expect(submitted, isEmpty);
      final dropdown = find.byType(DropdownButtonFormField<ObservationResult>);
      await tester.ensureVisible(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Failed').last);
      await tester.pumpAndSettle();
      await save();
      expect(submitted.single.result, ObservationResult.failed);
      expect(find.textContaining('Could not save locally'), findsOneWidget);
      await save();
      expect(submitted.last.evidence, 'value 4');
      expect(find.text('record.json'), findsOneWidget);
    },
  );
}
