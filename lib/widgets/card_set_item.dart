import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:move_machine/models/card_set.dart';
import 'package:move_machine/widgets/cached_network_image_widget.dart';

class CardSetItem extends StatelessWidget {
  final CardSet cardSet;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool isCustom;

  const CardSetItem({
    super.key,
    required this.cardSet,
    required this.onTap,
    this.onEdit,
    this.onDelete,
    this.isCustom = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child:
          Container(
                width: 300,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _getGradientColors(cardSet.name),
                  ),
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _getPrimaryColor(cardSet.name).withOpacity(0.5),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Card set icon - handle both image URL and emoji
                          _buildCardSetIcon()
                              .animate(
                                onPlay: (controller) => controller.repeat(),
                              )
                              .scale(
                                begin: const Offset(1, 1),
                                end: const Offset(1.1, 1.1),
                                duration: 1.5.seconds,
                              )
                              .then()
                              .scale(
                                begin: const Offset(1.1, 1.1),
                                end: const Offset(1, 1),
                                duration: 1.5.seconds,
                              ),

                          const SizedBox(height: 12),

                          // Card set name
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              cardSet.name,
                              style: GoogleFonts.fredoka(
                                fontSize: 18,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isCustom && onEdit != null)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: onEdit,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit,
                              size: 18,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ),
                    if (isCustom && onDelete != null)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: GestureDetector(
                          onTap: onDelete,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.delete,
                              size: 18,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              )
              .animate()
              .fadeIn(duration: 0.5.seconds)
              .scale(
                begin: const Offset(0.9, 0.9),
                end: const Offset(1, 1),
                duration: 0.5.seconds,
                curve: Curves.easeOutBack,
              ),
    );
  }

  Widget _buildCardSetIcon() {
    if (cardSet.hasImageIcon) {
      // Use cached network image widget for Firebase images
      return CachedNetworkImageWidget(
        imageUrl: cardSet.icon!,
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
      // Display emoji for custom sets
      return Text(cardSet.emojiIcon, style: const TextStyle(fontSize: 48));
    }
  }

  Color _getPrimaryColor(String name) {
    switch (name) {
      case 'Dance Moves':
        return const Color(0xFFFF4D6D); // Pink
      case 'Adult':
        return const Color(0xFFFF9E00); // Orange
      case 'Handshake':
        return const Color(0xFF06D6A0); // Teal
      case 'Crazy Animals':
        return const Color(0xFF118AB2); // Blue
      default:
        return const Color(0xFF6A11CB); // Purple
    }
  }

  List<Color> _getGradientColors(String name) {
    switch (name) {
      case 'Dance Moves':
        return [
          const Color(0xFFFF4D6D),
          const Color(0xFFFF8A8A),
        ]; // Pink gradient
      case 'Adult':
        return [
          const Color(0xFFFF9E00),
          const Color(0xFFFFCA80),
        ]; // Orange gradient
      case 'Handshake':
        return [
          const Color(0xFF06D6A0),
          const Color(0xFF1DE9B6),
        ]; // Teal gradient
      case 'Crazy Animals':
        return [
          const Color(0xFF118AB2),
          const Color(0xFF4FC3F7),
        ]; // Blue gradient
      default:
        return [
          const Color(0xFF43A047), // Medium Green
          const Color(0xFF81C784), // Light Green
        ]; // Purple gradient
    }
  }
}
