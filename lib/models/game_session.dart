import 'package:move_machine/models/card_set.dart';

class GameSession {
  final String id;
  final CardSet selectedCardSet;
  List<GameCardInstance> gameCards;
  int currentCardIndex;
  bool isShuffleAvailable;
  int cardsCompleted;

  GameSession({
    required this.id,
    required this.selectedCardSet,
    required this.gameCards,
    this.currentCardIndex = 0,
    this.isShuffleAvailable = false,
    this.cardsCompleted = 0,
  });

  bool get isGameCompleted => cardsCompleted >= gameCards.length;
  GameCardInstance get currentCard => gameCards[currentCardIndex];
}

class GameCardInstance {
  final GameCard card;
  bool isCompleted;

  GameCardInstance({required this.card, this.isCompleted = false});
}
