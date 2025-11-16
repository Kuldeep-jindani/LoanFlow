import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter/foundation.dart';

class OCRService {
  static final _textRecognizer = TextRecognizer();

  static Future<String> recognizeTextFromImage(XFile imageFile) async {
    try {
      final inputImage = InputImage.fromFilePath(imageFile.path);
      final recognizedText = await _textRecognizer.processImage(inputImage);
      return recognizedText.text;
    } catch (e) {
      debugPrint('Error recognizing text: $e');
      return '';
    }
  }

  static Map<String, String> parseAadharText(String text) {
    final Map<String, String> result = {};
    
    final aadharPattern = RegExp(r'\b\d{4}\s?\d{4}\s?\d{4}\b');
    final match = aadharPattern.firstMatch(text);
    if (match != null) {
      result['aadhar'] = match.group(0)?.replaceAll(' ', '') ?? '';
    }

    final lines = text.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.toLowerCase().contains('name') && i + 1 < lines.length) {
        result['name'] = lines[i + 1].trim();
      }
      if (line.toLowerCase().contains('father') && i + 1 < lines.length) {
        result['father_name'] = lines[i + 1].trim();
      }
      if (line.toLowerCase().contains('address') && i + 1 < lines.length) {
        result['address'] = lines[i + 1].trim();
      }
    }

    return result;
  }

  static Map<String, String> parsePANText(String text) {
    final Map<String, String> result = {};
    
    final panPattern = RegExp(r'\b[A-Z]{5}\d{4}[A-Z]\b');
    final match = panPattern.firstMatch(text);
    if (match != null) {
      result['pan'] = match.group(0) ?? '';
    }

    final lines = text.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.toLowerCase().contains('name') && i + 1 < lines.length) {
        result['name'] = lines[i + 1].trim();
      }
      if (line.toLowerCase().contains('father') && i + 1 < lines.length) {
        result['father_name'] = lines[i + 1].trim();
      }
    }

    return result;
  }

  static void dispose() {
    _textRecognizer.close();
  }
}
