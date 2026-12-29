import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../../tool/check_windows_notices.dart' as audit;

void main() {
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
