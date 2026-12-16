import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the bundled Inter faces into the test engine.
///
/// Widget tests default to the Ahem test font, which has very different
/// metrics from Inter. Loading the real fonts keeps text wrapping and spacing
/// in tests representative of the running app.
Future<void> loadInterFonts() async {
  final FontLoader loader = FontLoader('Inter');
  for (final String name in <String>[
    'Inter-Regular.ttf',
    'Inter-Medium.ttf',
    'Inter-SemiBold.ttf',
    'Inter-Bold.ttf',
  ]) {
    final Uint8List bytes = await File('assets/fonts/$name').readAsBytes();
    loader.addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}
