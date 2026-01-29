import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/widgets/vibrant_background.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/providers/content_provider.dart';
import 'package:move_machine/providers/localization_provider.dart';

class DescriptionScreen extends StatefulWidget {
  const DescriptionScreen({super.key});

  @override
  State<DescriptionScreen> createState() => _DescriptionScreenState();
}

class _DescriptionScreenState extends State<DescriptionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ContentProvider>(
        context,
        listen: false,
      ).fetchHowToPlayContent();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ContentProvider, LocalizationProvider>(
      builder: (context, contentProvider, localizationProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(localizationProvider.translate('description')),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
          ),
          body: VibrantBackground(
            child: _buildContent(contentProvider, localizationProvider),
          ),
        );
      },
    );
  }

  Widget _buildContent(
    ContentProvider contentProvider,
    LocalizationProvider localizationProvider,
  ) {
    if (contentProvider.isLoading) {
      return Center(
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
      );
    }

    if (contentProvider.error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
            const SizedBox(height: 16),
            Text(
              localizationProvider.translate('failed_load_content'),
              style: TextStyle(
                fontFamily: "Fredoka",
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              contentProvider.error,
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
                contentProvider.fetchHowToPlayContent();
              },
              child: Text(localizationProvider.translate('retry')),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizationProvider.translate('how_to_play'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          // Display Firebase content if available
          if (contentProvider.howToPlayContent.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Text(
                contentProvider.howToPlayContent,
                style: AppTheme.bodyStyle.copyWith(
                  color: Colors.white,
                  height: 1.5,
                ),
              ),
            )
          else
            // Fallback content with translations
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDescriptionItem(
                  localizationProvider.translate('game_intro'),
                ),
                _buildDescriptionItem(
                  localizationProvider.translate('step_1'),
                  number: 1,
                ),
                _buildDescriptionItem(
                  localizationProvider.translate('step_2'),
                  number: 2,
                ),
                _buildDescriptionItem(
                  localizationProvider.translate('step_3'),
                  number: 3,
                ),
                _buildDescriptionItem(
                  localizationProvider.translate('step_4'),
                  number: 4,
                ),
                _buildDescriptionItem(
                  localizationProvider.translate('step_5'),
                  number: 5,
                ),
                _buildDescriptionItem(
                  localizationProvider.translate('step_6'),
                  number: 6,
                ),
                const SizedBox(height: 24),
                Text(
                  localizationProvider.translate('about_game'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  localizationProvider.translate('game_description_1'),
                  style: AppTheme.bodyStyle.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  localizationProvider.translate('game_description_2'),
                  style: AppTheme.bodyStyle.copyWith(color: Colors.white),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDescriptionItem(String text, {int? number}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (number != null) ...[
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppTheme.primaryColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  number.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              text,
              style: AppTheme.bodyStyle.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
