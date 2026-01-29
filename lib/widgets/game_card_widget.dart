import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:move_machine/models/card_set.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/widgets/cached_network_image_widget.dart';

class GameCardWidget extends StatelessWidget {
  final GameCard card;

  const GameCardWidget({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
          width: double.maxFinite,
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(
              0xFFFFE2C5,
            ), // changed from gradient to solid color
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withOpacity(0.5),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FittedBox(
                  child: Text(
                    card.name,
                    style: GoogleFonts.bangers(
                      fontSize: 46,
                      color: const Color(0xFF9C92D9), // changed font color here
                      letterSpacing: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ).animate(),
              // animation code unchanged
              const SizedBox(height: 24),
              _buildGameCardIcon(),
              // animation code unchanged
              const SizedBox(height: 24),
            ],
          ),
        )
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 3.seconds, delay: 1.seconds)
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.02, 1.02),
          duration: 2.seconds,
        )
        .then()
        .scale(
          begin: const Offset(1.02, 1.02),
          end: const Offset(1, 1),
          duration: 2.seconds,
        );
  }

  Widget _buildGameCardIcon() {
    if (card.hasImageEmoji) {
      log(card.emoji);
      // Use cached network image widget for Firebase images
      return CachedNetworkImageWidget(
        imageUrl: card.emoji,
        width: double.infinity, // full width
        height: 300, // adjust height as needed
        fit: BoxFit.contain, // scale to fill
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
      return Container(
        // width: 80,
        // height: 80,
        decoration: BoxDecoration(
          color: AppTheme.accentColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(card.emoji, style: const TextStyle(fontSize: 150)),
        ),
      );
    }
  }
}
