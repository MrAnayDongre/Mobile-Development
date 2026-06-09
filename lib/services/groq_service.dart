import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/generated_itinerary.dart';

class GroqService {
  static const _endpoint = 'https://api.groq.com/openai/v1/chat/completions';
  static const _model = 'openai/gpt-oss-20b';
  static const _timeout = Duration(seconds: 60);

  /// Strict JSON Schema mirroring the TripItinerary / TripDay / TripItem contract.
  static const Map<String, dynamic> _itinerarySchema = {
    'type': 'object',
    'properties': {
      'tripTitle': {'type': 'string'},
      'summary': {'type': 'string'},
      'days': {
        'type': 'array',
        'minItems': 1,
        'items': {
          'type': 'object',
          'properties': {
            'day': {'type': 'integer'},
            'theme': {'type': 'string'},
            'items': {
              'type': 'array',
              'minItems': 1,
              'items': {
                'type': 'object',
                'properties': {
                  'time': {'type': 'string'},
                  'title': {'type': 'string'},
                  'location': {'type': 'string'},
                  'notes': {'type': 'string'},
                },
                'required': ['time', 'title', 'location', 'notes'],
                'additionalProperties': false,
              },
            },
          },
          'required': ['day', 'theme', 'items'],
          'additionalProperties': false,
        },
      },
      'packingTips': {
        'type': 'array',
        'minItems': 1,
        'items': {'type': 'string'},
      },
      'budgetTips': {
        'type': 'array',
        'minItems': 1,
        'items': {'type': 'string'},
      },
    },
    'required': ['tripTitle', 'summary', 'days', 'packingTips', 'budgetTips'],
    'additionalProperties': false,
  };

  bool get isConfigured {
    final key = dotenv.env['GROQ_API_KEY'];
    return key != null &&
        key.isNotEmpty &&
        key != 'replace_with_your_groq_key' &&
        key != 'your_actual_key_here';
  }

  String get setupMessage =>
      'Groq API key not configured. Copy .env.example to .env and add your GROQ_API_KEY from console.groq.com.';

  Future<GeneratedItinerary> generateItinerary({
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required String budget,
    required String travelStyle,
    required List<String> interests,
    String? notes,
  }) async {
    if (!isConfigured) {
      throw GroqServiceException(setupMessage);
    }

    final apiKey = dotenv.env['GROQ_API_KEY']!;
    final dayCount = endDate.difference(startDate).inDays + 1;

    final userPrompt = '''
Create a $dayCount-day travel itinerary with these details:
- Destination: $destination
- Start date: ${startDate.toIso8601String().split('T').first}
- End date: ${endDate.toIso8601String().split('T').first}
- Budget level: $budget
- Travel style: $travelStyle
- Interests: ${interests.join(', ')}
${notes != null && notes.isNotEmpty ? '- Additional notes: $notes' : ''}
''';

    final body = jsonEncode({
      'model': _model,
      'messages': [
        {
          'role': 'system',
          'content':
              'You are TripMuse, a helpful travel planning assistant. Generate realistic, concise, safe, and budget-aware travel itineraries. Return only the structured itinerary matching the provided JSON schema.',
        },
        {'role': 'user', 'content': userPrompt},
      ],
      'temperature': 0.7,
      'max_tokens': 4096,
      'response_format': {
        'type': 'json_schema',
        'json_schema': {
          'name': 'trip_itinerary',
          'strict': true,
          'schema': _itinerarySchema,
        },
      },
    });

    debugPrint('TripMuse/Groq: request start destination=$destination days=$dayCount');

    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Authorization': 'Bearer $apiKey',
              'Content-Type': 'application/json',
            },
            body: body,
          )
          .timeout(_timeout);

      debugPrint('TripMuse/Groq: response status ${response.statusCode}');

      if (response.statusCode != 200) {
        final bodyPreview = response.body.length > 500
            ? response.body.substring(0, 500)
            : response.body;
        debugPrint('TripMuse/Groq: error body preview: $bodyPreview');
        throw GroqServiceException(
          'AI request failed (${response.statusCode}). Please try again.',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = decoded['choices'] as List?;
      if (choices == null || choices.isEmpty) {
        throw GroqServiceException('AI returned an empty response.');
      }

      final message = choices.first['message'] as Map<String, dynamic>?;
      final content = message?['content'] as String?;
      if (content == null || content.trim().isEmpty) {
        throw GroqServiceException('AI returned an empty itinerary.');
      }

      debugPrint('TripMuse/Groq: content length ${content.length}');

      try {
        final jsonString = _stripCodeFences(content.trim());
        final itineraryJson = jsonDecode(jsonString) as Map<String, dynamic>;
        final itinerary = GeneratedItinerary.fromJson(itineraryJson);
        debugPrint(
          'TripMuse/Groq: parse success title="${itinerary.tripTitle}" days=${itinerary.days.length}',
        );
        return itinerary;
      } on FormatException catch (e) {
        final contentPreview = content.length > 500
            ? content.substring(0, 500)
            : content;
        debugPrint('TripMuse/Groq: parse failure: $e');
        debugPrint('TripMuse/Groq: content preview: $contentPreview');
        throw GroqServiceException(
          'Could not parse the AI response (${e.message}). Please try generating again.',
        );
      }
    } on GroqServiceException {
      rethrow;
    } on http.ClientException catch (e) {
      debugPrint('TripMuse/Groq: network error: $e');
      throw GroqServiceException(
        'Network error. Check your connection and try again.',
      );
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        debugPrint('TripMuse/Groq: request timed out');
        throw GroqServiceException(
          'Request timed out. Please try again.',
        );
      }
      debugPrint('TripMuse/Groq: unexpected error: $e');
      throw GroqServiceException(
        'Something went wrong generating your itinerary.',
      );
    }
  }

  String _stripCodeFences(String content) {
    var cleaned = content.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceFirst(RegExp(r'^```(?:json)?\s*'), '');
      cleaned = cleaned.replaceFirst(RegExp(r'\s*```$'), '');
    }
    return cleaned.trim();
  }
}

class GroqServiceException implements Exception {
  final String message;
  GroqServiceException(this.message);

  @override
  String toString() => message;
}
