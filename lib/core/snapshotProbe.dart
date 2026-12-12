import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';








abstract final class SnapshotProbe {
  static String get path => Platform.environment['NOTHING_SNAPSHOT'] ?? '';
  static int get delayMs =>
      int.tryParse(Platform.environment['NOTHING_SNAPSHOT_DELAY'] ?? '') ??
      3500;
  static bool get openSettings =>
      Platform.environment['NOTHING_SNAPSHOT_SETTINGS'] == '1';

  
  
  static bool get openMenu => Platform.environment['NOTHING_MENU'] == '1';

  static bool get enabled => path.isNotEmpty;

  
  
  static final GlobalKey settingsKey = GlobalKey();

  
  
  static bool get dumpEnabled =>
      Platform.environment['NOTHING_DUMP']?.isNotEmpty ?? false;

  static void dumpTree() {
    if (!dumpEnabled) return;
    final buffer = StringBuffer();
    final previous = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) buffer.writeln(message);
    };
    try {
      debugDumpRenderTree();
    } finally {
      debugPrint = previous;
    }
    try {
      File(
        Platform.environment['NOTHING_DUMP']!,
      ).writeAsStringSync(buffer.toString());
    } catch (_) {}
  }

  static Widget wrap(GlobalKey key, Widget child) {
    if (!enabled) return child;
    return RepaintBoundary(key: key, child: child);
  }

  static Future<void> capture(
    GlobalKey key,
    void Function()? openSettingsFirst,
  ) async {
    if (!enabled) return;
    var target = key;
    if (openSettingsFirst != null) {
      openSettingsFirst();
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (settingsKey.currentContext != null) target = settingsKey;
    }
    final image = await _imageFromKey(target);
    if (image == null) return;
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (bytes == null) return;
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes.buffer.asUint8List());
  }

  static Future<ui.Image?> _imageFromKey(GlobalKey key) async {
    final render = key.currentContext?.findRenderObject();
    if (render is! RenderRepaintBoundary) return null;
    return render.toImage(pixelRatio: 2);
  }
}
