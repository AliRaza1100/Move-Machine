import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:move_machine/widgets/vibrant_background.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/providers/game_provider.dart';
import 'package:move_machine/services/sound_service.dart';
import 'dart:async';
import 'package:move_machine/providers/localization_provider.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _countdown = 3;
  Timer? _timer;
  final SoundService _soundService = SoundService();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Start the countdown immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startCountdown();
    });
  }

  void _startCountdown() {
    // Play the first countdown sound immediately for "3"
    _soundService.playCountdown();
    _controller.forward();

    // Start the timer for subsequent counts
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _countdown--;

        if (_countdown > 0) {
          // Play sound for "2" and "1"
          _soundService.playCountdown();
          _controller.reset();
          _controller.forward();
        } else {
          // Countdown finished, start the game
          _timer?.cancel();
          _startGame();
        }
      });
    });
  }

  void _startGame() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.startGame();
    _soundService.playGameStart();
    context.go('/game');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationProvider>(
      builder: (context, localizationProvider, child) {
        return Scaffold(
          body: VibrantBackground(
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_countdown > 0)
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: 1.0 + _controller.value * 0.5,
                            child: Opacity(
                              opacity: 1.0 - _controller.value * 0.5,
                              child: Container(
                                width: 200,
                                height: 200,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    _countdown.toString(),
                                    style: TextStyle(
                                      fontFamily: "Bangers",
                                      fontSize: 120,
                                      color: Colors.white,
                                      height: 1.0,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black.withOpacity(0.5),
                                          offset: const Offset(2, 2),
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      )
                    else
                      Text(
                            localizationProvider.translate('go'),
                            style: TextStyle(
                              fontFamily: "Bangers",
                              fontSize: 160,
                              color: Colors.white,
                              letterSpacing: 4,
                              height: 1.0,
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
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
