import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:move_machine/widgets/vibrant_background.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/providers/game_provider.dart';
import 'package:move_machine/widgets/game_card_widget.dart';
import 'package:move_machine/widgets/shuffle_button.dart';
import 'package:move_machine/services/sound_service.dart';
import 'dart:async';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/providers/localization_provider.dart';
import 'package:move_machine/models/card_set.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  Timer? _shuffleTimer;
  late AnimationController _cardAnimationController;
  final SoundService _soundService = SoundService();

  // Cache the translated card set to prevent rebuilds
  CardSet? _cachedTranslatedCardSet;
  String? _cachedLanguageCode;
  String? _cachedCardSetId;

  @override
  void initState() {
    super.initState();
    _cardAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final gameProvider = Provider.of<GameProvider>(context, listen: false);
      gameProvider.startShuffleTimer();
      _startShuffleTimer();

      // Play game start sound
      _soundService.playGameStart();

      // Load translated card set once
      _loadTranslatedCardSet();
    });
  }

  Future<void> _loadTranslatedCardSet() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final localizationProvider = Provider.of<LocalizationProvider>(
      context,
      listen: false,
    );
    final gameSession = gameProvider.currentGameSession;

    if (gameSession != null) {
      final translatedCardSet = await gameProvider.getTranslatedCardSet(
        gameSession.selectedCardSet.id,
        localizationProvider.currentLanguageCode,
      );

      if (mounted) {
        setState(() {
          _cachedTranslatedCardSet = translatedCardSet;
          _cachedLanguageCode = localizationProvider.currentLanguageCode;
          _cachedCardSetId = gameSession.selectedCardSet.id;
        });
      }
    }
  }

  void _startShuffleTimer() {
    _shuffleTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final gameProvider = Provider.of<GameProvider>(context, listen: false);
      gameProvider.updateShuffleTimer();

      if (mounted && gameProvider.currentGameSession?.isGameCompleted == true) {
        _shuffleTimer?.cancel();
        _navigateToResultWithSound();
      }
    });
  }

  // New method to handle navigation with sound
  Future<void> _navigateToResultWithSound() async {
    await _soundService.playGameComplete();

    if (mounted) {
      context.go('/result');
    }
  }

  @override
  void dispose() {
    _shuffleTimer?.cancel();
    _cardAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<GameProvider, LocalizationProvider>(
      builder: (context, gameProvider, localizationProvider, child) {
        final gameSession = gameProvider.currentGameSession;

        if (gameSession == null) {
          return Scaffold(
            body: Center(
              child: Text(
                localizationProvider.translate('no_active_game'),
                style: TextStyle(
                  fontFamily: "ComicNeue",
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
            ),
          );
        }

        // Check if we need to reload the translated card set
        final needsReload =
            _cachedTranslatedCardSet == null ||
            _cachedLanguageCode != localizationProvider.currentLanguageCode ||
            _cachedCardSetId != gameSession.selectedCardSet.id;

        if (needsReload) {
          // Load translated card set asynchronously without blocking the UI
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _loadTranslatedCardSet();
          });

          // Show loading indicator only if we don't have any cached data
          if (_cachedTranslatedCardSet == null) {
            return Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: AppTheme.accentColor),
              ),
            );
          }
        }

        final translatedCardSet =
            _cachedTranslatedCardSet ?? gameSession.selectedCardSet;

        // Get the current card from the game session
        final originalCard = gameSession.currentCard.card;

        print('=== GAME SCREEN CARD MATCHING DEBUG ===');
        print('Current card index: ${gameSession.currentCardIndex}');
        print('Original card: ${originalCard.name} (ID: ${originalCard.id})');
        print('Original card emoji: ${originalCard.emoji}');
        print('Original card isFromFirebase: ${originalCard.isFromFirebase}');
        print(
          'Translated card set has ${translatedCardSet.cards.length} cards',
        );

        // Find the corresponding translated card
        // The key insight: we need to match by the original card's position in the original card set
        GameCard translatedCard = originalCard;

        // Find the index of the original card in the original card set
        final originalCardIndex = gameSession.selectedCardSet.cards.indexWhere(
          (card) => card.id == originalCard.id,
        );

        print('Original card index in card set: $originalCardIndex');

        if (originalCardIndex >= 0 &&
            originalCardIndex < translatedCardSet.cards.length) {
          translatedCard = translatedCardSet.cards[originalCardIndex];
          print('Found translated card by index: ${translatedCard.name}');
          print('Translated card ID: ${translatedCard.id}');
          print('Translated card emoji: ${translatedCard.emoji}');
          print(
            'Translated card isFromFirebase: ${translatedCard.isFromFirebase}',
          );
        } else {
          // Fallback: try to match by ID
          try {
            translatedCard = translatedCardSet.cards.firstWhere(
              (card) => card.id == originalCard.id,
            );
            print('Found translated card by ID: ${translatedCard.name}');
          } catch (e) {
            // Last resort: use original card
            translatedCard = originalCard;
            print('Using original card as fallback: ${translatedCard.name}');
          }
        }

        print('Final translated card: ${translatedCard.name}');
        print('Final translated card emoji: ${translatedCard.emoji}');
        print(
          'Final translated card isFromFirebase: ${translatedCard.isFromFirebase}',
        );
        print(
          'Final translated card hasImageEmoji: ${translatedCard.hasImageEmoji}',
        );
        print('=======================================');

        final cardProgress =
            '${gameSession.cardsCompleted + 1}/${gameSession.gameCards.length}';

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: Text(
              localizationProvider.translate('game'),
              style: TextStyle(fontFamily: "Fredoka", fontSize: 24),
            ),
            leading: IconButton(
              icon: const Icon(Icons.home),
              onPressed: () async {
                await _soundService.playNavigate();
                await _soundService.lightVibration();
                // Show confirmation dialog
                final shouldExit = await showDialog<bool>(
                  context: context,
                  builder:
                      (context) => AlertDialog(
                        backgroundColor: AppTheme.cardColor,
                        title: Text(
                          localizationProvider.translate('exit_game'),
                          style: TextStyle(
                            fontFamily: "Fredoka",
                            color: Colors.white,
                          ),
                        ),
                        content: Text(
                          localizationProvider.translate(
                            'exit_game_confirmation',
                          ),
                          style: TextStyle(
                            fontFamily: "ComicNeue",
                            color: Colors.white,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: Text(
                              localizationProvider.translate('cancel'),
                              style: TextStyle(
                                fontFamily: "ComicNeue",
                                color: Colors.white,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: Text(
                              localizationProvider.translate('exit'),
                              style: TextStyle(
                                fontFamily: "ComicNeue",
                                color: AppTheme.errorColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                );

                if (shouldExit == true) {
                  final gameProvider = Provider.of<GameProvider>(
                    context,
                    listen: false,
                  );
                  gameProvider.resetGame();
                  context.go('/');
                }
              },
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: VibrantBackground(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isTablet = constraints.maxWidth > 600;
                  final cardHeight =
                      constraints.maxHeight * (isTablet ? 0.65 : 0.65);
                  final topSpacing = constraints.maxHeight * 0.05;

                  return Column(
                    children: [
                      // Progress indicator centered above the card
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              cardProgress,
                              style: const TextStyle(
                                fontFamily: "Fredoka",
                                fontSize: 24,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: topSpacing),

                      GestureDetector(
                        onTap: () async {
                          await _soundService.playCardComplete();
                          await _soundService.mediumVibration();

                          _cardAnimationController.forward().then((_) async {
                            gameProvider.completeCurrentCard();
                            _cardAnimationController.reset();

                            if (gameSession.isGameCompleted) {
                              await _navigateToResultWithSound();
                            }
                          });
                        },
                        child: SizedBox(
                          height: cardHeight,
                          child: AnimatedBuilder(
                            animation: _cardAnimationController,
                            builder: (context, child) {
                              return Transform(
                                alignment: Alignment.center,
                                transform:
                                    Matrix4.identity()
                                      ..setEntry(3, 2, 0.001)
                                      ..rotateY(
                                        _cardAnimationController.value * 3.14,
                                      ),
                                child: Opacity(
                                  opacity: 1 - _cardAnimationController.value,
                                  child: GameCardWidget(card: translatedCard),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: ShuffleButton(
                          isAvailable: gameProvider.isShuffleAvailable,
                          seconds: gameProvider.shuffleTimerSeconds,
                          localizationProvider: localizationProvider,
                          onPressed: () async {
                            if (gameProvider.isShuffleAvailable) {
                              await _soundService.playShuffle();
                              await _soundService.heavyVibration();

                              _cardAnimationController.forward().then((_) {
                                gameProvider.shuffleCards();
                                _cardAnimationController.reset();
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
