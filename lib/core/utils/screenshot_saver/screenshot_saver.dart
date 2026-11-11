import 'dart:typed_data';
import 'screenshot_saver_stub.dart'
    if (dart.library.html) 'screenshot_saver_web.dart'
    if (dart.library.io) 'screenshot_saver_io.dart';

class ScreenshotSaver {
  static Future<bool> savePng(Uint8List bytes, {required String fileName}) {
    return savePngImpl(bytes, fileName: fileName);
  }
}

