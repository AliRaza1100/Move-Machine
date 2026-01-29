import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:move_machine/widgets/vibrant_background.dart';
import 'package:move_machine/services/sound_service.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/providers/localization_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final soundService = SoundService();

    return Consumer<LocalizationProvider>(
      builder: (context, localizationProvider, child) {
        return Scaffold(
          body: VibrantBackground(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final screenHeight = constraints.maxHeight;
                  final screenWidth = constraints.maxWidth;

                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        // Settings icon in top left
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: GestureDetector(
                              onTap: () async {
                                await soundService.playNavigate();
                                await soundService.lightVibration();
                                context.push('/settings');
                              },
                              child: Icon(
                                Icons.settings,
                                color: Colors.white,
                                size: screenWidth * 0.07,
                              ),
                            ),
                          ),
                        ).animate().fadeIn(
                          duration: 0.5.seconds,
                          delay: 1.seconds,
                        ),

                        SizedBox(height: screenHeight * 0.05),

                        // Logo centered at the top with increased size
                        Center(
                          child:
                              Image.asset(
                                    "assets/images/new_logo.png",
                                    height: 300,
                                    width: 300,
                                  )
                                  .animate(
                                    onPlay: (controller) => controller.repeat(),
                                  )
                                  .scale(
                                    begin: const Offset(1, 1),
                                    end: const Offset(1.05, 1.05),
                                    duration: 1.5.seconds,
                                  )
                                  .then()
                                  .scale(
                                    begin: const Offset(1.05, 1.05),
                                    end: const Offset(1, 1),
                                    duration: 1.5.seconds,
                                  )
                                  .animate()
                                  .scale(
                                    duration: 0.5.seconds,
                                    curve: Curves.easeOutBack,
                                  )
                                  .shimmer(
                                    duration: 2.seconds,
                                    color: Colors.white.withOpacity(0.2),
                                  ),
                        ),

                        SizedBox(height: screenHeight * 0.05),

                        // White container with trophy and buttons
                        Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            // Main container
                            Container(
                                  margin: EdgeInsets.only(
                                    top: 0,
                                    left: screenWidth * 0.08,
                                    right: screenWidth * 0.08,
                                  ),
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      // Action buttons
                                      _buildActionButton(
                                            context,
                                            localizationProvider.translate(
                                              'play',
                                            ),
                                            Icons.play_arrow_rounded,
                                            () async {
                                              await soundService
                                                  .playButtonTap();
                                              await soundService
                                                  .mediumVibration();
                                              context.push('/card-selection');
                                            },
                                            screenWidth,
                                          )
                                          .animate()
                                          .fadeIn(
                                            duration: 0.5.seconds,
                                            delay: 0.4.seconds,
                                          )
                                          .slideX(
                                            begin: -0.2,
                                            end: 0,
                                            duration: 0.5.seconds,
                                          ),

                                      const SizedBox(height: 16),

                                      _buildActionButton(
                                            context,
                                            localizationProvider.translate(
                                              'create_your_own_set',
                                            ),
                                            Icons.create_rounded,
                                            () async {
                                              await soundService
                                                  .playButtonTap();
                                              await soundService
                                                  .mediumVibration();
                                              context.push('/create-set');
                                            },
                                            screenWidth,
                                          )
                                          .animate()
                                          .fadeIn(
                                            duration: 0.5.seconds,
                                            delay: 0.6.seconds,
                                          )
                                          .slideX(
                                            begin: -0.2,
                                            end: 0,
                                            duration: 0.5.seconds,
                                          ),

                                      const SizedBox(height: 16),

                                      _buildActionButton(
                                            context,
                                            localizationProvider.translate(
                                              'description',
                                            ),
                                            Icons.info_outline_rounded,
                                            () async {
                                              print(
                                                'description translation: ${localizationProvider.translate('description')}',
                                              );

                                              await soundService.playNavigate();
                                              await soundService
                                                  .lightVibration();
                                              context.push('/description');
                                            },
                                            screenWidth,
                                          )
                                          .animate()
                                          .fadeIn(
                                            duration: 0.5.seconds,
                                            delay: 0.8.seconds,
                                          )
                                          .slideX(
                                            begin: -0.2,
                                            end: 0,
                                            duration: 0.5.seconds,
                                          ),
                                    ],
                                  ),
                                )
                                .animate()
                                .fadeIn(
                                  duration: 0.8.seconds,
                                  delay: 0.2.seconds,
                                )
                                .slideY(
                                  begin: 0.2,
                                  end: 0,
                                  duration: 0.8.seconds,
                                ),
                          ],
                        ),

                        SizedBox(height: screenHeight * 0.05),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String text,
    IconData icon,
    VoidCallback onPressed,
    double screenWidth,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 24, color: Colors.white),
        label: Text(
          text,
          style: TextStyle(
            fontFamily: "Fredoka",
            fontSize: screenWidth * 0.045,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF4D6D),
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: const Color(0xFFFF4D6D).withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
