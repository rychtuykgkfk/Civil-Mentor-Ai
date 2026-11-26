import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OCRService {
  static Future<String> extractText(List<File> images) async {
    final recognizer = TextRecognizer();

    String result = "";

    for (final image in images) {
      final inputImage = InputImage.fromFile(image);

      final recognized =
          await recognizer.processImage(inputImage);

      result += recognized.text;
      result += "\n\n";
    }

    await recognizer.close();

    return result;
  }
}