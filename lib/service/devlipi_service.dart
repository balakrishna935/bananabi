// lib/service/devlipi_service.dart
import 'package:flutter/foundation.dart';
import 'package:devlipi/devlipi.dart'; // make sure this is in pubspec

class DevlipiService {
  /// Convert English text to Marathi (Devanagari) using Devlipi transliteration.
  Future<String> toMarathi(String text) async {
    try {
      if (text.trim().isEmpty) return text;

      // Devlipi provides a static transliterate() helper.
      // It transliterates Latin → Devanagari (usable for Marathi names).
      final result = Devlipi.transliterate(text); // <-- THIS is the correct call

      return result;
    } catch (e) {
      debugPrint('[DevlipiService] Error in toMarathi: $e');
      return text; // safe fallback
    }
  }
}
