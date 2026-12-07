import 'dart:io';
import 'dart:typed_data';

Future<bool> savePngImpl(Uint8List bytes, {required String fileName}) async {
  try {
    final file = File(fileName);
    await file.writeAsBytes(bytes);
    return true;
  } catch (_) {
    return false;
  }
}

