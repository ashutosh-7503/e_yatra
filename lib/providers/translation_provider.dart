import 'package:flutter/material.dart';
import '../services/translation_service.dart';

class TranslationProvider extends ChangeNotifier {
  static final TranslationProvider _instance = TranslationProvider._internal();
  factory TranslationProvider() => _instance;
  TranslationProvider._internal();

  final TranslationService _translationService = TranslationService();

  String _currentLanguage = 'English';
  bool _isTranslating = false;
  final Map<String, String> _translatedTexts = {};

  String get currentLanguage => _currentLanguage;
  bool get isTranslating => _isTranslating;

  // Available languages
  final Map<String, Map<String, String>> supportedLanguages = {
    'English': {'code': 'en', 'flag': '🇺🇸', 'name': 'English'},
    'Hindi': {'code': 'hi', 'flag': '🇮🇳', 'name': 'हिन्दी'},
    // 'French': {'code': 'fr', 'flag': '🇫🇷', 'name': 'Français'},
  };

  // Change language and trigger translations
  Future<void> changeLanguage(String language) async {
    if (_currentLanguage == language) return;

    _isTranslating = true;
    _currentLanguage = language;
    notifyListeners();

    try {
      // Clear previous translations when changing language
      _translatedTexts.clear();

      // Load cached translations if available
      final cachedTranslations = _translationService.getCachedTranslations(
        language,
      );
      _translatedTexts.addAll(cachedTranslations);

      _isTranslating = false;
      notifyListeners();
    } catch (e) {
      print('Error changing language: $e');
      _isTranslating = false;
      notifyListeners();
    }
  }

  // Get translated text
  Future<String> getTranslatedText(String originalText) async {
    if (_currentLanguage == 'English') {
      return originalText;
    }

    // Check if already translated
    if (_translatedTexts.containsKey(originalText)) {
      return _translatedTexts[originalText]!;
    }

    try {
      final translatedText = await _translationService.translate(
        originalText,
        _currentLanguage,
      );

      _translatedTexts[originalText] = translatedText;
      return translatedText;
    } catch (e) {
      print('Error translating text: $e');
      return originalText;
    }
  }

  // Preload translations for common texts
  Future<void> preloadTranslations(List<String> texts) async {
    if (_currentLanguage == 'English') return;

    _isTranslating = true;
    notifyListeners();

    try {
      for (String text in texts) {
        if (!_translatedTexts.containsKey(text)) {
          final translated = await _translationService.translate(
            text,
            _currentLanguage,
          );
          _translatedTexts[text] = translated;
        }
      }
    } catch (e) {
      print('Error preloading translations: $e');
    }

    _isTranslating = false;
    notifyListeners();
  }

  // Clear all translations
  void clearTranslations() {
    _translatedTexts.clear();
    _translationService.clearCache();
    notifyListeners();
  }
}
