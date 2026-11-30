// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:html' as html;

import 'package:flutter/foundation.dart';

Future<void> enterExamFullscreen() async {
  try {
    await html.document.documentElement?.requestFullscreen();
  } catch (_) {}
}

Future<void> exitExamFullscreen() async {
  try {
    if (html.document.fullscreenElement != null) {
      html.document.exitFullscreen();
    }
  } catch (_) {}
}

VoidCallback attachWebTabGuard(VoidCallback onViolation) {
  final subs = <StreamSubscription<dynamic>>[];

  subs.add(
    html.document.onVisibilityChange.listen((_) {
      if (html.document.hidden == true) {
        onViolation();
      }
    }),
  );

  subs.add(
    html.window.onBlur.listen((_) {
      onViolation();
    }),
  );

  subs.add(
    html.document.onFullscreenChange.listen((_) {
      if (html.document.fullscreenElement == null) {
        onViolation();
      }
    }),
  );

  return () {
    for (final s in subs) {
      s.cancel();
    }
  };
}
