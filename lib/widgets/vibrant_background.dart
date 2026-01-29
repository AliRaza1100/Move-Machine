import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class VibrantBackground extends StatelessWidget {
  final Widget child;

  const VibrantBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF9C4DFF), // Vibrant purple
            Color(0xFFB388FF), // Light purple
          ],
        ),
      ),
      child: Stack(
        children: [
          // Floating gradient shapes
          Positioned(
            top: 50,
            left: -30,
            child: _buildFloatingShape(
                  size: 120,
                  colors: [
                    Colors.white.withOpacity(0.1),
                    Colors.white.withOpacity(0.05),
                  ],
                )
                .animate(onPlay: (controller) => controller.repeat())
                .moveY(
                  begin: 0,
                  end: 20,
                  duration: 3.seconds,
                  curve: Curves.easeInOut,
                )
                .then()
                .moveY(
                  begin: 20,
                  end: 0,
                  duration: 3.seconds,
                  curve: Curves.easeInOut,
                ),
          ),

          Positioned(
            top: 200,
            right: -40,
            child: _buildFloatingShape(
                  size: 80,
                  colors: [
                    Colors.pink.withOpacity(0.2),
                    Colors.pink.withOpacity(0.1),
                  ],
                )
                .animate(onPlay: (controller) => controller.repeat())
                .moveX(
                  begin: 0,
                  end: -15,
                  duration: 4.seconds,
                  curve: Curves.easeInOut,
                )
                .then()
                .moveX(
                  begin: -15,
                  end: 0,
                  duration: 4.seconds,
                  curve: Curves.easeInOut,
                ),
          ),

          Positioned(
            bottom: 150,
            left: -20,
            child: _buildFloatingShape(
                  size: 100,
                  colors: [
                    Colors.cyan.withOpacity(0.15),
                    Colors.cyan.withOpacity(0.08),
                  ],
                )
                .animate(onPlay: (controller) => controller.repeat())
                .rotate(begin: 0, end: 1, duration: 8.seconds),
          ),

          Positioned(
            top: 300,
            left: 50,
            child: _buildFloatingShape(
                  size: 60,
                  colors: [
                    Colors.yellow.withOpacity(0.2),
                    Colors.yellow.withOpacity(0.1),
                  ],
                )
                .animate(onPlay: (controller) => controller.repeat())
                .scale(
                  begin: const Offset(1, 1),
                  end: const Offset(1.2, 1.2),
                  duration: 2.5.seconds,
                  curve: Curves.easeInOut,
                )
                .then()
                .scale(
                  begin: const Offset(1.2, 1.2),
                  end: const Offset(1, 1),
                  duration: 2.5.seconds,
                  curve: Curves.easeInOut,
                ),
          ),

          Positioned(
            bottom: 300,
            right: 30,
            child: _buildFloatingShape(
                  size: 90,
                  colors: [
                    Colors.orange.withOpacity(0.15),
                    Colors.orange.withOpacity(0.08),
                  ],
                )
                .animate(onPlay: (controller) => controller.repeat())
                .moveY(
                  begin: 0,
                  end: -25,
                  duration: 3.5.seconds,
                  curve: Curves.easeInOut,
                )
                .then()
                .moveY(
                  begin: -25,
                  end: 0,
                  duration: 3.5.seconds,
                  curve: Curves.easeInOut,
                ),
          ),

          // Main content
          child,
        ],
      ),
    );
  }

  Widget _buildFloatingShape({
    required double size,
    required List<Color> colors,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: RadialGradient(colors: colors, stops: const [0.0, 1.0]),
        shape: BoxShape.circle,
      ),
    );
  }
}
