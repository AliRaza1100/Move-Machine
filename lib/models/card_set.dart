class CardSet {
  final String id;
  final String name;
  final List<GameCard> cards;
  final bool isCustom;
  final String? icon;
  final bool isFromFirebase;

  CardSet({
    required this.id,
    required this.name,
    required this.cards,
    this.isCustom = false,
    this.icon,
    this.isFromFirebase = false,
  });

  factory CardSet.fromJson(Map<String, dynamic> json) {
    return CardSet(
      id: json['id'],
      name: json['name'],
      cards:
          (json['cards'] as List)
              .map((card) => GameCard.fromJson(card))
              .toList(),
      isCustom: json['isCustom'] ?? false,
      icon: json['icon'],
      isFromFirebase: json['isFromFirebase'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'cards': cards.map((card) => card.toJson()).toList(),
      'isCustom': isCustom,
      'icon': icon,
      'isFromFirebase': isFromFirebase,
    };
  }

  // Helper method to check if icon is a URL or emoji
  bool get hasImageIcon =>
      isFromFirebase && icon != null && icon!.startsWith('http');

  // Helper method to get emoji fallback
  String get emojiIcon => hasImageIcon ? '🎮' : (icon ?? '🎮');
}

class GameCard {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final bool isFromFirebase;

  GameCard({
    required this.id,
    required this.name,
    required this.description,
    this.emoji = '🎮',
    this.isFromFirebase = false,
  });

  factory GameCard.fromJson(Map<String, dynamic> json) {
    return GameCard(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      emoji: json['emoji'] ?? '🎮',
      isFromFirebase: json['isFromFirebase'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'emoji': emoji,
      'isFromFirebase': isFromFirebase,
    };
  }

  // Helper method to check if emoji is a URL or actual emoji
  bool get hasImageEmoji {
    print('Checking hasImageEmoji for card: $name');
    print('isFromFirebase: $isFromFirebase');
    print('emoji: $emoji');
    print('emoji.startsWith("http"): ${emoji.startsWith("http")}');

    final result = isFromFirebase && emoji.startsWith('http');
    print('hasImageEmoji result: $result');
    return result;
  }

  // Helper method to get emoji fallback for display when image fails
  String get fallbackEmoji => hasImageEmoji ? '🎮' : emoji;
}
