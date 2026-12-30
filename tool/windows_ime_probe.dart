import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:starcraft_map_editor/app/bootstrap.dart';

// Isolated interactive QA only. Never persist text or individual keystrokes.
void main() {
  final root = Platform.environment['M8_INPUT_DIR'];
  if (!Platform.isWindows ||
      !kDebugMode ||
      root == null ||
      !Directory(root).isAbsolute ||
      Platform.environment['LOCALAPPDATA'] != '$root\\profile') {
    exit(2);
  }
  final report = File('$root/ime-events.txt')..createSync(exclusive: true);
  void record(String event) =>
      report.writeAsStringSync('$event\n', mode: FileMode.append);
  bootstrap();
  TextEditingController? title;
  bool? previous;
  bool composing() {
    final range = title?.value.composing;
    return range != null && range.isValid && !range.isCollapsed;
  }

  void changed() {
    final active = composing();
    if (previous == active) return;
    previous = active;
    record('composing=$active');
  }

  HardwareKeyboard.instance.addHandler((event) {
    if (title != null &&
        event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.enter &&
        HardwareKeyboard.instance.isControlPressed) {
      record('ctrl-enter composing=${composing()}');
    }
    return false;
  });
  Timer.periodic(const Duration(milliseconds: 200), (timer) {
    TextEditingController? current;
    void visit(Element element) {
      final widget = element.widget;
      if (widget is TextField && widget.key == const Key('new-map-title')) {
        current = widget.controller;
      } else if (current == null) {
        element.visitChildren(visit);
      }
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
    if (identical(current, title)) return;
    title?.removeListener(changed);
    title = current;
    previous = null;
    if (title == null) {
      record('dialog closed');
      timer.cancel();
      return;
    }
    title!.addListener(changed);
    changed();
  });
}
