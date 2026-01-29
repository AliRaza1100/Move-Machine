import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:move_machine/models/card_set.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/providers/game_provider.dart';
import 'package:move_machine/widgets/card_set_item.dart';
import 'package:move_machine/widgets/vibrant_background.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/services/sound_service.dart';
import 'package:move_machine/providers/localization_provider.dart';
import 'package:move_machine/widgets/edit_card_set_dialog.dart';

class CardSelectionScreen extends StatefulWidget {
  const CardSelectionScreen({super.key});

  @override
  State<CardSelectionScreen> createState() => _CardSelectionScreenState();
}

class _CardSelectionScreenState extends State<CardSelectionScreen> {
  bool _isLoading = true;
  final SoundService _soundService = SoundService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    await Future.wait([
      gameProvider.loadCustomCardSets(),
      gameProvider.fetchFirebaseCardSets(),
    ]);
    setState(() {
      _isLoading = false;
    });
  }

  void _showEditCardSetDialog(CardSet cardSet) {
    showDialog(
      context: context,
      builder: (context) => EditCardSetDialog(
        cardSet: cardSet,
        onSave: (updatedCardSet) async {
          final gameProvider = Provider.of<GameProvider>(
            context,
            listen: false,
          );
          await gameProvider.updateCardSet(updatedCardSet);
          await _soundService.playSuccess();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  Provider.of<LocalizationProvider>(
                    context,
                    listen: false,
                  ).translate('card_set_updated'),
                  style: TextStyle(
                    fontFamily: "ComicNeue",
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: AppTheme.successColor,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<GameProvider, LocalizationProvider>(
      builder: (context, gameProvider, localizationProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              localizationProvider.translate('choose_cards'),
              style: TextStyle(fontFamily: "Fredoka", fontSize: 24),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                await _soundService.playNavigate();
                await _soundService.lightVibration();
                context.pop();
              },
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          extendBodyBehindAppBar: true,
          body: VibrantBackground(
            child: SafeArea(
              child: _isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            color: AppTheme.accentColor,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            localizationProvider.translate('loading'),
                            style: TextStyle(
                              fontFamily: "Fredoka",
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                                child: Text(
                                  localizationProvider.translate(
                                    'select_card_set',
                                  ),
                                  style: TextStyle(
                                    fontFamily: "Fredoka",
                                    fontSize: 22,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                              .animate()
                              .fadeIn(duration: 0.5.seconds)
                              .slideY(
                                begin: -0.2,
                                end: 0,
                                duration: 0.5.seconds,
                              ),
                          const SizedBox(height: 16),

                          // Show Firebase error if any
                          if (gameProvider.firebaseError.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: AppTheme.errorColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.errorColor),
                              ),
                              child: Text(
                                '${localizationProvider.translate('using_offline_data')}: ${gameProvider.firebaseError}',
                                style: TextStyle(
                                  fontFamily: "ComicNeue",
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),

                          // Add default card sets section before Firebase card sets
                          if (gameProvider.firebaseCardSets.isEmpty) ...[
                            FutureBuilder<List<CardSet>>(
                              future: _getTranslatedDefaultCardSets(
                                localizationProvider.currentLanguageCode,
                              ),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Center(
                                    child: CircularProgressIndicator(
                                      color: AppTheme.accentColor,
                                    ),
                                  );
                                }

                                final defaultCardSets = snapshot.data ?? [];

                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 16,
                                        mainAxisSpacing: 16,
                                        childAspectRatio: 1.0,
                                      ),
                                  itemCount: defaultCardSets.length,
                                  itemBuilder: (context, index) {
                                    final cardSet = defaultCardSets[index];
                                    return CardSetItem(
                                      cardSet: cardSet,
                                      onTap: () async {
                                        await _soundService.playButtonTap();
                                        await _soundService
                                            .selectionVibration();
                                        gameProvider.selectCardSet(cardSet.id);
                                        context.push('/card-preview');
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 24),
                          ],

                          // Firebase Card Sets
                          if (gameProvider.firebaseCardSets.isNotEmpty) ...[
                            // Text(
                            //   localizationProvider.translate(
                            //     'firebase_card_sets',
                            //   ),
                            //   style: TextStyle(
                            //     fontFamily: "Fredoka",
                            //     fontSize: 22,
                            //     color: Colors.white,
                            //   ),
                            // ),
                            // const SizedBox(height: 16),
                            FutureBuilder<List<CardSet>>(
                              future: gameProvider
                                  .getTranslatedFirebaseCardSets(
                                    localizationProvider.currentLanguageCode,
                                    localizationProvider.translate,
                                  ),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Center(
                                    child: CircularProgressIndicator(
                                      color: AppTheme.accentColor,
                                    ),
                                  );
                                }

                                final firebaseCardSets = snapshot.data ?? [];

                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 16,
                                        mainAxisSpacing: 16,
                                        childAspectRatio: 1.0,
                                      ),
                                  itemCount: firebaseCardSets.length,
                                  itemBuilder: (context, index) {
                                    final cardSet = firebaseCardSets[index];
                                    return CardSetItem(
                                      cardSet: cardSet,
                                      onTap: () async {
                                        await _soundService.playButtonTap();
                                        await _soundService
                                            .selectionVibration();
                                        gameProvider.selectCardSet(cardSet.id);
                                        context.push('/card-preview');
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: 24),
                          ],

                          // Custom Card Sets
                          Center(
                            child:
                                Text(
                                      localizationProvider.translate(
                                        'your_custom_sets',
                                      ),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: "Fredoka",
                                        fontSize: 22,
                                        color: Colors.white,
                                      ),
                                    )
                                    .animate()
                                    .fadeIn(
                                      duration: 0.5.seconds,
                                      delay: 0.2.seconds,
                                    )
                                    .slideY(
                                      begin: -0.2,
                                      end: 0,
                                      duration: 0.5.seconds,
                                    ),
                          ),
                          const SizedBox(height: 16),
                          gameProvider.customCardSets.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 24,
                                  ),
                                  child: Text(
                                    localizationProvider.translate(
                                      'no_custom_sets',
                                    ),
                                    style: TextStyle(
                                      fontFamily: "ComicNeue",
                                      fontSize: 16,
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                  ),
                                )
                              : GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 16,
                                        mainAxisSpacing: 16,
                                        childAspectRatio: 1.0,
                                      ),
                                  itemCount: gameProvider.customCardSets.length,
                                  itemBuilder: (context, index) {
                                    final cardSet =
                                        gameProvider.customCardSets[index];
                                    return CardSetItem(
                                      cardSet: cardSet,
                                      onTap: () async {
                                        await _soundService.playButtonTap();
                                        await _soundService
                                            .selectionVibration();
                                        gameProvider.selectCardSet(cardSet.id);
                                        context.push('/card-preview');
                                      },
                                      onEdit: () async {
                                        await _soundService.playButtonTap();
                                        await _soundService.lightVibration();
                                        _showEditCardSetDialog(cardSet);
                                      },
                                      onDelete: () async {
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            backgroundColor: AppTheme.cardColor,
                                            title: Text(
                                              localizationProvider.translate(
                                                'delete_card_set',
                                              ),
                                              style: const TextStyle(
                                                fontFamily: "Fredoka",
                                                color: Colors.white,
                                              ),
                                            ),
                                            content: Text(
                                              '${localizationProvider.translate('delete_confirmation')} "${cardSet.name}"?',
                                              style: const TextStyle(
                                                fontFamily: "ComicNeue",
                                                color: Colors.white,
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () async {
                                                  await _soundService
                                                      .playButtonTap();
                                                  Navigator.of(
                                                    context,
                                                  ).pop(false);
                                                },
                                                child: Text(
                                                  localizationProvider
                                                      .translate('cancel'),
                                                  style: const TextStyle(
                                                    fontFamily: "ComicNeue",
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                              TextButton(
                                                onPressed: () async {
                                                  await _soundService
                                                      .playError();
                                                  Navigator.of(
                                                    context,
                                                  ).pop(true);
                                                },
                                                child: Text(
                                                  localizationProvider
                                                      .translate('delete'),
                                                  style: const TextStyle(
                                                    fontFamily: "ComicNeue",
                                                    color: Colors.red,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );

                                        if (confirm == true) {
                                          await gameProvider.deleteCardSet(
                                            cardSet.id,
                                          );
                                          await _soundService.playError();
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                '${localizationProvider.translate('deleted_message')} "${cardSet.name}"',
                                                style: const TextStyle(
                                                  fontFamily: "ComicNeue",
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              backgroundColor:
                                                  AppTheme.errorColor,
                                              behavior:
                                                  SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                      isCustom: true,
                                    );
                                  },
                                ),
                        ],
                      ),
                    ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(16.0),
            child:
                SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await _soundService.playButtonTap();
                          await _soundService.mediumVibration();
                          context.push('/create-set');
                        },
                        icon: const Icon(Icons.add, size: 28),
                        label: Text(
                          localizationProvider.translate('create_new_set'),
                          style: TextStyle(fontFamily: "Fredoka", fontSize: 18),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(
                            color: AppTheme.accentColor,
                            width: 3,
                          ),
                        ),
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 0.5.seconds, delay: 0.4.seconds)
                    .slideY(begin: 0.2, end: 0, duration: 0.5.seconds),
          ),
        );
      },
    );
  }

  Future<List<CardSet>> _getTranslatedDefaultCardSets(
    String languageCode,
  ) async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    List<CardSet> translatedSets = [];

    for (var cardSet in gameProvider.cardSets) {
      final translatedSet = await gameProvider.getTranslatedCardSet(
        cardSet.id,
        languageCode,
      );
      if (translatedSet != null) {
        translatedSets.add(translatedSet);
      }
    }

    return translatedSets;
  }
}
