import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:starcraft_map_editor/app/bootstrap.dart';

// Dedicated QA entry point. Only sample values actually inherited by the
// editor, after a frame, without overriding Flutter's platform dispatcher.
void main() {
  final path = Platform.environment['M8_DISPLAY_PROBE'];
  if (!kReleaseMode ||
      !Platform.isWindows ||
      path == null ||
      !Directory(path).isAbsolute ||
      Platform.environment['LOCALAPPDATA'] != '$path\\profile') {
    exit(2);
  }
  bootstrap();
  final binding = WidgetsBinding.instance;
  // Exercise installed Release handlers before counting unexpected errors.
  final stack = StackTrace.fromString(
    '#0 private (file:///C:/Users/private/secret.dart:4:2)\n'
    '#1 private (package:starcraft_map_editor/domain/private/secret.dart:7:8)',
  );
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: const FormatException('private@example.com'),
      stack: stack,
    ),
  );
  binding.platformDispatcher.onError!(
    const FileSystemException('private', 'C:/Users/private/secret.scx'),
    stack,
  );
  var errors = 0;
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    errors++;
    previous?.call(details);
  };
  var next = 0;
  var busy = false;
  FocusNode? output;
  Timer.periodic(const Duration(milliseconds: 150), (timer) async {
    if (busy || !File('$path/$next.request').existsSync()) return;
    busy = true;
    try {
      await binding.endOfFrame;
      Element? scaffold;
      void visit(Element element) {
        if (scaffold != null) return;
        if (element.widget is Scaffold) {
          scaffold = element;
          return;
        }
        element.visitChildren(visit);
      }

      binding.rootElement?.visitChildren(visit);
      final media = scaffold?.getInheritedWidgetOfExactType<MediaQuery>()?.data;
      final theme = scaffold?.findAncestorWidgetOfExactType<Theme>()?.data;
      if (media == null || theme == null) return;
      Element? tab;
      void findTab(Element e) {
        if (e.widget.key == const Key('output-tab-output')) {
          tab = e;
        } else if (tab == null) {
          e.visitChildren(findTab);
        }
      }

      scaffold!.visitChildren(findTab);
      if (tab == null) return;
      if (output == null) {
        void focusLabel(Element e) {
          if (e.widget is Text) {
            output = Focus.maybeOf(e, createDependency: false);
          } else {
            e.visitChildren(focusLabel);
          }
        }

        tab!.visitChildren(focusLabel);
        output?.requestFocus();
        await binding.endOfFrame;
        await binding.endOfFrame;
      }
      Color? ring;
      void readRing(Element e) {
        final widget = e.widget;
        if (widget is DecoratedBox &&
            widget.key == const Key('contrast-focus-outline')) {
          final decoration = widget.decoration as BoxDecoration;
          ring = (decoration.border as Border?)?.top.color;
        }
        e.visitChildren(readRing);
      }

      tab!.visitChildren(readRing);
      final view = binding.platformDispatcher.views.single;
      final panels = <String, List<int>>{};
      void samplePanel(Element element) {
        if (element.widget case ColoredBox(
          :final key,
          :final color,
        ) when key is ValueKey<String>) {
          (panels[key.value] ??= []).add(color.toARGB32());
        }
        element.visitChildren(samplePanel);
      }

      scaffold!.visitChildren(samplePanel);
      final report = {
        'pid': pid,
        'sample': next,
        'errors': errors,
        'panels': panels,
        'focusMatches':
            output?.hasFocus == true &&
            ring == (media.highContrast ? Colors.yellow : null),
        'viewDpi': view.devicePixelRatio * 96,
        'mediaDpi': media.devicePixelRatio * 96,
        'physical': [view.physicalSize.width, view.physicalSize.height],
        'logical': [media.size.width, media.size.height],
        'platformContrast':
            binding.platformDispatcher.accessibilityFeatures.highContrast,
        'mediaContrast': media.highContrast,
        'contrastTheme':
            theme.colorScheme.surface == Colors.black &&
            theme.colorScheme.onSurface == Colors.white,
      };
      final file = File('$path/$next.tmp');
      await file.writeAsString(jsonEncode(report), flush: true);
      await file.rename('$path/$next.json');
      next++;
    } finally {
      busy = false;
    }
  });
}
