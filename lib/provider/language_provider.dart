// lib/provider/language_provider.dart
import 'package:flutter/foundation.dart';

import '../service/Translation_service.dart';
import '../service/devlipi_service.dart';



class LanguageProvider extends ChangeNotifier {
  bool _isMarathi = false;
  bool _isTranslating = false;

  final SarvamTranslationService _sarvam = SarvamTranslationService();
  final DevlipiService _devlipi = DevlipiService();

  bool get isMarathi => _isMarathi;
  bool get isTranslating => _isTranslating;
  String get currentLanguage => _isMarathi ? 'mr-IN' : 'en-IN';

  Future<void> toggleLanguage() async {
    _isTranslating = true;
    notifyListeners();

    // TODO: persist choice to SharedPreferences if you want
    await Future.delayed(const Duration(milliseconds: 200));

    _isMarathi = !_isMarathi;
    _isTranslating = false;
    notifyListeners();
  }

  /// Translate a piece of text from current language to the other language.
  ///
  /// - If current is English, we translate EN → MR.
  /// - If current is Marathi, we translate MR → EN (or just return original).
  ///
  /// Uses Sarvam API first; if that fails, falls back to Devlipi.
  Future<String> translate(String text) async {
    // If you only want EN → MR dynamic translation and
    // static Marathi → English, you can short-circuit here:
    if (!_isMarathi) {
      // currentLanguage = 'en-IN' (UI in English)
      // If you want English UI, you usually don't need to translate at all.
      return text;
    }

    final source = 'en-IN';
    final target = 'mr-IN';

    // First try Sarvam
    try {
      final translated = await _sarvam.translateText(
        text: text,
        sourceLanguageCode: source,
        targetLanguageCode: target,
      );
      return translated;
    } catch (e) {
      debugPrint(
          '[LanguageProvider] Sarvam translation failed, falling back to Devlipi: $e');
    }

    // Fallback: Devlipi transliteration / translation
    try {
      final fallback = await _devlipi.toMarathi(text);
      return fallback;
    } catch (e) {
      debugPrint(
          '[LanguageProvider] Devlipi fallback failed, returning original text: $e');
      return text;
    }
  }
}
