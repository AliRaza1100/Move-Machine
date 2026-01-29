import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/widgets/vibrant_background.dart';
import 'package:move_machine/services/sound_service.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/providers/localization_provider.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late ConfettiController _confettiController;
  final SoundService _soundService = SoundService();

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 10),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _confettiController.play();

      // Play game complete sound as a backup in case it didn't play during transition
      Future.delayed(const Duration(milliseconds: 100), () {
        _soundService.playGameComplete();
      });
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationProvider>(
      builder: (context, localizationProvider, child) {
        return Scaffold(
          body: VibrantBackground(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                            localizationProvider.translate('finish'),
                            style: TextStyle(
                              fontFamily: "Bangers",
                              fontSize: 72,
                              color: AppTheme.accentColor,
                              letterSpacing: 3,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.5),
                                  offset: const Offset(3, 3),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          )
                          .animate()
                          .scale(
                            begin: const Offset(0.5, 0.5),
                            end: const Offset(1.2, 1.2),
                            duration: 0.5.seconds,
                            curve: Curves.elasticOut,
                          )
                          .then()
                          .scale(
                            begin: const Offset(1.2, 1.2),
                            end: const Offset(1, 1),
                            duration: 0.3.seconds,
                          ),

                      const SizedBox(height: 40),

                      Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.amber.withOpacity(0.5),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.emoji_events,
                              size: 80,
                              color: Colors.white,
                            ),
                          )
                          .animate()
                          .scale(
                            begin: const Offset(0, 0),
                            end: const Offset(1, 1),
                            duration: 0.5.seconds,
                            delay: 0.3.seconds,
                            curve: Curves.elasticOut,
                          )
                          .animate(onPlay: (controller) => controller.repeat())
                          .shimmer(
                            duration: 2.seconds,
                            color: Colors.white.withOpacity(0.2),
                          ),

                      const SizedBox(height: 40),

                      Text(
                            localizationProvider.translate('congratulations'),
                            style: TextStyle(
                              fontFamily: "Fredoka",
                              fontSize: 28,
                              color: Colors.white,
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 0.5.seconds, delay: 0.6.seconds)
                          .slideY(begin: 0.2, end: 0, duration: 0.5.seconds),

                      const SizedBox(height: 16),

                      Text(
                            localizationProvider.translate(
                              'completed_all_cards',
                            ),
                            style: TextStyle(
                              fontFamily: "ComicNeue",
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          )
                          .animate()
                          .fadeIn(duration: 0.5.seconds, delay: 0.8.seconds)
                          .slideY(begin: 0.2, end: 0, duration: 0.5.seconds),

                      const SizedBox(height: 60),

                      SizedBox(
                            width: 200,
                            height: 60,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await _soundService.playButtonTap();
                                context.push('/card-selection');
                              },
                              icon: const Icon(Icons.replay, size: 28),
                              label: Text(
                                localizationProvider.translate('play_again'),
                                style: TextStyle(
                                  fontFamily: "Fredoka",
                                  fontSize: 20,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(
                                  0xFFFF4D6D,
                                ), // Bright pink
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 16,
                                ),
                                elevation: 8,
                                shadowColor: const Color(
                                  0xFFFF4D6D,
                                ).withOpacity(0.5),
                              ),
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 0.5.seconds, delay: 1.seconds)
                          .slideY(begin: 0.2, end: 0, duration: 0.5.seconds),

                      const SizedBox(height: 16),

                      TextButton.icon(
                        onPressed: () async {
                          await _soundService.playNavigate();
                          context.go('/');
                        },
                        icon: const Icon(Icons.home, color: Colors.white),
                        label: Text(
                          localizationProvider.translate('back_to_home'),
                          style: TextStyle(
                            fontFamily: "Fredoka",
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ).animate().fadeIn(
                        duration: 0.5.seconds,
                        delay: 1.2.seconds,
                      ),
                    ],
                  ),
                ),

                // Confetti widgets (unchanged)
                Align(
                  alignment: Alignment.topCenter,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirectionality: BlastDirectionality.explosive,
                    particleDrag: 0.05,
                    emissionFrequency: 0.05,
                    numberOfParticles: 30,
                    gravity: 0.1,
                    colors: const [
                      Colors.red,
                      Colors.blue,
                      Colors.green,
                      Colors.yellow,
                      Colors.purple,
                      Colors.orange,
                      Colors.pink,
                    ],
                    maximumSize: const Size(20, 10),
                    minimumSize: const Size(10, 5),
                  ),
                ),

                Align(
                  alignment: Alignment.centerLeft,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirection: 0, // right
                    emissionFrequency: 0.03,
                    numberOfParticles: 20,
                    maxBlastForce: 100,
                    minBlastForce: 50,
                    gravity: 0.2,
                  ),
                ),

                Align(
                  alignment: Alignment.centerRight,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirection: 3.14, // left
                    emissionFrequency: 0.03,
                    numberOfParticles: 20,
                    maxBlastForce: 100,
                    minBlastForce: 50,
                    gravity: 0.2,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
