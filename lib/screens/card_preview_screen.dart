import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/providers/game_provider.dart';
import 'package:move_machine/models/card_set.dart';
import 'package:move_machine/widgets/vibrant_background.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/providers/localization_provider.dart';
import 'package:move_machine/widgets/cached_network_image_widget.dart';

class CardPreviewScreen extends StatelessWidget {
  const CardPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<GameProvider, LocalizationProvider>(
      builder: (context, gameProvider, localizationProvider, child) {
        final selectedCardSetId = gameProvider.selectedCardSet?.id;

        if (selectedCardSetId == null) {
          return Scaffold(
            body: Center(
              child: Text(
                localizationProvider.translate('no_card_set_selected'),
                style: TextStyle(
                  fontFamily: "ComicNeue",
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
            ),
          );
        }

        return FutureBuilder<CardSet?>(
          future: gameProvider.getTranslatedCardSet(
            selectedCardSetId,
            localizationProvider.currentLanguageCode,
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(
                body: Center(
                  child: CircularProgressIndicator(color: AppTheme.accentColor),
                ),
              );
            }

            final selectedCardSet = snapshot.data;
            if (selectedCardSet == null) {
              return Scaffold(
                body: Center(
                  child: Text(
                    localizationProvider.translate('no_card_set_selected'),
                    style: TextStyle(
                      fontFamily: "ComicNeue",
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            }

            return Scaffold(
              appBar: AppBar(
                title: Text(
                  selectedCardSet.name,
                  style: TextStyle(fontFamily: "Fredoka", fontSize: 24),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.pop(),
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
              ),
              extendBodyBehindAppBar: true,
              body: VibrantBackground(
                child: SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24.0),
                        child: Center(
                          child:
                              Text(
                                    localizationProvider.translate(
                                      'tap_card_description',
                                    ),
                                    style: TextStyle(
                                      fontFamily: "Fredoka",
                                      fontSize: 22,
                                      color: Colors.white,
                                    ),
                                  )
                                  .animate()
                                  .fadeIn(duration: 0.5.seconds)
                                  .slideY(
                                    begin: -0.2,
                                    end: 0,
                                    duration: 0.5.seconds,
                                  ),
                        ),
                      ),

                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 1,
                                ),
                            itemCount: selectedCardSet.cards.length,
                            itemBuilder: (context, index) {
                              final card = selectedCardSet.cards[index];
                              return _buildCardPreviewItem(
                                context,
                                card,
                                index,
                                localizationProvider,
                              );
                            },
                          ),
                        ),
                      ),

                      // Start Game Button
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child:
                            SizedBox(
                                  width: double.infinity,
                                  height: 65,
                                  child: ElevatedButton(
                                    onPressed: () => context.push('/countdown'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(
                                        0xFFFF4D6D,
                                      ), // Bright pink
                                      foregroundColor: Colors.white,
                                      elevation: 8,
                                      shadowColor: const Color(
                                        0xFFFF4D6D,
                                      ).withOpacity(0.5),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: Text(
                                      localizationProvider.translate('start'),
                                      style: TextStyle(
                                        fontFamily: "Fredoka",
                                        fontSize: 24,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                )
                                .animate()
                                .fadeIn(
                                  duration: 0.5.seconds,
                                  delay: 0.4.seconds,
                                )
                                .slideY(
                                  begin: 0.2,
                                  end: 0,
                                  duration: 0.5.seconds,
                                ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCardPreviewItem(
    BuildContext context,
    GameCard card,
    int index,
    LocalizationProvider localizationProvider,
  ) {
    return GestureDetector(
      onTap: () {
        log(card.emoji);

        _showCardDetail(context, card, localizationProvider);
      },
      child:
          Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _getGradientColors(index),
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _getPrimaryColor(index).withOpacity(0.5),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Handle both image URL and emoji
                    _buildCardIcon(card),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: FittedBox(
                        child: Text(
                          card.name,
                          style: TextStyle(
                            fontFamily: "Fredoka",
                            fontSize: 16,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              )
              .animate()
              .fadeIn(duration: 0.5.seconds, delay: (index * 0.1).seconds)
              .scale(
                begin: const Offset(0.9, 0.9),
                end: const Offset(1, 1),
                duration: 0.5.seconds,
                curve: Curves.easeOutBack,
              ),
    );
  }

  Widget _buildCardIcon(GameCard card) {
    if (card.hasImageEmoji) {
      // Use cached network image widget for Firebase images
      return CachedNetworkImageWidget(
        imageUrl: card.emoji,
        width: double.infinity, // full width
        height: 120,
        fit: BoxFit.contain,
        placeholder: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Loading...',
                style: TextStyle(
                  fontFamily: "ComicNeue",
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
        errorWidget: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('🎮', style: const TextStyle(fontSize: 80)),
              const SizedBox(height: 8),
              Text(
                'Image not available',
                style: TextStyle(
                  fontFamily: "ComicNeue",
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      // Display emoji for custom cards
      return Text(card.emoji, style: const TextStyle(fontSize: 80));
    }
  }

  void _showCardDetail(
    BuildContext context,
    GameCard card,
    LocalizationProvider localizationProvider,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          width: double.maxFinite,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF9747FF), // Vibrant purple
                Color(0xFF8C61FF), // Medium purple
              ],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                // Handle both image URL and emoji in modal
                _buildModalCardIcon(card),
                const SizedBox(height: 16),
                Text(
                  card.name,
                  style: TextStyle(
                    fontFamily: "Bangers",
                    fontSize: 32,
                    color: AppTheme.accentColor,
                    letterSpacing: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  card.description,
                  style: TextStyle(
                    fontFamily: "ComicNeue",
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModalCardIcon(GameCard card) {
    if (card.hasImageEmoji) {
      // Use cached network image widget for Firebase images
      return CachedNetworkImageWidget(
        imageUrl: card.emoji,
        width: double.infinity, // full width
        height: 100,
        fit: BoxFit.contain,
        placeholder: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Loading...',
                style: TextStyle(
                  fontFamily: "ComicNeue",
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
        errorWidget: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('🎮', style: const TextStyle(fontSize: 80)),
              const SizedBox(height: 8),
              Text(
                'Image not available',
                style: TextStyle(
                  fontFamily: "ComicNeue",
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      // Display emoji for custom cards
      return Text(card.emoji, style: const TextStyle(fontSize: 80));
    }
  }

  Color _getPrimaryColor(int index) {
    final colors = [
      const Color(0xFFFF4D6D), // Pink
      const Color(0xFF06D6A0), // Teal
      const Color(0xFFFF9E00), // Orange
      const Color(0xFF118AB2), // Blue
    ];
    return colors[index % colors.length];
  }

  List<Color> _getGradientColors(int index) {
    final gradients = [
      [const Color(0xFFFF4D6D), const Color(0xFFFF8A8A)], // Pink gradient
      [const Color(0xFF06D6A0), const Color(0xFF1DE9B6)], // Teal gradient
      [const Color(0xFFFF9E00), const Color(0xFFFFCA80)], // Orange gradient
      [const Color(0xFF118AB2), const Color(0xFF4FC3F7)], // Blue gradient
    ];
    return gradients[index % gradients.length];
  }
}
