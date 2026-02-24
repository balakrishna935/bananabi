// lib/services/sarvam_translation_service.dart
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class SarvamTranslationService {
  final String _apiKey;
  static const String _endpoint = 'https://api.sarvam.ai/translate';

  SarvamTranslationService() : _apiKey = dotenv.env['SARVAM_API'] ?? '' {
    print('[SarvamTranslationService] Constructor called');
    print('[SarvamTranslationService] Loaded SARVAM_API from .env: '
        '${_apiKey.isNotEmpty ? '***HIDDEN***' : '(EMPTY!)'}');
    if (_apiKey.isEmpty) {
      print('[SarvamTranslationService][ERROR] SARVAM_API key is missing in .env');
    }
  }

  Future<String> translateText({
    required String text,
    required String sourceLanguageCode, // "auto" or "en-IN"
    required String targetLanguageCode, // "mr-IN"
  }) async {
    print('------------------------------');
    print('[SarvamTranslationService] translateText() called');
    print('[SarvamTranslationService] text: "$text"');
    print('[SarvamTranslationService] sourceLanguageCode: $sourceLanguageCode');
    print('[SarvamTranslationService] targetLanguageCode: $targetLanguageCode');

    if (_apiKey.isEmpty) {
      throw Exception('Sarvam API key is empty. Check SARVAM_API in .env');
    }

    final uri = Uri.parse(_endpoint);
    final headers = {
      'api-subscription-key': _apiKey, // per Sarvam docs
      'Content-Type': 'application/json',
    };

    final bodyMap = {
      'input': text,
      'source_language_code': sourceLanguageCode,
      'target_language_code': targetLanguageCode,
      'model': 'mayura:v1',
    };

    print('[SarvamTranslationService] POST URL: $uri');
    print('[SarvamTranslationService] Headers:');
    headers.forEach((k, v) {
      if (k.toLowerCase() == 'api-subscription-key') {
        print('  $k: ***HIDDEN***');
      } else {
        print('  $k: $v');
      }
    });
    print('[SarvamTranslationService] Body map: $bodyMap');

    try {
      final bodyJson = jsonEncode(bodyMap);
      print('[SarvamTranslationService] Encoded JSON body: $bodyJson');

      final response = await http.post(uri, headers: headers, body: bodyJson);

      print('[SarvamTranslationService] Response status: ${response.statusCode}');
      print('[SarvamTranslationService] Raw response body: ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Sarvam API error: ${response.statusCode} ${response.body}',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      print('[SarvamTranslationService] Decoded JSON: $data');

      final translated = data['translated_text']?.toString() ?? '';
      print('[SarvamTranslationService] translated_text: "$translated"');

      if (translated.isEmpty) {
        throw Exception('Empty translated_text from Sarvam');
      }

      return translated;
    } catch (e) {
      print('[SarvamTranslationService][EXCEPTION] $e');
      rethrow;
    } finally {
      print('[SarvamTranslationService] translateText() finished');
      print('------------------------------');
    }
  }
}
