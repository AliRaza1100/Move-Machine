import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:move_machine/providers/content_provider.dart';
import 'package:move_machine/providers/localization_provider.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/widgets/vibrant_background.dart';
import 'package:provider/provider.dart';

class LegalTermsScreen extends StatefulWidget {
  const LegalTermsScreen({super.key});

  @override
  State<LegalTermsScreen> createState() => _LegalTermsScreenState();
}

class _LegalTermsScreenState extends State<LegalTermsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContentProvider>().fetchLegalTermsContent();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ContentProvider, LocalizationProvider>(
      builder: (context, contentProvider, localizationProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(localizationProvider.translate('Legal Terms')),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
          ),
          body: VibrantBackground(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildContent(contentProvider, localizationProvider),
            ),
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
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }

    if (contentProvider.error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.white.withOpacity(0.7),
            ),
            const SizedBox(height: 16),
            Text(
              contentProvider.error,
              style: AppTheme.bodyStyle.copyWith(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => contentProvider.fetchLegalTermsContent(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text(localizationProvider.translate('retry')),
            ),
          ],
        ),
      );
    }

    if (contentProvider.legalTermsContent.isEmpty) {
      return Center(
        child: Text(
          localizationProvider.translate('No legal terms available.'),
          style: AppTheme.bodyStyle.copyWith(color: Colors.white),
          textAlign: TextAlign.center,
        ),
      );
    }

    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          // color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          contentProvider.legalTermsContent,
          style: AppTheme.bodyStyle.copyWith(color: Colors.white, height: 1.6),
        ),
      ),
    );
  }
}
