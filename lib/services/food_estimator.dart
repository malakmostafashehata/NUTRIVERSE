import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

// Same key and model as the diet coach in the Chat tab:
//   flutter run --dart-define-from-file=env.json
const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
const _model = String.fromEnvironment(
  'GEMINI_MODEL',
  defaultValue: 'gemini-3.5-flash-lite',
);

class FoodEstimate {
  const FoodEstimate({
    required this.name,
    required this.serving,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  final String name;
  final String serving;
  final int kcal;
  final int protein;
  final int carbs;
  final int fats;
}

/// Thrown with a short English message that the screen translates.
class FoodEstimateException implements Exception {
  FoodEstimateException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Asks the AI for the calories and macros of ONE typical serving of
/// [description] (for example "koshari" or "2 eggs and toast").
Future<FoodEstimate> estimateFood(String description) async {
  if (_apiKey.isEmpty) {
    throw FoodEstimateException(
      'The estimate needs the Gemini key. Start the app with --dart-define-from-file=env.json.',
    );
  }
  final http.Response response;
  try {
    response = await http
        .post(
          Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent',
          ),
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': _apiKey,
          },
          body: jsonEncode({
            'contents': [
              {
                'role': 'user',
                'parts': [
                  {
                    'text':
                        'Estimate the nutrition of ONE typical serving of this food or meal: '
                            '"$description". Reply with ONLY a JSON object, no Markdown, in this '
                            'exact shape: {"name": "short English name", "serving": "serving size", '
                            '"kcal": 0, "protein": 0, "carbs": 0, "fats": 0}. '
                            'kcal is calories, the other three are grams. Use whole numbers.',
                  },
                ],
              },
            ],
            'generationConfig': {
              'maxOutputTokens': 512,
              'responseMimeType': 'application/json',
            },
          }),
        )
        .timeout(const Duration(seconds: 25));
  } on TimeoutException {
    throw FoodEstimateException('The estimate took too long. Try again.');
  } catch (_) {
    throw FoodEstimateException(
      'Could not reach the estimate service. Check your internet connection.',
    );
  }

  if (response.statusCode != 200) {
    throw FoodEstimateException(
      'The estimate service returned an error (${response.statusCode}). Try again in a minute.',
    );
  }

  try {
    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final parts =
        (data['candidates'] as List?)?.firstOrNull?['content']?['parts']
            as List?;
    var text = (parts ?? []).map((p) => p['text'] ?? '').join().trim();
    text = text.replaceAll(RegExp(r'```(?:json)?'), '').trim();
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    final map =
        jsonDecode(text.substring(start, end + 1)) as Map<String, dynamic>;
    int n(Object? v) => v is num ? v.round() : int.parse('$v');
    final kcal = n(map['kcal']);
    if (kcal <= 0) throw const FormatException('kcal');
    return FoodEstimate(
      name: (map['name'] ?? description).toString(),
      serving: (map['serving'] ?? '1 serving').toString(),
      kcal: kcal,
      protein: n(map['protein']),
      carbs: n(map['carbs']),
      fats: n(map['fats']),
    );
  } catch (_) {
    throw FoodEstimateException(
      'Could not understand the estimate. Try describing the food differently.',
    );
  }
}
