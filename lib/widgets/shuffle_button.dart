import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/providers/localization_provider.dart';

class ShuffleButton extends StatelessWidget {
  final bool isAvailable;
  final int seconds;
  final VoidCallback onPressed;
  final LocalizationProvider localizationProvider;

  const ShuffleButton({
    super.key,
    required this.isAvailable,
    required this.seconds,
    required this.onPressed,
    required this.localizationProvider,
  });

  @override
  Widget build(BuildContext context) {
    final color = isAvailable ? AppTheme.successColor : AppTheme.errorColor;
    final progressValue = seconds / 10;

    return GestureDetector(
      onTap: isAvailable ? onPressed : null,
      child: Container(
            width: double.infinity,
            height: 70,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors:
                    isAvailable
                        ? [
                          AppTheme.successColor,
                          AppTheme.successColor.withGreen(180),
                        ]
                        : [
                          AppTheme.errorColor,
                          AppTheme.errorColor.withRed(180),
                        ],
              ),
              borderRadius: BorderRadius.circular(35),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.5),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Stack(
              children: [
                // Progress indicator
                ClipRRect(
                  borderRadius: BorderRadius.circular(33),
                  child: LinearProgressIndicator(
                    value: progressValue,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withOpacity(0.2),
                    ),
                    minHeight: 66,
                  ),
                ),

                // Button content
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shuffle, color: Colors.white, size: 30)
                          .animate(
                            onPlay:
                                (controller) =>
                                    isAvailable
                                        ? controller.repeat()
                                        : controller.stop(),
                          )
                          .rotate(duration: 1.5.seconds, begin: 0, end: 1),
                      const SizedBox(width: 12),
                      Text(
                        isAvailable
                            ? localizationProvider.translate('shuffle')
                            : localizationProvider.translate('wait_seconds', [
                              '${10 - seconds}',
                            ]),
                        style: GoogleFonts.fredoka(
                          color: Colors.white,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
          .animate(
            onPlay:
                (controller) =>
                    isAvailable ? controller.repeat() : controller.stop(),
          )
          .shimmer(duration: 2.seconds, color: Colors.white.withOpacity(0.2)),
    );
  }
}
