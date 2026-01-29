import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:move_machine/widgets/vibrant_background.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/providers/settings_provider.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/services/sound_service.dart';
import 'package:move_machine/providers/localization_provider.dart';

class SoundVibrationScreen extends StatelessWidget {
  const SoundVibrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<SettingsProvider, LocalizationProvider>(
      builder: (context, settingsProvider, localizationProvider, child) {
        final soundService = SoundService();

        return Scaffold(
          appBar: AppBar(
            title: Text(localizationProvider.translate('sound_vibration')),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                await soundService.playNavigate();
                await soundService.lightVibration();
                context.pop();
              },
            ),
          ),
          body: VibrantBackground(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: SwitchListTile(
                      title: Text(
                        localizationProvider.translate('sound_effects'),
                        style: AppTheme.bodyStyle.copyWith(color: Colors.white),
                      ),
                      subtitle: Text(
                        localizationProvider.translate(
                          'sound_effects_description',
                        ),
                        style: TextStyle(
                          fontFamily: "ComicNeue",
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      value: settingsProvider.soundEnabled,
                      onChanged: (_) async {
                        await settingsProvider.toggleSound();
                      },
                      activeColor: AppTheme.accentColor,
                      activeTrackColor: AppTheme.accentColor.withOpacity(0.5),
                      inactiveTrackColor: Colors.grey.shade700,
                      inactiveThumbColor: Colors.grey.shade300,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: SwitchListTile(
                      title: Text(
                        localizationProvider.translate('haptic_feedback'),
                        style: AppTheme.bodyStyle.copyWith(color: Colors.white),
                      ),
                      subtitle: Text(
                        localizationProvider.translate(
                          'haptic_feedback_description',
                        ),
                        style: TextStyle(
                          fontFamily: "ComicNeue",
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      value: settingsProvider.vibrationEnabled,
                      onChanged: (_) async {
                        await settingsProvider.toggleVibration();
                      },
                      activeColor: AppTheme.accentColor,
                      activeTrackColor: AppTheme.accentColor.withOpacity(0.5),
                      inactiveTrackColor: Colors.grey.shade700,
                      inactiveThumbColor: Colors.grey.shade300,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
