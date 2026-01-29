import 'package:flutter/material.dart';
import 'package:move_machine/services/translation_service.dart';
import 'package:move_machine/models/language_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationProvider extends ChangeNotifier {
  Map<String, String> _currentTranslations = {};
  String _currentLanguageCode = 'en';
  String _currentLanguageName = 'English';
  bool _isTranslating = false;
  String _translationError = '';
  bool _isOfflineMode = false;

  final TranslationService _translationService = TranslationService();

  // Getters
  Map<String, String> get currentTranslations => _currentTranslations;
  String get currentLanguageCode => _currentLanguageCode;
  String get currentLanguageName => _currentLanguageName;
  bool get isTranslating => _isTranslating;
  String get translationError => _translationError;
  bool get isOfflineMode => _isOfflineMode;

  LocalizationProvider() {
    _initializeOfflineFirst();
  }

  // Initialize with offline-first approach
  Future<void> _initializeOfflineFirst() async {
    _currentTranslations = _translationService.getDefaultStrings();

    // Check if we're offline
    _isOfflineMode = !await _translationService.isOnline();

    await _loadSavedLanguage();
    notifyListeners();
  }

  // Load previously saved language preference
  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguageCode = prefs.getString('selected_language_code');
      final savedLanguageName = prefs.getString('selected_language_name');

      if (savedLanguageCode != null && savedLanguageName != null) {
        _currentLanguageCode = savedLanguageCode;
        _currentLanguageName = savedLanguageName;

        // If it's not English, try to load cached translations
        if (savedLanguageCode != 'en') {
          final cachedTranslations = await _translationService
              .getCachedTranslations(savedLanguageCode);
          if (cachedTranslations != null) {
            _currentTranslations = cachedTranslations;
          } else {
            // If no cached translations and offline, fallback to English
            if (_isOfflineMode) {
              _currentLanguageCode = 'en';
              _currentLanguageName = 'English';
              _currentTranslations = _translationService.getDefaultStrings();
              _translationError = 'Offline mode - using English';
            }
          }
        } else {
          // For English, use default strings
          _currentTranslations = _translationService.getDefaultStrings();
        }
      }
    } catch (e) {
      print('Error loading saved language: $e');
      // Fallback to English
      _currentLanguageCode = 'en';
      _currentLanguageName = 'English';
      _currentTranslations = _translationService.getDefaultStrings();
    }
  }

  // Change language with offline support
  Future<bool> changeLanguage(LanguageModel language) async {
    if (language.code == _currentLanguageCode) {
      return true; // Already using this language
    }

    // Special handling for English - no translation needed
    if (language.code == 'en') {
      _currentLanguageCode = 'en';
      _currentLanguageName = 'English';
      _currentTranslations = _translationService.getDefaultStrings();
      _translationError = '';

      // Save language preference
      await _saveLanguagePreference('en', 'English');

      notifyListeners();
      return true;
    }

    // Check if we have cached translations for this language
    Map<String, String>? translations = await _translationService
        .getCachedTranslations(language.code);

    if (translations != null) {
      // Use cached translations
      _currentLanguageCode = language.code;
      _currentLanguageName = language.name;
      _currentTranslations = translations;
      _translationError = '';

      // Save language preference
      await _saveLanguagePreference(language.code, language.name);

      notifyListeners();
      return true;
    }

    // Check if device is online for new translations
    _isOfflineMode = !await _translationService.isOnline();

    if (_isOfflineMode) {
      _translationError = translate('connect_internet_translation');
      notifyListeners();
      return false;
    }

    _isTranslating = true;
    _translationError = '';
    notifyListeners();

    try {
      // Download new translations
      translations = await _translationService.translateStrings(language.code);

      if (translations == null) {
        _translationError = translate('translation_failed');
        _isTranslating = false;
        notifyListeners();
        return false;
      }

      // Cache the translations
      await _translationService.cacheTranslations(language.code, translations);

      // Update current language
      _currentLanguageCode = language.code;
      _currentLanguageName = language.name;
      _currentTranslations = translations;

      // Save language preference
      await _saveLanguagePreference(language.code, language.name);

      _isTranslating = false;
      _translationError = '';
      notifyListeners();

      return true;
    } catch (e) {
      _translationError = translate('translation_failed');
      _isTranslating = false;
      notifyListeners();
      print('Language change error: $e');
      return false;
    }
  }

  // Save language preference
  Future<void> _saveLanguagePreference(
    String languageCode,
    String languageName,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_language_code', languageCode);
      await prefs.setString('selected_language_name', languageName);
    } catch (e) {
      print('Error saving language preference: $e');
    }
  }

  // Translate a key to current language with fallback
  String translate(String key, [List<String>? params]) {
    String translation = _currentTranslations[key] ?? key;

    // Handle parameter substitution
    if (params != null) {
      for (int i = 0; i < params.length; i++) {
        translation = translation.replaceAll('{$i}', params[i]);
      }
    }

    return translation;
  }

  // Translate Firebase card set names and descriptions with offline support
  Future<String> translateFirebaseText(
    String text,
    String targetLanguageCode,
  ) async {
    // If target is English or same as current, return as is
    if (targetLanguageCode == 'en' ||
        targetLanguageCode == _currentLanguageCode) {
      return text;
    }

    // If offline, return original text
    if (_isOfflineMode) {
      return text;
    }

    try {
      // Check if we have cached translation for this specific text
      final cacheKey = '${text}_$targetLanguageCode';
      final prefs = await SharedPreferences.getInstance();
      final cachedTranslation = prefs.getString('firebase_text_$cacheKey');

      if (cachedTranslation != null) {
        return cachedTranslation;
      }

      // If online, translate and cache
      if (await _translationService.isOnline()) {
        final translatedTexts = await _translationService.translateBatch([
          text,
        ], targetLanguageCode);
        if (translatedTexts != null && translatedTexts.isNotEmpty) {
          final translation = translatedTexts.first;
          // Cache the translation
          await prefs.setString('firebase_text_$cacheKey', translation);
          return translation;
        }
      }
    } catch (e) {
      print('Error translating Firebase text: $e');
    }

    // Return original text if translation fails
    return text;
  }

  // Check if language is available offline
  Future<bool> isLanguageAvailableOffline(String languageCode) async {
    if (languageCode == 'en') return true; // English is always available
    return await _translationService.hasTranslationsFor(languageCode);
  }

  // Reset to default language
  Future<void> resetToDefault() async {
    _currentLanguageCode = 'en';
    _currentLanguageName = 'English';
    _currentTranslations = _translationService.getDefaultStrings();
    _translationError = '';

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('selected_language_code');
    await prefs.remove('selected_language_name');

    notifyListeners();
  }

  // Clear translation error
  void clearError() {
    _translationError = '';
    notifyListeners();
  }

  // Force refresh when coming back online
  Future<void> forceRefresh() async {
    _isOfflineMode = !await _translationService.isOnline();
    notifyListeners();
  }
}
