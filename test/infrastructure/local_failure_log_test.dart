import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:starcraft_map_editor/infrastructure/filesystem/local_failure_log.dart';

void main() {
  test(
    'retains latest category and only package source coordinates per origin',
    () async {
      final root = await Directory.systemTemp.createTemp('failure-test');
      addTearDown(() => root.delete(recursive: true));
      final log = LocalFailureLog(root);
      final stack = StackTrace.fromString(
        '#0 secret (file:///C:/Users/secret/map.scx:1:2)\n'
        '#1 secret (package:starcraft_map_editor/../secret.dart:3:4)\n'
        '#2 secret (package:starcraft_map_editor/app/bootstrap.dart:5:6)\n'
        '#3 secret (package:starcraft_map_editor/secret/secret.dart:1:1)\n'
        '#4 secret (package:starcraft_map_editor/domain/secret/secret.dart:7:8)\n'
        'secret (package:starcraft_map_editor/main.dart:10:1)\n',
      );
      log.capture(FailureOrigin.framework, StateError('secret'), stack);
      log.capture(
        FailureOrigin.framework,
        const FileSystemException('secret', 'secret.scx'),
        stack,
      );
      log.capture(
        FailureOrigin.dispatcher,
        const FormatException('secret'),
        null,
      );
      expect(root.listSync(), hasLength(2));
      final raw = File('${root.path}/framework.json').readAsStringSync();
      expect(raw, isNot(contains('secret')));
      final data = jsonDecode(raw);
      expect(data['frames'], ['app/bootstrap.dart:5:6', 'domain:7:8']);
      expect(
        data.keys,
        unorderedEquals(['schema', 'utc', 'origin', 'category', 'frames']),
      );
      expect(data['category'], 'filesystem');
      expect(
        jsonDecode(
          File('${root.path}/dispatcher.json').readAsStringSync(),
        )['frames'],
        isEmpty,
      );
      final blocked = LocalFailureLog(Directory('${root.path}/framework.json'));
      blocked.capture(FailureOrigin.framework, StateError('secret'), null);
      expect(File('${root.path}/framework.json').readAsStringSync(), raw);
    },
  );
}
