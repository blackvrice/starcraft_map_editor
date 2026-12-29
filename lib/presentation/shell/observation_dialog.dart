import 'package:flutter/material.dart';
import '../../application/documents/acceptance_record.dart';
import '../localization/l10n.dart';

class ObservationDialog extends StatefulWidget {
  const ObservationDialog({super.key, required this.record});
  final Future<String?> Function(Observation) record;
  @override
  State<ObservationDialog> createState() => _ObservationDialogState();
}

class _ObservationDialogState extends State<ObservationDialog> {
  final form = GlobalKey<FormState>();
  final fields = List.filled(5, '');
  ObservationResult? result;
  bool busy = false;
  String? saved, error;

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    form.currentState!.save();
    final l = context.l10n;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      saved = await widget.record(
        Observation(
          scenario: fields[0],
          environment: fields[1],
          expected: fields[2],
          observed: fields[3],
          evidence: fields[4],
          result: result!,
        ),
      );
      if (saved == null) error = l.testMapStale;
    } on Exception {
      error = l.obError;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final labels = [
      l.obScenario,
      l.obEnvironment,
      l.obExpected,
      l.obObserved,
      l.obEvidence,
    ];
    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        title: Text(saved == null ? l.recordTest : l.obSaved),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: saved != null
                ? SelectableText(saved!)
                : Form(
                    key: form,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < labels.length; i++)
                          TextFormField(
                            enabled: !busy,
                            maxLines: i == 0 ? 1 : 3,
                            minLines: 1,
                            decoration: InputDecoration(labelText: labels[i]),
                            maxLength: i == 0 ? 80 : 2048,
                            validator: (v) =>
                                v == null ||
                                    v.trim().isEmpty ||
                                    v.length > (i == 0 ? 80 : 2048)
                                ? l.obRequired
                                : null,
                            onSaved: (v) => fields[i] = v!,
                          ),
                        DropdownButtonFormField<ObservationResult>(
                          decoration: InputDecoration(labelText: l.obResult),
                          items: [
                            for (final r in ObservationResult.values)
                              DropdownMenuItem(
                                value: r,
                                child: Text(switch (r) {
                                  ObservationResult.passed => l.obPassed,
                                  ObservationResult.failed => l.obFailed,
                                  ObservationResult.inconclusive =>
                                    l.obInconclusive,
                                }),
                              ),
                          ],
                          onChanged: busy ? null : (v) => result = v,
                          validator: (v) => v == null ? l.obRequired : null,
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        actions: [
          if (error != null)
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(context),
            child: Text(l.editorClose),
          ),
          if (saved == null)
            FilledButton(
              onPressed: busy ? null : submit,
              child: Text(l.obSave),
            ),
        ],
      ),
    );
  }
}
