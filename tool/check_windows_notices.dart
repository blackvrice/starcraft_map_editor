import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:starcraft_map_editor/infrastructure/compiler/bundled_eud_tool.dart';
import 'package:starcraft_map_editor/infrastructure/compiler/local_eud_bundle_verifier.dart';

final noticeFiles = [
  'licenses/Chkdraft.txt',
  'licenses/re_highlight.txt',
  'licenses/BWAPI.txt',
  for (final path in nativeSources.keys) 'data/licenses/$path',
];

const nativeSources = {
  'THIRD_PARTY_NOTICES.md': 'native/map_archive_helper/THIRD_PARTY_NOTICES.md',
  'StarCraftDataHelper/THIRD_PARTY_NOTICES.md':
      'native/starcraft_data_helper/THIRD_PARTY_NOTICES.md',
  'StarCraftMapEditor/LICENSE': 'LICENSE',
  'nlohmann-json/LICENSE.MIT':
      'build/windows/x64/_deps/nlohmann_json-src/LICENSE.MIT',
  'StormLib/LICENSE': 'build/windows/x64/_deps/stormlib-src/LICENSE',
  'CascLib/LICENSE': 'build/windows/x64/_deps/casclib-src/LICENSE',
  'CascLib/bundled-notices/aes.h':
      'build/windows/x64/_deps/casclib-src/src/overwatch/aes.h',
  'CascLib/bundled-notices/md5.h':
      'build/windows/x64/_deps/casclib-src/src/hashes/md5.h',
  'CascLib/bundled-notices/sha1.h':
      'build/windows/x64/_deps/casclib-src/src/hashes/sha1.h',
  'CascLib/bundled-notices/zlib.h':
      'build/windows/x64/_deps/casclib-src/src/zlib/zlib.h',
};

Future<void> verifyNativeSources(Directory root, {Directory? sources}) async {
  final base = sources ?? Directory.current;
  for (final entry in nativeSources.entries) {
    final installed = File('${root.path}/data/licenses/${entry.key}');
    final source = File('${base.path}/${entry.value}');
    if (sha256.convert(await installed.readAsBytes()) !=
        sha256.convert(await source.readAsBytes())) {
      throw FormatException('Native notice differs: ${entry.key}');
    }
  }
}

final separator = '\n${'-' * 80}\n';

// Flutter combines identical bodies under multiple package names.
Set<(String, String)> noticeEntries(String text, {String? package}) {
  final parts = text.split(separator);
  if (package != null && parts.length == 1) return {(package, text)};
  final result = <(String, String)>{};
  for (final part in parts) {
    final split = part.indexOf('\n\n');
    if (split <= 0 || part.substring(split + 2).trim().isEmpty) {
      throw const FormatException('Invalid notice block');
    }
    for (final name in part.substring(0, split).split('\n')) {
      result.add((name, part.substring(split + 2)));
    }
  }
  return result;
}

Future<void> verifyFlutterSources(String text) async {
  final config = File('.dart_tool/package_config.json').absolute;
  final packages = jsonDecode(await config.readAsString())['packages'] as List;
  final graph = jsonDecode(
    await File('.dart_tool/package_graph.json').readAsString(),
  );
  final roots = {
    for (final p in packages)
      p['name'] as String: config.uri.resolve(p['rootUri'] as String),
  };
  final dependencies = {
    for (final p in graph['packages'] as List)
      p['name'] as String: (p['dependencies'] as List).cast<String>(),
  };
  final queue = <String>[...dependencies['starcraft_map_editor']!];
  final seen = <String>{};
  final expected = <(String, String)>{};
  while (queue.isNotEmpty) {
    final name = queue.removeLast();
    if (!seen.add(name)) continue;
    queue.addAll(dependencies[name]!);
    // flutter_localizations uses the Flutter SDK's common license.
    final package = name == 'flutter_localizations' ? 'flutter' : name;
    final base = Directory.fromUri(roots[package]!);
    var source = File('${base.path}/NOTICES');
    if (!await source.exists()) source = File('${base.path}/LICENSE');
    final body = await source.readAsString();
    if (body.trim().isEmpty) throw FormatException('Empty license: $package');
    expected.addAll(noticeEntries(body, package: package));
  }
  final missing = expected.difference(noticeEntries(text));
  if (missing.isNotEmpty) {
    throw FormatException(
      'Missing or modified Flutter notice: ${missing.first.$1}',
    );
  }
  stdout.writeln(
    'Checked ${seen.length} runtime dependencies and ${expected.length} component/notice pairs.',
  );
}

Future<String> checkNotices(Directory root) async {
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
  return notices;
}

Future<void> main(List<String> args) async {
  final root = Directory(
    args.isEmpty ? 'build/windows/x64/runner/Release' : args.single,
  );
  final text = await checkNotices(root);
  await verifyNativeSources(root);
  await verifyFlutterSources(text);
  final bundle = Directory(
    BundledEudTool.pathForExecutable('${root.path}/starcraft_map_editor.exe'),
  );
  await const LocalEudBundleVerifier().verify(bundle, BundledEudTool.manifest);
  stdout.writeln(
    'Checked ${noticeFiles.length} notice files, Flutter NOTICES.Z and ${BundledEudTool.manifest.files.length} EUD files.',
  );
}
