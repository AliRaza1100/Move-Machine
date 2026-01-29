import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:move_machine/models/language_model.dart';
import 'package:move_machine/widgets/vibrant_background.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/providers/language_provider.dart';
import 'package:move_machine/providers/localization_provider.dart';
import 'package:move_machine/services/sound_service.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  final SoundService _soundService = SoundService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LanguageProvider>(context, listen: false).fetchLanguages();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, LocalizationProvider>(
      builder: (context, languageProvider, localizationProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(localizationProvider.translate('language')),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                await _soundService.playNavigate();
                await _soundService.lightVibration();
                context.pop();
              },
            ),
          ),
          body: VibrantBackground(
            child: Stack(
              children: [
                // Main content
                if (languageProvider.isLoading)
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppTheme.accentColor),
                        const SizedBox(height: 16),
                        Text(
                          localizationProvider.translate('loading'),
                          style: TextStyle(
                            fontFamily: "Fredoka",
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (languageProvider.error.isNotEmpty)
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: AppTheme.errorColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          localizationProvider.translate(
                            'failed_load_languages',
                          ),
                          style: TextStyle(
                            fontFamily: "Fredoka",
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          languageProvider.error,
                          style: TextStyle(
                            fontFamily: "ComicNeue",
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.7),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            languageProvider.fetchLanguages();
                          },
                          child: Text(localizationProvider.translate('retry')),
                        ),
                      ],
                    ),
                  )
                else
                  _buildLanguageList(languageProvider, localizationProvider),

                // Translation loading overlay
                if (localizationProvider.isTranslating)
                  Container(
                    color: Colors.black.withOpacity(0.7),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppTheme.cardColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: AppTheme.accentColor,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              localizationProvider.translate(
                                'downloading_translations',
                              ),
                              style: TextStyle(
                                fontFamily: "Fredoka",
                                fontSize: 18,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguageList(
    LanguageProvider languageProvider,
    LocalizationProvider localizationProvider,
  ) {
    final languages = languageProvider.languages;

    if (languages.isEmpty) {
      // Fallback to default languages if Firebase data is not available
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildLanguageItem(
              context,
              'English',
              '🇺🇸',
              'en',
              localizationProvider.currentLanguageCode == 'en',
              localizationProvider,
            ),
            const Divider(color: Colors.white30),
            _buildLanguageItem(
              context,
              'German',
              '🇩🇪',
              'de',
              localizationProvider.currentLanguageCode == 'de',
              localizationProvider,
            ),
            const Divider(color: Colors.white30),
            _buildLanguageItem(
              context,
              'French',
              '🇫🇷',
              'fr',
              localizationProvider.currentLanguageCode == 'fr',
              localizationProvider,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Show translation error if any
        if (localizationProvider.translationError.isNotEmpty)
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.errorColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.errorColor),
            ),
            child: Row(
              children: [
                Icon(Icons.wifi_off, color: AppTheme.errorColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    localizationProvider.translationError,
                    style: TextStyle(
                      fontFamily: "ComicNeue",
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    localizationProvider.clearError();
                  },
                ),
              ],
            ),
          ),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView.separated(
              itemCount: languages.length,
              separatorBuilder:
                  (context, index) => const Divider(color: Colors.white30),
              itemBuilder: (context, index) {
                final language = languages[index];
                final isSelected =
                    localizationProvider.currentLanguageCode == language.code;

                return _buildLanguageItemFromModel(
                  context,
                  language,
                  isSelected,
                  localizationProvider,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageItem(
    BuildContext context,
    String languageName,
    String flag,
    String languageCode,
    bool isSelected,
    LocalizationProvider localizationProvider,
  ) {
    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: 24)),
      title: Text(
        languageName,
        style: AppTheme.bodyStyle.copyWith(color: Colors.white),
      ),
      trailing:
          isSelected ? const Icon(Icons.check, color: Colors.white) : null,
      onTap: () async {
        await _soundService.playButtonTap();
        await _soundService.selectionVibration();

        // Create a mock LanguageModel for fallback languages
        final mockLanguage = LanguageModel(
          code: languageCode,
          name: languageName,
          flag: flag,
          isActive: true,
          isDefault: languageCode == 'en',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final success = await localizationProvider.changeLanguage(mockLanguage);

        if (success) {
          await _soundService.playSuccess();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                localizationProvider.translate('translation_complete'),
                style: TextStyle(
                  fontFamily: "ComicNeue",
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: AppTheme.successColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          );
        } else {
          await _soundService.playError();
        }
      },
    );
  }

  Widget _buildLanguageItemFromModel(
    BuildContext context,
    LanguageModel language,
    bool isSelected,
    LocalizationProvider localizationProvider,
  ) {
    return ListTile(
      leading: Text(language.flag, style: const TextStyle(fontSize: 24)),
      title: Text(
        language.name,
        style: AppTheme.bodyStyle.copyWith(color: Colors.white),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isSelected) const Icon(Icons.check, color: Colors.white),
          // Show offline indicator if language is cached
          FutureBuilder<bool>(
            future: localizationProvider.isLanguageAvailableOffline(
              language.code,
            ),
            builder: (context, snapshot) {
              if (snapshot.data == true && !isSelected) {
                return const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.offline_pin, color: Colors.green, size: 16),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      onTap: () async {
        await _soundService.playButtonTap();
        await _soundService.selectionVibration();

        final success = await localizationProvider.changeLanguage(language);

        if (success) {
          await _soundService.playSuccess();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                localizationProvider.translate('translation_complete'),
                style: TextStyle(
                  fontFamily: "ComicNeue",
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: AppTheme.successColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          );
        } else {
          await _soundService.playError();
        }
      },
    );
  }
}
