import 'package:flutter/services.dart';

Future<void> enterExamFullscreen() async {
  try {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  } catch (_) {}
}

Future<void> exitExamFullscreen() async {
  try {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  } catch (_) {}
}

VoidCallback attachWebTabGuard(VoidCallback onViolation) {
  return () {};
}
