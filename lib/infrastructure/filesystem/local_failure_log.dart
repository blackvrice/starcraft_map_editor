import 'dart:convert';
import 'dart:io';

enum FailureOrigin { framework, dispatcher }

/// Keep only a fixed category, known component and numeric source locations.
/// No exception text, user paths, arguments, function names or raw stack.
final class LocalFailureLog {
  LocalFailureLog(this.directory);
  final Directory directory;
  final _writing = <FailureOrigin>{};
  static final _frame = RegExp(
    r'^#\d+\s+[^\r\n]*?\(package:starcraft_map_editor/'
    r'(app/bootstrap\.dart|main\.dart|(?:app|application|domain|infrastructure|presentation|l10n)/(?:[a-z0-9_]+/)*[a-z0-9_]+\.dart)'
    r'(:\d{1,7}(?::\d{1,7})?)\)$',
  );

  void capture(FailureOrigin origin, Object error, StackTrace? stack) {
    if (!_writing.add(origin)) return;
    Directory? pending;
    try {
      final category = switch (error) {
        FileSystemException() => 'filesystem',
        FormatException() => 'format',
        RangeError() => 'range',
        StateError() => 'state',
        ArgumentError() => 'argument',
        TypeError() => 'type',
        _ => 'other',
      };
      final frames = <String>[];
      if (stack != null) {
        for (final line
            in const LineSplitter().convert(stack.toString()).take(64)) {
          if (line.length > 1024) continue;
          final match = _frame.firstMatch(line);
          if (match == null) continue;
          final path = match[1]!;
          final component = path == 'app/bootstrap.dart'
              ? path
              : path.split('/').first;
          frames.add('$component${match[2]}');
          if (frames.length == 8) break;
        }
      }
      final json = jsonEncode({
        'schema': 1,
        'utc': DateTime.now().toUtc().toIso8601String(),
        'origin': origin.name,
        'category': category,
        'frames': frames,
      });
      directory.createSync(recursive: true);
      if (FileSystemEntity.typeSync(directory.path, followLinks: false) !=
          FileSystemEntityType.directory) {
        return;
      }
      final destination = '${directory.path}/${origin.name}.json';
      final type = FileSystemEntity.typeSync(destination, followLinks: false);
      if (type != FileSystemEntityType.notFound &&
          type != FileSystemEntityType.file) {
        return;
      }
      pending = directory.createTempSync('pending-');
      final file = File('${pending.path}/report.tmp')
        ..writeAsStringSync(json, flush: true);
      if (file.readAsStringSync() == json) file.renameSync(destination);
    } catch (_) {
      // Reporting must not replace the original failure.
    } finally {
      _writing.remove(origin);
      if (pending != null) {
        try {
          final file = File('${pending.path}/report.tmp');
          if (file.existsSync()) file.deleteSync();
          pending.deleteSync();
        } on FileSystemException {
          // Never recursively remove unexpected files.
        }
      }
    }
  }
}
