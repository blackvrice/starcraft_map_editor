import 'dart:convert';
import 'dart:io';
import 'package:starcraft_map_editor/infrastructure/compiler/bundled_eud_tool.dart';
import 'package:starcraft_map_editor/infrastructure/compiler/local_eud_bundle_verifier.dart';

final noticeFiles = [
  'licenses/Chkdraft.txt',
  'licenses/re_highlight.txt',
  'licenses/BWAPI.txt',
  'data/licenses/THIRD_PARTY_NOTICES.md',
  'data/licenses/StarCraftDataHelper/THIRD_PARTY_NOTICES.md',
  'data/licenses/StarCraftMapEditor/LICENSE',
  'data/licenses/nlohmann-json/LICENSE.MIT',
  'data/licenses/StormLib/LICENSE',
  'data/licenses/CascLib/LICENSE',
  for (final name in ['aes', 'md5', 'sha1', 'zlib'])
    'data/licenses/CascLib/bundled-notices/$name.h',
];

Future<void> checkNotices(Directory root) async {
  for (final path in noticeFiles) {
    final file = File('${root.path}/$path');
    if (await FileSystemEntity.type(file.path, followLinks: false) !=
            FileSystemEntityType.file ||
        (await file.readAsString()).trim().isEmpty) {
      throw FormatException('Missing or empty notice: $path');
    }
    if (path.startsWith('licenses/') &&
        await file.readAsString() != await File('docs/$path').readAsString()) {
      throw FormatException('Notice differs from repository: $path');
    }
  }
  final compressed = File('${root.path}/data/flutter_assets/NOTICES.Z');
  final notices = utf8.decode(gzip.decode(await compressed.readAsBytes()));
  for (final package in ['flutter', 're_highlight', 'crypto']) {
    if (!LineSplitter.split(notices).contains(package)) {
      throw FormatException('Missing Flutter package notice: $package');
    }
  }
}

Future<void> main(List<String> args) async {
  final root = Directory(
    args.isEmpty ? 'build/windows/x64/runner/Release' : args.single,
  );
  await checkNotices(root);
  final bundle = Directory(
    BundledEudTool.pathForExecutable('${root.path}/starcraft_map_editor.exe'),
  );
  await const LocalEudBundleVerifier().verify(bundle, BundledEudTool.manifest);
  stdout.writeln(
    'Checked ${noticeFiles.length} notice files, Flutter NOTICES.Z and ${BundledEudTool.manifest.files.length} EUD files.',
  );
}
