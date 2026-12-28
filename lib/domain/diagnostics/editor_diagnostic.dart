enum DiagnosticSeverity { info, warning, error, fatal }

enum DiagnosticStage {
  application,
  archive,
  parse,
  validate,
  edit,
  save,
  compile,
  launch,
}

class EditorDiagnostic {
  const EditorDiagnostic({
    required this.code,
    required this.message,
    required this.severity,
    required this.stage,
    this.messageId,
    this.messageArguments = const [],
    this.remediationId,
    this.remediationArguments = const [],
    this.filePath,
    this.sectionName,
    this.playerSlot,
    this.mapPixel,
    this.byteOffset,
    this.sourceLine,
    this.sourceColumn,
    this.remediation,
    this.rawDetails,
  });

  final String code;
  final String message;

  /// Presentation message keys. Original English text and raw details remain intact.
  final String? messageId;
  final List<String> messageArguments;
  final String? remediationId;
  final List<String> remediationArguments;
  final DiagnosticSeverity severity;
  final DiagnosticStage stage;
  final String? filePath;
  final String? sectionName;

  /// Zero-based playable slot when the diagnostic targets player settings.
  final int? playerSlot;
  final ({int x, int y})? mapPixel;
  final int? byteOffset;
  final int? sourceLine;
  final int? sourceColumn;
  final String? remediation;
  final String? rawDetails;

  bool get blocksOperation =>
      severity == DiagnosticSeverity.error ||
      severity == DiagnosticSeverity.fatal;
}
