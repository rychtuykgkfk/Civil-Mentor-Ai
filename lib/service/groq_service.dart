
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:http/http.dart' as http;

class GroqService {
  // ==========================================
  // GROQ CONFIGURATION
  // ==========================================

  // API key will be supplied through --dart-define.
  static const String apiKey =
      String.fromEnvironment('GROQ_API_KEY');

  // Your selected Groq model.
  static const String model = 'openai/gpt-oss-20b';

  static const String endpoint =
      'https://api.groq.com/openai/v1/chat/completions';

  static const int maxTokens = 4096;

  // ==========================================
  // API KEY VALIDATION
  // ==========================================

  static bool get _hasValidApiKey {
    final key = apiKey.trim();
    return key.startsWith('gsk_') && key.length > 20;
  }

  static Map<String, String> get _headers => {
        'Authorization': 'Bearer ${apiKey.trim()}',
        'Content-Type': 'application/json',
      };

  // ==========================================
  // NORMAL AI CHAT
  // ==========================================

  static Future<String> ask(String question) async {
    if (!_hasValidApiKey) {
      return 'Groq API key is missing. '
          'Run Flutter with --dart-define=GROQ_API_KEY=YOUR_KEY';
    }

    if (question.trim().isEmpty) {
      return 'Please enter a question.';
    }

    return _sendTextRequest(question.trim());
  }

  // ==========================================
  // MAIN API REQUEST
  // ==========================================

  static Future<String> _sendTextRequest(String prompt) async {
    if (!_hasValidApiKey) {
      return 'Groq API key is missing or invalid.';
    }

    try {
      final requestBody = {
        'model': model,
        'messages': [
          {
            'role': 'system',
            'content': '''
You are Civil Mentor AI, an expert Civil Engineering teacher.

You help Diploma K Scheme Civil Engineering students.

Your answers must be:
- Technically accurate
- Simple and easy to understand
- Exam-oriented
- Properly structured

For theory questions provide:
1. Definition
2. Explanation
3. Important points
4. Formulae where applicable
5. Civil Engineering applications
6. Exam points

For numerical problems provide:
1. Given data
2. Required
3. Formula
4. Substitution
5. Calculation
6. Final answer with units

Do not invent numerical values or technical facts.

Answer in Marathi when asked in Marathi.
Answer in Hindi when asked in Hindi.
Answer naturally in Hinglish when requested.

Focus on Diploma Civil Engineering subjects:
Theory of Structures, RCC, Surveying, Transportation,
Geotechnical Engineering, Environmental Engineering,
Hydraulics, Building Construction and Estimation.
'''
          },
          {
            'role': 'user',
            'content': prompt,
          }
        ],
        'max_completion_tokens': maxTokens,
      };

      final response = await http
          .post(
            Uri.parse(endpoint),
            headers: _headers,
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        return _extractAnswer(response);
      }

      return _formatApiError(response);
    } on SocketException {
      return 'Network error. Check your internet connection.';
    } on http.ClientException catch (e) {
      return 'HTTP error: $e';
    } catch (e) {
      debugPrint('Groq error: $e');
      return 'Unexpected Groq error: $e';
    }
  }

  // ==========================================
  // EXTRACT ANSWER
  // ==========================================

  static String _extractAnswer(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      final choices = decoded['choices'];

      if (choices is! List || choices.isEmpty) {
        return 'Groq returned no answer.';
      }

      final message = choices.first['message'];
      final answer = message['content']?.toString().trim() ?? '';

      if (answer.isEmpty) {
        return 'Groq returned an empty response.';
      }

      return answer;
    } catch (e) {
      return 'Could not read Groq response: $e';
    }
  }

  // ==========================================
  // ERROR HANDLING
  // ==========================================

  static String _formatApiError(http.Response response) {
    String details = response.body;

    try {
      final decoded = jsonDecode(response.body);
      details = decoded['error']?['message']?.toString() ?? details;
    } catch (_) {}

    return 'Groq Error ${response.statusCode}\n\n$details';
  }

  // ==========================================
  // ANALYZE NOTES
  // ==========================================

  static Future<String> analyzeNotes(String notes) async {
    if (notes.trim().isEmpty) {
      return 'No notes were provided.';
    }

    return _sendTextRequest('''
Analyze these Civil Engineering notes:

$notes

Provide:
1. Main topic
2. Summary
3. Definitions
4. Important concepts
5. Formulae
6. Numerical values
7. Exam points
8. Possible questions

Do not invent values or formulas.
''');
  }

  // ==========================================
  // ANALYZE IMAGES USING OCR
  // ==========================================

  static Future<String> analyzeImages(List<File> images) async {
    if (!_hasValidApiKey) {
      return 'Groq API key is missing or invalid.';
    }

    if (images.isEmpty) {
      return 'No images selected.';
    }

    final recognizer = TextRecognizer(
      script: TextRecognitionScript.latin,
    );

    final StringBuffer extractedText = StringBuffer();

    try {
      final usableImages = images.take(5).toList();

      for (int i = 0; i < usableImages.length; i++) {
        final image = usableImages[i];

        if (!await image.exists()) continue;

        try {
          final input = InputImage.fromFile(image);
          final result = await recognizer.processImage(input);

          extractedText.writeln('PAGE ${i + 1}');
          extractedText.writeln(result.text);
        } catch (e) {
          debugPrint('OCR error: $e');
        }
      }

      if (extractedText.toString().trim().isEmpty) {
        return 'No readable text found in images.';
      }

      return _sendTextRequest('''
Analyze these uploaded Civil Engineering notes:

${extractedText.toString()}

Explain the topic, definitions, formulas, important
concepts and examination points.

Do not invent numerical values.
''');
    } catch (e) {
      return 'Image analysis error: $e';
    } finally {
      await recognizer.close();
    }
  }

  // ==========================================
  // GENERATE LESSON
  // ==========================================

  static Future<String> generateLesson(String notes) async {
    if (notes.trim().isEmpty) {
      return 'No lesson content provided.';
    }

    return _sendTextRequest('''
Create an educational Civil Engineering animation lesson.

MATERIAL:
$notes

Return JSON containing:
title, summary, teacherScript, diagram and steps.

Each step must contain:
title, speech, board and animation.

Do not invent values or technical facts.
Return only valid JSON.
''');
  }

  // ==========================================
  // GENERATE LESSON IN ANOTHER LANGUAGE
  // ==========================================

  static Future<String> generateLessonLanguage(
    String notes,
    String language,
  ) async {
    if (notes.trim().isEmpty) {
      return 'No lesson content provided.';
    }

    return _sendTextRequest('''
Explain this Civil Engineering topic in $language.

TOPIC:
$notes

Use simple teacher-style explanation.
Keep terminology accurate.
Include formulas where required.
Do not invent values.
''');
  }

  // ==========================================
  // SUMMARIZE NOTES
  // ==========================================

  static Future<String> summarizeNotes(String notes) async {
    if (notes.trim().isEmpty) {
      return 'No notes provided.';
    }

    return _sendTextRequest('''
Summarize these Civil Engineering notes:

$notes

Provide:
1. Short summary
2. Important definitions
3. Formulae
4. Key points
5. Exam tips

Do not invent information.
''');
  }

  // ==========================================
  // GENERATE MCQS
  // ==========================================

  static Future<String> generateMCQs(
    String topic, {
    int count = 10,
  }) async {
    if (topic.trim().isEmpty) {
      return 'Please provide a topic.';
    }

    final safeCount = count.clamp(1, 20);

    return _sendTextRequest('''
Generate $safeCount MCQs for Diploma Civil Engineering.

TOPIC:
$topic

Provide four options, correct answer and
a short explanation for every question.
''');
  }

  // ==========================================
  // GENERATE VIVA QUESTIONS
  // ==========================================

  static Future<String> generateViva(
    String topic, {
    int count = 10,
  }) async {
    if (topic.trim().isEmpty) {
      return 'Please provide a topic.';
    }

    final safeCount = count.clamp(1, 20);

    return _sendTextRequest('''
Generate $safeCount important Civil Engineering
viva questions about:

$topic

Provide a short and technically accurate answer
for every question.
''');
  }
}
