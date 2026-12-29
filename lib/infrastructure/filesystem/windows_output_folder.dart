import 'dart:io';

Future<bool> openWindowsOutputFolder(String path) async {
  final windows = Platform.environment['SystemRoot'];
  final file = File(path);
  if (!Platform.isWindows ||
      windows == null ||
      !file.isAbsolute ||
      !await file.exists()) {
    return false;
  }
  await Process.start('$windows\\explorer.exe', [
    file.parent.path,
  ], mode: ProcessStartMode.detached);
  return true;
}
