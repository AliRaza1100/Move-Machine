import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TranslationService {
  static final TranslationService _instance = TranslationService._internal();
  factory TranslationService() => _instance;
  TranslationService._internal();

  final Connectivity _connectivity = Connectivity();

  // Google Translate API configuration
  static const String _apiKey =
      'AIzaSyCvrGHAuuOPgnKrrGqba3cG_ywjlkcR30M'; // Replace with your API key
  static const String _baseUrl =
      'https://translation.googleapis.com/language/translate/v2';

  // Default app strings that need translation
  final Map<String, String> _defaultStrings = {
    // Navigation & General
    'app_title': 'MOVE MACHINE',
    'back': 'Back',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'save': 'Save',
    'retry': 'Retry',
    'loading': 'Loading...',
    'error': 'Error',
    'success': 'Success',
    'card': 'Card',
    'description': 'Description',
    'go': 'Go!',
    'ok': 'OK',

    // Home Screen
    'play': 'Play',
    'create_your_own_set': 'Create your own set',
    'settings': 'Settings',

    // Card Selection
    'choose_cards': 'Choose Cards',
    'select_card_set': 'Select a Card Set',
    'your_custom_sets': 'Your Custom Sets',
    'no_custom_sets': 'No custom sets yet. Create your first one!',
    'create_new_set': 'Create New Set',
    'delete_card_set': 'Delete Card Set',
    'delete_confirmation': 'Are you sure you want to delete',
    'deleted_message': 'Deleted',
    'no_card_set_selected': 'No card set selected',
    'firebase_card_sets': 'Available Card Sets',
    'edit_card_set': 'Edit Card Set',
    'card_set_updated': 'Card set updated successfully!',

    // Card Preview
    'tap_card_description': 'Tap a card for a short description',
    'start': 'Start',

    // Game
    'game': 'Game',
    'exit_game': 'Exit Game?',
    'exit_game_confirmation': 'Are you sure you want to exit the current game?',
    'exit': 'Exit',
    'shuffle': 'Shuffle',
    'wait_seconds': 'Wait {0} seconds',
    'no_active_game': 'No active game session',

    // Create Set
    'create_own_set': 'Create your own set',
    'name_of_cardset': 'Name of Cardset',
    'enter_card_set_name': 'Enter card set name',
    'tap_each_card': 'Tap each card and add a custom move',
    'please_enter_name': 'Please enter a name for your card set',
    'fill_all_cards': 'Please fill in all card details',
    'card_set_created': 'Card set created successfully!',
    'failed_create_card_set': 'Failed to create card set',

    // Card Editor
    'edit_card': 'Edit Card {0}',
    'move_name': 'Move Name',
    'enter_move_name': 'Enter move name',
    'enter_description': 'Enter description',
    'choose_emoji': 'Choose Emoji',
    'enter_emoji': 'Enter emoji from keyboard',
    'tap_to_edit': 'Tap to edit',

    // Result Screen
    'finish': 'Finish!!',
    'congratulations': 'Congratulations!',
    'completed_all_cards': 'You completed all the cards!',
    'play_again': 'Play Again',
    'back_to_home': 'Back to Home',

    // Settings
    'language': 'Language',
    'sound_vibration': 'Sound & Vibration',

    // Language Screen
    'failed_load_languages': 'Failed to load languages',
    'connect_internet_translation':
        'Please connect to the internet to download language translations.',
    'downloading_translations': 'Downloading translations...',
    'translation_complete': 'Translation complete!',
    'translation_failed': 'Translation failed. Please try again.',
    'offline_languages_available':
        'You can still use languages that are already downloaded.',

    // Sound & Vibration
    'sound_effects': 'Sound Effects',
    'sound_effects_description':
        'Play sounds for button taps, game events, and feedback',
    'haptic_feedback': 'Haptic Feedback',
    'haptic_feedback_description':
        'Feel vibrations for interactions and game events',

    // How to Play
    'how_to_play': 'How to Play',
    'about_game': 'About the Game',
    'failed_load_content': 'Failed to load content',
    'game_intro': 'This fun and easy game brings some nice moves in your life:',
    'step_1':
        'Choose your card set. Either you take one of the four standard sets, or you design your own card set.',
    'step_2':
        'Each game consists of 12 cards per player with four different cards (3 cards each) in random order. You call the name of the card and find your partner who has the same card at the moment.',
    'step_3': 'Do the move (and call) mentioned on the card together.',
    'step_4':
        'Click on the card to get to the next one. Only click if you found a partner and did the move.',
    'step_5':
        'In case you don\'t find anyone with a matching card, you can click the Shuffle button after 10 seconds.',
    'step_6': 'The Player who gets rid of all 12 cards first, wins.',
    'game_description_1':
        'Move Machine is an app-based version of a real game called "happy salmon". The game is designed to be played offline with multiple players, each having the app installed on their device.',
    'game_description_2':
        'The game is all about finding other players who have the same card as you, performing the action together, and moving on to the next card. The first player to complete all their cards wins!',

    // Offline Messages
    'using_offline_data': 'Using offline data',
    'offline_mode': 'Offline Mode',
    'no_internet_connection': 'No Internet Connection',
  };

  // Check if device is online
  Future<bool> isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Translate strings to target language
  Future<Map<String, String>?> translateStrings(
    String targetLanguageCode,
  ) async {
    // Don't translate if target is English
    if (targetLanguageCode == 'en') {
      return getDefaultStrings();
    }

    if (!await isOnline()) {
      return null; // Return null if offline
    }

    try {
      final Map<String, String> translatedStrings = {};

      // Split strings into batches to avoid API limits
      final List<String> keys = _defaultStrings.keys.toList();
      final List<String> values = _defaultStrings.values.toList();

      const int batchSize = 50; // Google Translate API batch limit

      for (int i = 0; i < values.length; i += batchSize) {
        final int end =
            (i + batchSize < values.length) ? i + batchSize : values.length;
        final List<String> batch = values.sublist(i, end);
        final List<String> batchKeys = keys.sublist(i, end);

        final translatedBatch = await translateBatch(batch, targetLanguageCode);

        if (translatedBatch != null) {
          for (int j = 0; j < batchKeys.length; j++) {
            translatedStrings[batchKeys[j]] = translatedBatch[j];
          }
        } else {
          return null; // Translation failed
        }
      }

      return translatedStrings;
    } catch (e) {
      print('Translation error: $e');
      return null;
    }
  }

  // Public method to translate a batch of strings
  Future<List<String>?> translateBatch(
    List<String> texts,
    String targetLanguage,
  ) async {
    // Don't translate if target is English
    if (targetLanguage == 'en') {
      return texts;
    }

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'q': texts,
          'target': targetLanguage,
          'source': 'en', // Source language is English
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final translations = data['data']['translations'] as List;

        return translations
            .map((translation) => translation['translatedText'] as String)
            .toList();
      } else {
        print(
          'Translation API error: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      print('Translation batch error: $e');
      return null;
    }
  }

  // Translate individual text (for Firebase content)
  Future<String?> translateText(String text, String targetLanguage) async {
    if (targetLanguage == 'en') {
      return text;
    }

    try {
      // Check cache first
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = 'text_${text.hashCode}_$targetLanguage';
      final cachedTranslation = prefs.getString(cacheKey);

      if (cachedTranslation != null) {
        return cachedTranslation;
      }

      // Translate if online
      if (await isOnline()) {
        final translatedTexts = await translateBatch([text], targetLanguage);
        if (translatedTexts != null && translatedTexts.isNotEmpty) {
          final translation = translatedTexts.first;
          // Cache the translation
          await prefs.setString(cacheKey, translation);
          return translation;
        }
      }
    } catch (e) {
      print('Error translating text: $e');
    }

    return text; // Return original if translation fails
  }

  // Cache translated strings locally
  Future<void> cacheTranslations(
    String languageCode,
    Map<String, String> translations,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = 'translations_$languageCode';
      await prefs.setString(cacheKey, json.encode(translations));

      // Also cache the timestamp
      await prefs.setInt(
        '${cacheKey}_timestamp',
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      print('Error caching translations: $e');
    }
  }

  // Load cached translations
  Future<Map<String, String>?> getCachedTranslations(
    String languageCode,
  ) async {
    // For English, always return default strings
    if (languageCode == 'en') {
      return getDefaultStrings();
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = 'translations_$languageCode';
      final cachedData = prefs.getString(cacheKey);

      if (cachedData != null) {
        final Map<String, dynamic> decoded = json.decode(cachedData);
        return decoded.map((key, value) => MapEntry(key, value.toString()));
      }
    } catch (e) {
      print('Error loading cached translations: $e');
    }

    return null;
  }

  // Check if translations are cached for a language
  Future<bool> hasTranslationsFor(String languageCode) async {
    if (languageCode == 'en') return true; // English is always available
    final cached = await getCachedTranslations(languageCode);
    return cached != null && cached.isNotEmpty;
  }

  // Get default English strings
  Map<String, String> getDefaultStrings() {
    return Map.from(_defaultStrings);
  }

  // Clear all cached translations
  Future<void> clearAllTranslations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys =
          prefs
              .getKeys()
              .where((key) => key.startsWith('translations_'))
              .toList();

      for (final key in keys) {
        await prefs.remove(key);
        await prefs.remove('${key}_timestamp');
      }
    } catch (e) {
      print('Error clearing translations: $e');
    }
  }
}
