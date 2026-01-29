class AdminCardSetModel {
  final List<CardModel> cards;
  final DateTime createdAt;
  final String image; // This contains the emoji for the card set
  final bool isActive;
  final String name;
  final DateTime updatedAt;

  AdminCardSetModel({
    required this.cards,
    required this.createdAt,
    required this.image,
    required this.isActive,
    required this.name,
    required this.updatedAt,
  });

  factory AdminCardSetModel.fromMap(Map<String, dynamic> map) {
    return AdminCardSetModel(
      cards: List<CardModel>.from(
        (map['cards'] as List<dynamic>).map((card) => CardModel.fromMap(card)),
      ),
      createdAt: DateTime.parse(map['createdAt']),
      image: map['imageUrl'] ?? '🎮', // Default emoji if not provided
      isActive: map['isActive'] ?? false,
      name: map['name'] ?? '',
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cards': cards.map((card) => card.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'imageUrl': image,
      'isActive': isActive,
      'name': name,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class CardModel {
  final String description;
  final String id;
  final String image; // This contains the emoji for the individual card
  final String name;

  CardModel({
    required this.description,
    required this.id,
    required this.image,
    required this.name,
  });

  factory CardModel.fromMap(Map<String, dynamic> map) {
    return CardModel(
      description: map['description'] ?? '',
      id: map['id'] ?? '',
      image: map['imageUrl'] ?? '🎮', // Default emoji if not provided
      name: map['name'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'description': description,
      'id': id,
      'imageUrl': image,
      'name': name,
    };
  }
}
