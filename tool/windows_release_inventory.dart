import 'dart:convert';
import 'dart:io';
import 'package:starcraft_map_editor/infrastructure/compiler/bundled_eud_tool.dart';
import 'check_windows_notices.dart' as notices;

final requiredPaths = <String>{
  'starcraft_map_editor.exe',
  'flutter_windows.dll',
  'map_archive_helper.exe',
  'starcraft_data_helper.exe',
  'eud_source_translate_helper.exe',
  'data/app.so',
  'data/icudtl.dat',
  for (final file in [
    'AssetManifest.bin',
    'FontManifest.json',
    'NativeAssetsManifest.json',
    'NOTICES.Z',
    'fonts/MaterialIcons-Regular.otf',
    'packages/cupertino_icons/assets/CupertinoIcons.ttf',
    'shaders/ink_sparkle.frag',
    'shaders/stretch_effect.frag',
  ])
    'data/flutter_assets/$file',
  ...notices.noticeFiles,
  for (final path in BundledEudTool.manifest.files.keys)
    'tools/euddraft/${BundledEudTool.packageDirectory}/$path',
};

Future<void> verifyInventory(Directory root, {Set<String>? expected}) async {
  final missing = (expected ?? requiredPaths).toSet();
  const prefix = 'tools/euddraft/${BundledEudTool.packageDirectory}/';
  await for (final entity in root.list(recursive: true, followLinks: false)) {
    if (entity is Directory) continue;
    final path = entity.absolute.path
        .substring(root.absolute.path.length + 1)
        .replaceAll('\\', '/');
    final emptyAllowed =
        path.startsWith(prefix) &&
        BundledEudTool.manifest.files[path.substring(prefix.length)]?.size == 0;
    if (entity is! File || (!emptyAllowed && await entity.length() == 0)) {
      throw FormatException('Invalid entry: $path');
    }
    if (path == 'native_assets.json') {
      final data = jsonDecode(await entity.readAsString());
      if (data is Map &&
          data.length == 2 &&
          jsonEncode(data['format-version']) == '[1,0,0]' &&
          jsonEncode(data['native-assets']) == '{}') {
        continue;
      }
    }
    if (!missing.remove(path)) {
      throw FormatException('Unexpected release file: $path');
    }
  }
  if (missing.isNotEmpty) {
    throw FormatException('Missing release files: $missing');
  }
}

Future<void> main(List<String> args) async {
  final root = Directory(args.single);
  await verifyInventory(root);
  await notices.main(args);
  stdout.writeln('Windows inventory verified.');
}
