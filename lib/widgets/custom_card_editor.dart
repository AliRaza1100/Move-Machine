import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:move_machine/models/card_set.dart';
import 'package:move_machine/theme/app_theme.dart';
import 'package:move_machine/providers/localization_provider.dart';

class CustomCardEditor extends StatefulWidget {
  final int index;
  final GameCard card;
  final Function(String name, String description, String emoji) onUpdate;
  final LocalizationProvider localizationProvider;

  const CustomCardEditor({
    super.key,
    required this.index,
    required this.card,
    required this.onUpdate,
    required this.localizationProvider,
  });

  @override
  State<CustomCardEditor> createState() => _CustomCardEditorState();
}

class _CustomCardEditorState extends State<CustomCardEditor> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  String _selectedEmoji = '🎮';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.card.name);
    _descriptionController = TextEditingController(
      text: widget.card.description,
    );
    _selectedEmoji = widget.card.emoji.isNotEmpty ? widget.card.emoji : '🎮';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    widget.onUpdate(
      _nameController.text,
      _descriptionController.text,
      _selectedEmoji,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showCardEditor(context),
      child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF6A11CB),
                  const Color(0xFF2575FC).withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.5),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.card.name.isEmpty
                      ? '${widget.localizationProvider.translate('card')} ${widget.index}'
                      : widget.card.name,
                  style: GoogleFonts.fredoka(fontSize: 18, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                if (widget.card.emoji.isNotEmpty)
                  Text(widget.card.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    widget.card.description.isEmpty
                        ? widget.localizationProvider.translate('tap_to_edit')
                        : widget.card.description,
                    style: GoogleFonts.comicNeue(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )
          .animate()
          .fadeIn(duration: 0.5.seconds)
          .scale(
            begin: const Offset(0.95, 0.95),
            end: const Offset(1, 1),
            duration: 0.5.seconds,
            curve: Curves.easeOutBack,
          ),
    );
  }

  void _showCardEditor(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              return DraggableScrollableSheet(
                initialChildSize: 0.8,
                minChildSize: 0.5,
                maxChildSize: 0.95,
                builder: (context, scrollController) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppTheme.cardColor, AppTheme.backgroundColor],
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                widget.localizationProvider.translate(
                                  'edit_card',
                                  [widget.index.toString()],
                                ),
                                style: GoogleFonts.fredoka(
                                  fontSize: 24,
                                  color: Colors.white,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                ),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            widget.localizationProvider.translate('move_name'),
                            style: GoogleFonts.fredoka(
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              hintText: widget.localizationProvider.translate(
                                'enter_move_name',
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
                          const SizedBox(height: 24),
                          Text(
                            widget.localizationProvider.translate(
                              'choose_emoji',
                            ),
                            style: GoogleFonts.fredoka(
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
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
                                      setModalState(() {
                                        _selectedEmoji = emoji;
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 250,
                                      ),
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color:
                                            _selectedEmoji == emoji
                                                ? AppTheme.accentColor
                                                    .withOpacity(0.8)
                                                : Colors.white.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color:
                                              _selectedEmoji == emoji
                                                  ? Colors.white
                                                  : Colors.white.withOpacity(
                                                    0.2,
                                                  ),
                                          width:
                                              _selectedEmoji == emoji ? 3 : 2,
                                        ),
                                        boxShadow:
                                            _selectedEmoji == emoji
                                                ? [
                                                  BoxShadow(
                                                    color: AppTheme.accentColor
                                                        .withOpacity(0.5),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ]
                                                : [],
                                      ),
                                      child: Center(
                                        child: Text(
                                          emoji,
                                          style: const TextStyle(fontSize: 28),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            widget.localizationProvider.translate(
                              'enter_emoji',
                            ),
                            style: GoogleFonts.fredoka(
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            maxLength: 1,
                            onChanged: (value) {
                              if (value.isNotEmpty) {
                                setModalState(() {
                                  _selectedEmoji = value.characters.first;
                                });
                              }
                            },
                            decoration: InputDecoration(
                              hintText: widget.localizationProvider.translate(
                                'enter_emoji',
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
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            height: 60,
                            child: ElevatedButton(
                              onPressed: _saveChanges,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.accentColor,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 8,
                                shadowColor: AppTheme.accentColor.withOpacity(
                                  0.5,
                                ),
                              ),
                              child: Text(
                                widget.localizationProvider.translate('save'),
                                style: GoogleFonts.fredoka(
                                  fontSize: 20,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).padding.bottom + 16,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
