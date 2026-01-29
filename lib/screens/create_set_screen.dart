import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:move_machine/widgets/vibrant_background.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/providers/game_provider.dart';
import 'package:move_machine/models/card_set.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/widgets/custom_card_editor.dart';
import 'package:move_machine/services/sound_service.dart';
import 'package:move_machine/providers/localization_provider.dart';

class CreateSetScreen extends StatefulWidget {
  const CreateSetScreen({super.key});

  @override
  State<CreateSetScreen> createState() => _CreateSetScreenState();
}

class _CreateSetScreenState extends State<CreateSetScreen> {
  final TextEditingController _nameController = TextEditingController();
  final List<GameCard> _cards = List.generate(
    4,
    (index) =>
        GameCard(id: 'card_$index', name: '', description: '', emoji: '🎮'),
  );
  final SoundService _soundService = SoundService();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _saveCardSet(LocalizationProvider localizationProvider) async {
    if (_nameController.text.isEmpty) {
      await _soundService.playError();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizationProvider.translate('please_enter_name'),
            style: TextStyle(
              fontFamily: "ComicNeue",
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppTheme.cardColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
      return;
    }

    for (var card in _cards) {
      if (card.name.isEmpty) {
        await _soundService.playError();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              localizationProvider.translate('fill_all_cards'),
              style: TextStyle(
                fontFamily: "ComicNeue",
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: AppTheme.cardColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
        return;
      }
    }

    try {
      final gameProvider = Provider.of<GameProvider>(context, listen: false);
      await gameProvider.createCustomCardSet(_nameController.text, _cards);

      await _soundService.playSuccess();
      await _soundService.heavyVibration();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizationProvider.translate('card_set_created'),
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

      context.pop();
    } catch (e) {
      await _soundService.playError();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${localizationProvider.translate('failed_create_card_set')}: ${e.toString()}',
            style: TextStyle(
              fontFamily: "ComicNeue",
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    }
  }

  void _updateCard(int index, String name, String description, String emoji) {
    setState(() {
      _cards[index] = GameCard(
        id: _cards[index].id,
        name: name,
        description: description,
        emoji: emoji,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationProvider>(
      builder: (context, localizationProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              localizationProvider.translate('create_own_set'),
              style: TextStyle(fontFamily: "Fredoka", fontSize: 24),
            ),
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                        localizationProvider.translate('name_of_cardset'),
                        style: TextStyle(
                          fontFamily: "Fredoka",
                          fontSize: 22,
                          color: Colors.white,
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 0.5.seconds)
                      .slideY(begin: -0.2, end: 0, duration: 0.5.seconds),

                  const SizedBox(height: 8),

                  TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          hintText: localizationProvider.translate(
                            'enter_card_set_name',
                          ),
                          hintStyle: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                          ),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.1),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.white.withOpacity(0.2),
                              width: 2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: AppTheme.accentColor,
                              width: 2,
                            ),
                          ),
                        ),
                        style: TextStyle(
                          fontFamily: "ComicNeue",
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 0.5.seconds, delay: 0.1.seconds)
                      .slideY(begin: -0.2, end: 0, duration: 0.5.seconds),

                  const SizedBox(height: 24),

                  Text(
                        localizationProvider.translate('tap_each_card'),
                        style: TextStyle(
                          fontFamily: "ComicNeue",
                          fontSize: 18,
                          color: Colors.white.withOpacity(0.8),
                          fontWeight: FontWeight.bold,
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 0.5.seconds, delay: 0.2.seconds)
                      .slideY(begin: -0.2, end: 0, duration: 0.5.seconds),

                  const SizedBox(height: 16),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.8,
                        ),
                    itemCount: 4,
                    itemBuilder: (context, index) {
                      return CustomCardEditor(
                        index: index + 1,
                        card: _cards[index],
                        onUpdate:
                            (name, description, emoji) =>
                                _updateCard(index, name, description, emoji),
                        localizationProvider: localizationProvider,
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: () async {
                            await _soundService.playButtonTap();
                            await _soundService.mediumVibration();
                            _saveCardSet(localizationProvider);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentColor,
                            foregroundColor: Colors.black,
                            elevation: 8,
                            shadowColor: AppTheme.accentColor.withOpacity(0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            localizationProvider.translate('save'),
                            style: TextStyle(
                              fontFamily: "Fredoka",
                              fontSize: 22,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 0.5.seconds, delay: 0.4.seconds)
                      .slideY(begin: 0.2, end: 0, duration: 0.5.seconds),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
