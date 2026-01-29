import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/widgets/vibrant_background.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/providers/localization_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationProvider>(
      builder: (context, localizationProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(localizationProvider.translate('settings')),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
          ),
          body: VibrantBackground(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildSettingItem(
                    context,
                    localizationProvider.translate('language'),
                    Icons.language,
                    () => context.push('/language'),
                  ),
                  const Divider(color: Colors.white70),
                  _buildSettingItem(
                    context,
                    localizationProvider.translate('sound_vibration'),
                    Icons.volume_up,
                    () => context.push('/sound-vibration'),
                  ),
                  const Divider(color: Colors.white70),
                  _buildSettingItem(
                    context,
                    localizationProvider.translate('Legal Terms'),
                    Icons.gavel,
                    () => context.push('/legal-terms'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSettingItem(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        title,
        style: AppTheme.bodyStyle.copyWith(color: Colors.white),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.white),
      onTap: onTap,
    );
  }
}
