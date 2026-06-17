import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../models/question_model.dart';
import '../../core/constants/api_constants.dart';

class GeminiService {
  final http.Client _httpClient;
  final Map<String, List<QuestionModel>> _cache;
  final Random _random;
  final String _cloudFunctionBaseUrl;
  static const int _maxRetries = 3;

  GeminiService({
    http.Client? httpClient,
    String? cloudFunctionBaseUrl,
  })  : _httpClient = httpClient ?? http.Client(),
        _cache = {},
        _random = Random(),
        _cloudFunctionBaseUrl =
            cloudFunctionBaseUrl ?? ApiConstants.baseUrl;

  Future<List<QuestionModel>> generateQuiz({
    required String category,
    required String difficulty,
    required int count,
    String? customTopic,
  }) async {
    final key = _cacheKey(category, difficulty, count);
    if (_cache.containsKey(key)) {
      return _cache[key]!;
    }

    return _retry(() async {
      final questions = await _callCloudFunction(
        category: category,
        difficulty: difficulty,
        count: count,
        customTopic: customTopic,
      );
      _cache[key] = questions;
      return questions;
    });
  }

  Future<String> generateFeedback(List<QuestionModel> questions, int score, int total) async {
    try {
      final prompt = '''Analyze this quiz result and provide feedback:
Score: $score/$total
Percentage: ${total > 0 ? (score / total) * 100 : 0}%

Provide brief feedback (2-3 sentences) about:
1. Strong areas
2. Weak areas
3. Specific improvement suggestions
4. Recommended topics to study next''';

      final response = await _httpClient.post(
        Uri.parse('${ApiConstants.geminiApiBaseUrl}/models/gemini-2.5-flash:generateContent?key=${ApiConstants.geminiApiKey}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [{'parts': [{'text': prompt}]}]
        }),
      ).timeout(const Duration(seconds: 45));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return body['candidates'][0]['content']['parts'][0]['text'] as String? ?? 'Great effort! Keep practicing to improve your scores.';
      }
    } catch (_) {}

    return 'Great effort! Keep practicing to improve your scores.';
  }

  Future<List<QuestionModel>> _callCloudFunction({
    required String category,
    required String difficulty,
    required int count,
    String? customTopic,
  }) async {
    final topic = customTopic ?? category;
    
    final prompt = '''You are a quiz generation expert. Generate exactly $count multiple choice questions about "$topic" at $difficulty level.

Requirements:
- Return ONLY valid JSON array, no markdown, no code fences
- Each question must have exactly 4 options
- One option must be marked as correctAnswer (exact text match)
- Include a brief explanation for the correct answer

JSON Structure:
[
  {
    "id": "q1",
    "question": "Question text here?",
    "options": ["Option A", "Option B", "Option C", "Option D"],
    "correctAnswer": "Option B",
    "explanation": "Explanation why option B is correct"
  }
]

Generate $count questions for $topic at $difficulty level.''';

    final response = await _httpClient.post(
      Uri.parse('${ApiConstants.geminiApiBaseUrl}/models/gemini-2.5-flash:generateContent?key=${ApiConstants.geminiApiKey}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [{'parts': [{'text': prompt}]}],
        'generationConfig': {
          'responseMimeType': 'application/json',
        }
      }),
    ).timeout(const Duration(seconds: 45));

    if (response.statusCode != 200) {
      throw QuizGenerationException('Gemini API returned ${response.statusCode}');
    }

    final body = jsonDecode(response.body);
    final text = body['candidates'][0]['content']['parts'][0]['text'] as String;
    
    final cleaned = text.replaceAll('```json', '').replaceAll('```', '').trim();
    List<dynamic> questionsJson;
    try {
      questionsJson = jsonDecode(cleaned) as List<dynamic>;
    } catch (e) {
      throw QuizGenerationException('Failed to parse Gemini JSON response');
    }

    return _parseQuestions(questionsJson);
  }

  List<QuestionModel> _parseQuestions(List<dynamic> questionsJson) {
    final questions = <QuestionModel>[];

    for (int i = 0; i < questionsJson.length; i++) {
      final q = questionsJson[i] as Map<String, dynamic>;
      if (_validateQuestion(q)) {
        questions.add(QuestionModel(
          id: q['id'] as String? ?? 'q${i + 1}',
          question: q['question'] as String,
          options: (q['options'] as List).cast<String>(),
          correctAnswer: q['correctAnswer'] as String,
          explanation: q['explanation'] as String? ?? '',
        ));
      }
    }

    if (questions.isEmpty) {
      throw QuizGenerationException('No valid questions generated');
    }

    return questions;
  }

  bool _validateQuestion(Map<String, dynamic> q) {
    if (q['question'] == null || (q['question'] as String).isEmpty) return false;
    if (q['options'] == null || (q['options'] as List).length != 4) return false;
    if (q['correctAnswer'] == null || (q['correctAnswer'] as String).isEmpty) return false;

    final correctAnswer = (q['correctAnswer'] as String).toLowerCase();
    final hasMatch = (q['options'] as List).any(
      (opt) => (opt as String).toLowerCase() == correctAnswer,
    );
    return hasMatch;
  }

  Future<List<QuestionModel>> _retry(Future<List<QuestionModel>> Function() fn) async {
    for (int attempt = 0; attempt < _maxRetries; attempt++) {
      try {
        return await fn();
      } catch (e) {
        if (attempt == _maxRetries - 1) rethrow;
        await Future.delayed(Duration(seconds: (attempt + 1) * 2));
      }
    }
    throw QuizGenerationException('Failed to generate quiz after $_maxRetries attempts');
  }

  String _cacheKey(String category, String difficulty, int count) {
    return '$category|$difficulty|$count';
  }
}

class QuizGenerationException implements Exception {
  final String message;
  const QuizGenerationException(this.message);

  @override
  String toString() => message;
}
