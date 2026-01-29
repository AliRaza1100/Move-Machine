import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:move_machine/models/card_set.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:move_machine/providers/localization_provider.dart';

class EditCardSetDialog extends StatefulWidget {
  final CardSet cardSet;
  final Function(CardSet) onSave;

  const EditCardSetDialog({
    super.key,
    required this.cardSet,
    required this.onSave,
  });

  @override
  State<EditCardSetDialog> createState() => _EditCardSetDialogState();
}

class _EditCardSetDialogState extends State<EditCardSetDialog> {
  late TextEditingController _nameController;
  late List<GameCard> _editableCards;
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.cardSet.name);
    _editableCards =
        widget.cardSet.cards
            .map(
              (card) => GameCard(
                id: card.id,
                name: card.name,
                description: card.description,
                emoji: card.emoji,
                isFromFirebase: card.isFromFirebase,
              ),
            )
            .toList();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _saveCardSet() {
    final localizationProvider = Provider.of<LocalizationProvider>(
      context,
      listen: false,
    );

    if (_nameController.text.isEmpty) {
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
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    for (var card in _editableCards) {
      if (card.name.isEmpty) {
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
            backgroundColor: AppTheme.errorColor,
          ),
        );
        return;
      }
    }

    final updatedCardSet = CardSet(
      id: widget.cardSet.id,
      name: _nameController.text,
      cards: _editableCards,
      isCustom: widget.cardSet.isCustom,
      icon: widget.cardSet.icon,
      isFromFirebase: widget.cardSet.isFromFirebase,
    );

    widget.onSave(updatedCardSet);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationProvider>(
      builder: (context, localizationProvider, child) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppTheme.cardColor, AppTheme.backgroundColor],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        localizationProvider.translate('edit_card_set'),
                        style: GoogleFonts.fredoka(
                          fontSize: 24,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),

                // Card Set Name
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizationProvider.translate('name_of_cardset'),
                        style: GoogleFonts.fredoka(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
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
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.white.withOpacity(0.2),
                              width: 2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppTheme.accentColor,
                              width: 2,
                            ),
                          ),
                        ),
                        style: GoogleFonts.comicNeue(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Page indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _editableCards.length,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            _currentPage == index
                                ? AppTheme.accentColor
                                : Colors.white.withOpacity(0.3),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Cards PageView
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemCount: _editableCards.length,
                    itemBuilder: (context, index) {
                      return _buildCardEditor(index, localizationProvider);
                    },
                  ),
                ),

                // Save Button
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: _saveCardSet,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentColor,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 8,
                        shadowColor: AppTheme.accentColor.withOpacity(0.5),
                      ),
                      child: Text(
                        localizationProvider.translate('save'),
                        style: GoogleFonts.fredoka(
                          fontSize: 20,
                          color: Colors.black,
                        ),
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

  Widget _buildCardEditor(
    int index,
    LocalizationProvider localizationProvider,
  ) {
    final card = _editableCards[index];

    return Padding(
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizationProvider.translate('edit_card', ['${index + 1}']),
              style: GoogleFonts.fredoka(fontSize: 20, color: Colors.white),
            ),
            const SizedBox(height: 16),

            // Card Name
            Text(
              localizationProvider.translate('move_name'),
              style: GoogleFonts.fredoka(fontSize: 16, color: Colors.white),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: TextEditingController(text: card.name),
              onChanged: (value) {
                _editableCards[index] = GameCard(
                  id: card.id,
                  name: value,
                  description: card.description,
                  emoji: card.emoji,
                  isFromFirebase: card.isFromFirebase,
                );
              },
              decoration: InputDecoration(
                hintText: localizationProvider.translate('enter_move_name'),
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.white.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppTheme.accentColor, width: 2),
                ),
              ),
              style: GoogleFonts.comicNeue(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // // Card Description
            // Text(
            //   localizationProvider.translate('description'),
            //   style: GoogleFonts.fredoka(fontSize: 16, color: Colors.white),
            // ),
            // const SizedBox(height: 8),
            // TextField(
            //   controller: TextEditingController(text: card.description),
            //   onChanged: (value) {
            //     _editableCards[index] = GameCard(
            //       id: card.id,
            //       name: card.name,
            //       description: value,
            //       emoji: card.emoji,
            //       isFromFirebase: card.isFromFirebase,
            //     );
            //   },
            //   maxLines: 3,
            //   decoration: InputDecoration(
            //     hintText: localizationProvider.translate('enter_description'),
            //     hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            //     filled: true,
            //     fillColor: Colors.white.withOpacity(0.1),
            //     border: OutlineInputBorder(
            //       borderRadius: BorderRadius.circular(12),
            //       borderSide: BorderSide.none,
            //     ),
            //     enabledBorder: OutlineInputBorder(
            //       borderRadius: BorderRadius.circular(12),
            //       borderSide: BorderSide(
            //         color: Colors.white.withOpacity(0.2),
            //         width: 2,
            //       ),
            //     ),
            //     focusedBorder: OutlineInputBorder(
            //       borderRadius: BorderRadius.circular(12),
            //       borderSide: BorderSide(color: AppTheme.accentColor, width: 2),
            //     ),
            //   ),
            //   style: GoogleFonts.comicNeue(
            //     fontSize: 16,
            //     color: Colors.white,
            //     fontWeight: FontWeight.bold,
            //   ),
            // ),
            // const SizedBox(height: 16),

            // Emoji Selection
            Text(
              localizationProvider.translate('choose_emoji'),
              style: GoogleFonts.fredoka(fontSize: 16, color: Colors.white),
            ),
            const SizedBox(height: 8),

            // Current emoji display
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(card.emoji, style: const TextStyle(fontSize: 40)),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Emoji grid
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  [
                    '😀',
                    '🎉',
                    '🔥',
                    '💃',
                    '🕺',
                    '👋',
                    '🤝',
                    '👍',
                    '❤️',
                    '🎮',
                    '🏀',
                    '⚽',
                    '🎯',
                    '🎪',
                    '🎭',
                    '🎨',
                    '🎸',
                    '🎤',
                    '🎬',
                    '🎲',
                  ].map((emoji) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _editableCards[index] = GameCard(
                            id: card.id,
                            name: card.name,
                            description: card.description,
                            emoji: emoji,
                            isFromFirebase: card.isFromFirebase,
                          );
                        });
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color:
                              card.emoji == emoji
                                  ? AppTheme.accentColor.withOpacity(0.8)
                                  : Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color:
                                card.emoji == emoji
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.2),
                            width: card.emoji == emoji ? 2 : 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
