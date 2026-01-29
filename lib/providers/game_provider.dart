import 'package:flutter/material.dart';
import 'package:move_machine/database/database_helper.dart';
import 'dart:math';
import 'package:move_machine/models/card_set.dart';
import 'package:move_machine/models/game_session.dart';
import 'package:move_machine/data/card_sets_data.dart';
import 'package:move_machine/services/firebase_service.dart';
import 'package:move_machine/models/admin_card_set_model.dart';
import 'package:move_machine/services/translation_service.dart';
import 'package:move_machine/services/image_cache_service.dart';

class GameProvider extends ChangeNotifier {
  List<CardSet> _cardSets = [];
  List<CardSet> _customCardSets = [];
  CardSet? _selectedCardSet;
  GameSession? _currentGameSession;
  bool _isShuffleTimerActive = false;
  int _shuffleTimerSeconds = 0;
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<AdminCardSetModel> _firebaseCardSets = [];
  bool _isLoadingFirebaseCardSets = false;
  String _firebaseError = '';
  final FirebaseService _firebaseService = FirebaseService();
  final TranslationService _translationService = TranslationService();
  final ImageCacheService _imageCacheService = ImageCacheService();

  // Cache for translated Firebase card sets
  final Map<String, List<CardSet>> _translatedFirebaseCardSets = {};

  List<CardSet> get cardSets => [..._cardSets];
  List<CardSet> get customCardSets => [..._customCardSets];
  List<AdminCardSetModel> get firebaseCardSets => [..._firebaseCardSets];
  bool get isLoadingFirebaseCardSets => _isLoadingFirebaseCardSets;
  String get firebaseError => _firebaseError;

  List<CardSet> get allCardSets {
    final firebaseConverted =
        _firebaseCardSets
            .map((adminCardSet) => _convertAdminCardSetToCardSet(adminCardSet))
            .toList();
    return [..._cardSets, ...firebaseConverted, ..._customCardSets];
  }

  CardSet? get selectedCardSet => _selectedCardSet;
  GameSession? get currentGameSession => _currentGameSession;
  bool get isShuffleTimerActive => _isShuffleTimerActive;
  int get shuffleTimerSeconds => _shuffleTimerSeconds;
  bool get isShuffleAvailable =>
      _currentGameSession != null && _shuffleTimerSeconds >= 10;

  GameProvider() {
    _initCardSets();
    loadCustomCardSets();
    fetchFirebaseCardSets();
  }

  Future<void> loadCustomCardSets() async {
    _customCardSets = await _dbHelper.getCustomCardSets();
    notifyListeners();
  }

  void _initCardSets() {
    _cardSets = CardSetsData.getDefaultCardSets();
    notifyListeners();
  }

  void selectCardSet(String cardSetId) {
    _selectedCardSet = allCardSets.firstWhere((set) => set.id == cardSetId);
    notifyListeners();
  }

  void startGame() {
    if (_selectedCardSet == null) return;

    final gameCards = _createGameCards(_selectedCardSet!);

    _currentGameSession = GameSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      selectedCardSet: _selectedCardSet!,
      gameCards: gameCards,
    );

    notifyListeners();
  }

  List<GameCardInstance> _createGameCards(CardSet cardSet) {
    // Create 3 instances of each card (total 12 cards)
    List<GameCardInstance> gameCards = [];

    print('=== CREATING GAME CARDS ===');
    print('Card set: ${cardSet.name}');
    print('Number of unique cards: ${cardSet.cards.length}');

    for (int cardIndex = 0; cardIndex < cardSet.cards.length; cardIndex++) {
      final card = cardSet.cards[cardIndex];
      print('Card $cardIndex: ${card.name} - ${card.emoji}');

      for (int i = 0; i < 3; i++) {
        gameCards.add(GameCardInstance(card: card));
      }
    }

    print('Total game cards created: ${gameCards.length}');
    print('============================');

    // Shuffle the cards
    gameCards.shuffle(Random());

    return gameCards;
  }

  void completeCurrentCard() {
    if (_currentGameSession == null) return;

    // Mark current card as completed
    _currentGameSession!
        .gameCards[_currentGameSession!.currentCardIndex]
        .isCompleted = true;
    _currentGameSession!.cardsCompleted++;

    // Move to next card if available
    if (_currentGameSession!.currentCardIndex <
        _currentGameSession!.gameCards.length - 1) {
      _currentGameSession!.currentCardIndex++;
      _resetShuffleTimer();
    }

    notifyListeners();
  }

  void startShuffleTimer() {
    _isShuffleTimerActive = true;
    _shuffleTimerSeconds = 0;
    notifyListeners();
  }

  void updateShuffleTimer() {
    if (_isShuffleTimerActive && _shuffleTimerSeconds < 10) {
      _shuffleTimerSeconds++;
      notifyListeners();
    }
  }

  void _resetShuffleTimer() {
    _isShuffleTimerActive = true;
    _shuffleTimerSeconds = 0;
    notifyListeners();
  }

  void shuffleCards() {
    if (_currentGameSession == null || !isShuffleAvailable) return;

    final session = _currentGameSession!;
    final currentCard = session.gameCards[session.currentCardIndex];

    // Extract uncompleted cards excluding current one
    List<GameCardInstance> uncompleted =
        session.gameCards
            .where((card) => !card.isCompleted && card != currentCard)
            .toList();

    // Shuffle them
    uncompleted.shuffle(Random());

    // Make sure the new first card is not the current one
    if (uncompleted.isNotEmpty && uncompleted.first.card == currentCard.card) {
      // If same, swap first and a later card
      for (int i = 1; i < uncompleted.length; i++) {
        if (uncompleted[i].card != currentCard.card) {
          var temp = uncompleted[0];
          uncompleted[0] = uncompleted[i];
          uncompleted[i] = temp;
          break;
        }
      }
    }

    // Insert current card somewhere randomly in the list, not at the front
    int insertIndex =
        uncompleted.isEmpty ? 0 : Random().nextInt(uncompleted.length - 1) + 1;
    uncompleted.insert(insertIndex, currentCard);

    // Now, rebuild the full gameCards list, keeping completed ones
    List<GameCardInstance> updatedCards = [];
    Iterator<GameCardInstance> uncompletedIterator = uncompleted.iterator;

    for (var card in session.gameCards) {
      if (card.isCompleted) {
        updatedCards.add(card);
      } else {
        uncompletedIterator.moveNext();
        updatedCards.add(uncompletedIterator.current);
      }
    }

    // Set new list and point to the new first uncompleted card
    session.gameCards = updatedCards;
    session.currentCardIndex = session.gameCards.indexWhere(
      (c) => !c.isCompleted,
    );

    _resetShuffleTimer();
    notifyListeners();
  }

  // Update createCustomCardSet method
  Future<void> createCustomCardSet(String name, List<GameCard> cards) async {
    final newCardSet = CardSet(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      cards: cards,
      isCustom: true,
      isFromFirebase: false,
    );

    await _dbHelper.insertCardSet(newCardSet);
    _customCardSets = await _dbHelper.getCustomCardSets();
    notifyListeners();
  }

  Future<void> updateCardSet(CardSet cardSet) async {
    await _dbHelper.updateCardSet(cardSet);
    _customCardSets = await _dbHelper.getCustomCardSets();
    notifyListeners();
  }

  Future<void> deleteCardSet(String cardSetId) async {
    await _dbHelper.deleteCardSet(cardSetId);
    _customCardSets = await _dbHelper.getCustomCardSets();

    // Reset selected card set if it's the one being deleted
    if (_selectedCardSet?.id == cardSetId) {
      _selectedCardSet = null;
    }

    notifyListeners();
  }

  void resetGame() {
    _currentGameSession = null;
    _isShuffleTimerActive = false;
    _shuffleTimerSeconds = 0;
    notifyListeners();
  }

  Future<void> fetchFirebaseCardSets() async {
    _isLoadingFirebaseCardSets = true;
    _firebaseError = '';
    notifyListeners();

    try {
      _firebaseCardSets = await _firebaseService.fetchCardSets();
      _firebaseError = '';

      // Cache images in background
      cacheFirebaseImages().catchError((e) {
        print('Background image caching failed: $e');
      });
    } catch (e) {
      _firebaseError = 'Failed to load card sets: ${e.toString()}';
      print('Error in GameProvider: $e');
    } finally {
      _isLoadingFirebaseCardSets = false;
      notifyListeners();
    }
  }

  // Get translated Firebase card sets for a specific language
  Future<List<CardSet>> getTranslatedFirebaseCardSets(
    String languageCode,
    Function(String, [List<String>?]) translateFunction,
  ) async {
    // For English, return original card sets
    if (languageCode == 'en') {
      return _firebaseCardSets
          .map((adminCardSet) => _convertAdminCardSetToCardSet(adminCardSet))
          .toList();
    }

    // Check if we have cached translations for this language
    if (_translatedFirebaseCardSets.containsKey(languageCode)) {
      return _translatedFirebaseCardSets[languageCode]!;
    }

    // Translate and cache
    List<CardSet> translatedCardSets = [];

    for (var adminCardSet in _firebaseCardSets) {
      // Translate card set name
      String translatedName =
          await _translationService.translateText(
            adminCardSet.name,
            languageCode,
          ) ??
          adminCardSet.name;

      // Translate cards
      List<GameCard> translatedCards = [];
      for (var card in adminCardSet.cards) {
        String translatedCardName =
            await _translationService.translateText(card.name, languageCode) ??
            card.name;

        String translatedDescription =
            await _translationService.translateText(
              card.description,
              languageCode,
            ) ??
            card.description;

        // IMPORTANT: Properly set isFromFirebase flag for translated cards
        translatedCards.add(
          GameCard(
            id: card.id,
            name: translatedCardName,
            description: translatedDescription,
            emoji: card.image, // This is the image URL from Firebase
            isFromFirebase: true, // This is crucial for proper image handling
          ),
        );
      }

      translatedCardSets.add(
        CardSet(
          id: 'firebase_${adminCardSet.name.toLowerCase().replaceAll(' ', '_')}',
          name: translatedName,
          cards: translatedCards,
          isCustom: false,
          icon: adminCardSet.image, // This is the image URL from Firebase
          isFromFirebase: true,
        ),
      );
    }

    // Cache the translations
    _translatedFirebaseCardSets[languageCode] = translatedCardSets;

    return translatedCardSets;
  }

  // Get translated card set by ID (for preview and game screens)
  Future<CardSet?> getTranslatedCardSet(
    String cardSetId,
    String languageCode,
  ) async {
    print(
      'Getting translated card set for ID: $cardSetId, language: $languageCode',
    );

    // PRIORITY 1: Check if it's a Firebase card set first (they have firebase_ prefix)
    if (cardSetId.startsWith('firebase_')) {
      print('Checking Firebase card sets for ID: $cardSetId');
      final translatedFirebaseCardSets = await getTranslatedFirebaseCardSets(
        languageCode,
        (key, [params]) => key,
      );

      final firebaseCardSet =
          translatedFirebaseCardSets
              .where((set) => set.id == cardSetId)
              .firstOrNull;

      if (firebaseCardSet != null) {
        print('Found Firebase card set: ${firebaseCardSet.name}');
        print('Cards in translated set:');
        for (int i = 0; i < firebaseCardSet.cards.length; i++) {
          final card = firebaseCardSet.cards[i];
          print('  Card $i: ${card.name} (ID: ${card.id}) - ${card.emoji}');
        }
        return firebaseCardSet;
      }
    }

    // PRIORITY 2: Check if it's a custom card set
    final customCardSet =
        _customCardSets.where((set) => set.id == cardSetId).firstOrNull;
    if (customCardSet != null) {
      print('Found custom card set: ${customCardSet.name}');
      // For custom card sets, translate the names and descriptions
      if (languageCode == 'en') {
        return customCardSet;
      }

      // Translate custom card set
      String translatedName =
          await _translationService.translateText(
            customCardSet.name,
            languageCode,
          ) ??
          customCardSet.name;

      List<GameCard> translatedCards = [];
      for (var card in customCardSet.cards) {
        String translatedCardName =
            await _translationService.translateText(card.name, languageCode) ??
            card.name;

        String translatedDescription =
            await _translationService.translateText(
              card.description,
              languageCode,
            ) ??
            card.description;

        translatedCards.add(
          GameCard(
            id: card.id,
            name: translatedCardName,
            description: translatedDescription,
            emoji: card.emoji,
            isFromFirebase: false, // Custom cards are not from Firebase
          ),
        );
      }

      return CardSet(
        id: customCardSet.id,
        name: translatedName,
        cards: translatedCards,
        isCustom: customCardSet.isCustom,
        icon: customCardSet.icon,
        isFromFirebase: customCardSet.isFromFirebase,
      );
    }

    // PRIORITY 3: Check if it's a default card set
    final defaultCardSet =
        _cardSets.where((set) => set.id == cardSetId).firstOrNull;
    if (defaultCardSet != null) {
      print('Found default card set: ${defaultCardSet.name}');
      // For default card sets, translate using the translation service
      if (languageCode == 'en') {
        return defaultCardSet;
      }

      // Translate default card set
      String translatedName =
          await _translationService.translateText(
            defaultCardSet.name,
            languageCode,
          ) ??
          defaultCardSet.name;

      List<GameCard> translatedCards = [];
      for (var card in defaultCardSet.cards) {
        String translatedCardName =
            await _translationService.translateText(card.name, languageCode) ??
            card.name;

        String translatedDescription =
            await _translationService.translateText(
              card.description,
              languageCode,
            ) ??
            card.description;

        translatedCards.add(
          GameCard(
            id: card.id,
            name: translatedCardName,
            description: translatedDescription,
            emoji: card.emoji,
            isFromFirebase: false, // Default cards are not from Firebase
          ),
        );
      }

      return CardSet(
        id: defaultCardSet.id,
        name: translatedName,
        cards: translatedCards,
        isCustom: defaultCardSet.isCustom,
        icon: defaultCardSet.icon,
        isFromFirebase: defaultCardSet.isFromFirebase,
      );
    }

    print('Card set not found for ID: $cardSetId');
    return null;
  }

  CardSet _convertAdminCardSetToCardSet(AdminCardSetModel adminCardSet) {
    print('Converting admin card set: ${adminCardSet.name}');

    final convertedCards =
        adminCardSet.cards.map((card) {
          print('Converting card: ${card.name}, image: ${card.image}');
          return GameCard(
            id: card.id,
            name: card.name,
            description: card.description,
            emoji: card.image, // This should be the image URL from Firebase
            isFromFirebase: true, // This is crucial!
          );
        }).toList();

    print('Converted cards:');
    for (int i = 0; i < convertedCards.length; i++) {
      final card = convertedCards[i];
      print('  Card $i: ${card.name} (ID: ${card.id}) - ${card.emoji}');
    }

    return CardSet(
      id: 'firebase_${adminCardSet.name.toLowerCase().replaceAll(' ', '_')}', // Add firebase_ prefix
      name: adminCardSet.name,
      cards: convertedCards,
      isCustom: false,
      icon: adminCardSet.image, // This should be the image URL from Firebase
      isFromFirebase: true,
    );
  }

  // Clear translation cache when language changes
  void clearTranslationCache() {
    _translatedFirebaseCardSets.clear();
  }

  // Add a new method to get all translated card sets
  Future<List<CardSet>> getAllTranslatedCardSets(String languageCode) async {
    List<CardSet> allSets = [];

    // Add default card sets (translated)
    if (languageCode == 'en') {
      allSets.addAll(_cardSets);
    } else {
      for (var cardSet in _cardSets) {
        final translatedSet = await getTranslatedCardSet(
          cardSet.id,
          languageCode,
        );
        if (translatedSet != null) {
          allSets.add(translatedSet);
        }
      }
    }

    // Add Firebase card sets (translated)
    final firebaseCardSets = await getTranslatedFirebaseCardSets(
      languageCode,
      (key, [params]) => key,
    );
    allSets.addAll(firebaseCardSets);

    // Add custom card sets (translated)
    if (languageCode == 'en') {
      allSets.addAll(_customCardSets);
    } else {
      for (var cardSet in _customCardSets) {
        final translatedSet = await getTranslatedCardSet(
          cardSet.id,
          languageCode,
        );
        if (translatedSet != null) {
          allSets.add(translatedSet);
        }
      }
    }

    return allSets;
  }

  // Cache images for Firebase card sets
  Future<void> cacheFirebaseImages() async {
    try {
      print('Starting to cache Firebase images...');

      // Cache images for all Firebase card sets
      for (var adminCardSet in _firebaseCardSets) {
        // Cache card set icon
        if (adminCardSet.image.isNotEmpty) {
          print('Caching card set icon: ${adminCardSet.image}');
          await _imageCacheService.cacheImage(adminCardSet.image);
        }

        // Cache card images
        for (var card in adminCardSet.cards) {
          if (card.image.isNotEmpty) {
            print('Caching card image: ${card.image}');
            await _imageCacheService.cacheImage(card.image);
          }
        }
      }

      print('Image caching completed');
    } catch (e) {
      print('Error caching images: $e');
    }
  }

  // Get local image path for a URL
  Future<String?> getLocalImagePath(String imageUrl) async {
    if (!imageUrl.startsWith('http')) return null;

    try {
      // First check if we have it cached
      String? localPath = await _imageCacheService.getCachedImagePath(imageUrl);

      // If not cached and we're online, try to cache it
      localPath ??= await _imageCacheService.cacheImage(imageUrl);

      return localPath;
    } catch (e) {
      print('Error getting local image path: $e');
      return null;
    }
  }
}
