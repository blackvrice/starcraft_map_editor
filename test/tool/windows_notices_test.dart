import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../../tool/check_windows_notices.dart' as audit;
import '../../tool/windows_release_inventory.dart' as inventory;

void main() {
  test('notice matches both package header and exact complete body', () {
    final result = audit.noticeEntries(
      'a\nb\n\nbody${audit.separator}c\n\nnext',
    );
    expect(result, {('a', 'body'), ('b', 'body'), ('c', 'next')});
    expect(result, isNot(contains(('a', 'next'))));
    expect(audit.noticeEntries('body', package: 'a'), {('a', 'body')});
    expect(() => audit.noticeEntries('a\n\n'), throwsFormatException);
  });
  test('all native notices must match pinned build source files', () async {
    final root = await Directory.systemTemp.createTemp('m8_sources');
    addTearDown(() => root.delete(recursive: true));
    final sources = Directory('${root.path}/sources');
    for (final entry in audit.nativeSources.entries) {
      for (final path in [
        '${sources.path}/${entry.value}',
        '${root.path}/data/licenses/${entry.key}',
      ]) {
        final file = File(path);
        await file.parent.create(recursive: true);
        await file.writeAsString(entry.key);
      }
    }
    await audit.verifyNativeSources(root, sources: sources);
    await File(
      '${root.path}/data/licenses/StormLib/LICENSE',
    ).writeAsString('altered');
    await expectLater(
      audit.verifyNativeSources(root, sources: sources),
      throwsFormatException,
    );
  });
  test('preview inventory fails closed on missing or extra files', () async {
    final root = await Directory.systemTemp.createTemp('m8_inventory');
    addTearDown(() => root.delete(recursive: true));
    Future<void> verify() =>
        inventory.verifyInventory(root, expected: {'app.txt'});
    await expectLater(verify(), throwsFormatException);
    await File('${root.path}/app.txt').writeAsString('fixture');
    await verify();
    await File('${root.path}/private.scx').writeAsString('fixture');
    await expectLater(verify(), throwsFormatException);
  });
  test(
    'rejects missing native, altered reference and incomplete Flutter notices',
    () async {
      final root = await Directory.systemTemp.createTemp('m8_notices');
      addTearDown(() => root.delete(recursive: true));
      for (final path in audit.noticeFiles) {
        final file = File('${root.path}/$path');
        await file.parent.create(recursive: true);
        await file.writeAsString(
          path.startsWith('licenses/')
              ? await File('docs/$path').readAsString()
              : 'fixture',
        );
      }
      final archive = File('${root.path}/data/flutter_assets/NOTICES.Z');
      await archive.parent.create();
      await archive.writeAsBytes(gzip.encode(utf8.encode('flutter\ncrypto')));
      await expectLater(audit.checkNotices(root), throwsFormatException);
      await archive.writeAsBytes(
        gzip.encode(utf8.encode('flutter\ncrypto\nre_highlight')),
      );
      await audit.checkNotices(root);
      final native = File('${root.path}/data/licenses/StormLib/LICENSE');
      await native.delete();
      await expectLater(audit.checkNotices(root), throwsFormatException);
      await native.writeAsString('fixture');
      await File('${root.path}/licenses/BWAPI.txt').writeAsString('different');
      await expectLater(audit.checkNotices(root), throwsFormatException);
    },
  );
}
