import 'package:flutter/material.dart';
import 'package:translator/translator.dart';

class TranslationService {
  static final TranslationService _instance = TranslationService._internal();
  factory TranslationService() => _instance;
  TranslationService._internal();

  final GoogleTranslator _translator = GoogleTranslator();
  final Map<String, Map<String, String>> _cache = {};

  // Language codes mapping
  static const Map<String, String> languageCodes = {
    'English': 'en',
    'Hindi': 'hi',
    'French': 'fr',
  };

  // Get cached translation or translate new text
  Future<String> translate(String text, String targetLanguage) async {
    // Return original text if target language is English
    if (targetLanguage == 'en' || targetLanguage == 'English') {
      return text;
    }

    // Check cache first
    final targetLangCode = languageCodes[targetLanguage] ?? targetLanguage;
    final cacheKey = '${text}_$targetLangCode';

    if (_cache.containsKey('translations') &&
        _cache['translations']!.containsKey(cacheKey)) {
      return _cache['translations']![cacheKey]!;
    }

    try {
      // Perform translation
      final translation = await _translator.translate(
        text,
        from: 'en',
        to: targetLangCode,
      );

      // Cache the result
      _cache['translations'] ??= {};
      _cache['translations']![cacheKey] = translation.text;

      return translation.text;
    } catch (e) {
      debugPrint('Translation error: $e');
      // Return original text if translation fails
      return text;
    }
  }

  // Translate multiple texts at once
  Future<Map<String, String>> translateMultiple(
    List<String> texts,
    String targetLanguage,
  ) async {
    final Map<String, String> results = {};

    for (String text in texts) {
      results[text] = await translate(text, targetLanguage);
    }

    return results;
  }

  // Clear cache
  void clearCache() {
    _cache.clear();
  }

  // Get cached translations for offline use
  Map<String, String> getCachedTranslations(String language) {
    final targetLangCode = languageCodes[language] ?? language;
    final filteredCache = <String, String>{};

    if (_cache.containsKey('translations')) {
      _cache['translations']!.forEach((key, value) {
        if (key.endsWith('_$targetLangCode')) {
          final originalText = key.substring(0, key.lastIndexOf('_'));
          filteredCache[originalText] = value;
        }
      });
    }

    return filteredCache;
  }
}
