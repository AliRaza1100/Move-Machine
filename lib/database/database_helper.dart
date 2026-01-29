import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:move_machine/models/card_set.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'move_machine.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE card_sets(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        is_custom INTEGER NOT NULL DEFAULT 1,
        icon TEXT,
        local_icon_path TEXT,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE game_cards(
        id TEXT PRIMARY KEY,
        card_set_id TEXT NOT NULL,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        emoji TEXT NOT NULL DEFAULT '🎮',
        local_emoji_path TEXT,
        FOREIGN KEY (card_set_id) REFERENCES card_sets (id) ON DELETE CASCADE
      )
    ''');
  }

  // Card Set Operations
  Future<int> insertCardSet(CardSet cardSet) async {
    final db = await database;

    // Insert card set
    await db.insert('card_sets', {
      'id': cardSet.id,
      'name': cardSet.name,
      'is_custom': cardSet.isCustom ? 1 : 0,
      'icon': cardSet.icon,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    // Insert cards
    for (var card in cardSet.cards) {
      await db.insert('game_cards', {
        'id': card.id,
        'card_set_id': cardSet.id,
        'name': card.name,
        'description': card.description,
        'emoji': card.emoji,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    return 1;
  }

  Future<List<CardSet>> getCustomCardSets() async {
    final db = await database;
    final List<Map<String, dynamic>> cardSetMaps = await db.query(
      'card_sets',
      where: 'is_custom = ?',
      whereArgs: [1],
      orderBy: 'created_at DESC',
    );

    List<CardSet> cardSets = [];
    for (var cardSetMap in cardSetMaps) {
      final List<Map<String, dynamic>> cardMaps = await db.query(
        'game_cards',
        where: 'card_set_id = ?',
        whereArgs: [cardSetMap['id']],
      );

      List<GameCard> cards =
          cardMaps
              .map(
                (cardMap) => GameCard(
                  id: cardMap['id'],
                  name: cardMap['name'],
                  description: cardMap['description'],
                  emoji: cardMap['emoji'],
                ),
              )
              .toList();

      cardSets.add(
        CardSet(
          id: cardSetMap['id'],
          name: cardSetMap['name'],
          cards: cards,
          isCustom: cardSetMap['is_custom'] == 1,
          icon: cardSetMap['icon'],
        ),
      );
    }

    return cardSets;
  }

  Future<int> updateCardSet(CardSet cardSet) async {
    final db = await database;

    // Update card set
    await db.update(
      'card_sets',
      {'name': cardSet.name, 'icon': cardSet.icon},
      where: 'id = ?',
      whereArgs: [cardSet.id],
    );

    // Delete existing cards
    await db.delete(
      'game_cards',
      where: 'card_set_id = ?',
      whereArgs: [cardSet.id],
    );

    // Insert updated cards
    for (var card in cardSet.cards) {
      await db.insert('game_cards', {
        'id': card.id,
        'card_set_id': cardSet.id,
        'name': card.name,
        'description': card.description,
        'emoji': card.emoji,
      });
    }

    return 1;
  }

  Future<int> deleteCardSet(String cardSetId) async {
    final db = await database;

    // Delete cards first (due to foreign key constraint)
    await db.delete(
      'game_cards',
      where: 'card_set_id = ?',
      whereArgs: [cardSetId],
    );

    // Delete card set
    return await db.delete(
      'card_sets',
      where: 'id = ?',
      whereArgs: [cardSetId],
    );
  }

  // Individual Card Operations
  Future<int> insertCard(String cardSetId, GameCard card) async {
    final db = await database;
    return await db.insert('game_cards', {
      'id': card.id,
      'card_set_id': cardSetId,
      'name': card.name,
      'description': card.description,
      'emoji': card.emoji,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateCard(GameCard card) async {
    final db = await database;
    return await db.update(
      'game_cards',
      {'name': card.name, 'description': card.description, 'emoji': card.emoji},
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }

  Future<int> deleteCard(String cardId) async {
    final db = await database;
    return await db.delete('game_cards', where: 'id = ?', whereArgs: [cardId]);
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }

  // Update database_helper.dart with these additional methods
  Future<List<CardSet>> getAllCardSets() async {
    final db = await database;
    final List<Map<String, dynamic>> cardSetMaps = await db.query(
      'card_sets',
      orderBy: 'created_at DESC',
    );

    List<CardSet> cardSets = [];
    for (var cardSetMap in cardSetMaps) {
      final List<Map<String, dynamic>> cardMaps = await db.query(
        'game_cards',
        where: 'card_set_id = ?',
        whereArgs: [cardSetMap['id']],
      );

      List<GameCard> cards =
          cardMaps
              .map(
                (cardMap) => GameCard(
                  id: cardMap['id'],
                  name: cardMap['name'],
                  description: cardMap['description'],
                  emoji: cardMap['emoji'],
                ),
              )
              .toList();

      cardSets.add(
        CardSet(
          id: cardSetMap['id'],
          name: cardSetMap['name'],
          cards: cards,
          isCustom: cardSetMap['is_custom'] == 1,
          icon: cardSetMap['icon'],
        ),
      );
    }

    return cardSets;
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('game_cards');
    await db.delete('card_sets');
  }

  // Update card set with local image path
  Future<int> updateCardSetLocalImagePath(
    String cardSetId,
    String? localPath,
  ) async {
    final db = await database;
    return await db.update(
      'card_sets',
      {'local_icon_path': localPath},
      where: 'id = ?',
      whereArgs: [cardSetId],
    );
  }

  // Update card with local image path
  Future<int> updateCardLocalImagePath(String cardId, String? localPath) async {
    final db = await database;
    return await db.update(
      'game_cards',
      {'local_emoji_path': localPath},
      where: 'id = ?',
      whereArgs: [cardId],
    );
  }

  // Get cards that need image caching
  Future<List<Map<String, dynamic>>> getCardsNeedingImageCache() async {
    final db = await database;
    return await db.rawQuery('''
    SELECT id, emoji FROM game_cards 
    WHERE emoji LIKE 'http%' AND (local_emoji_path IS NULL OR local_emoji_path = '')
  ''');
  }

  // Get card sets that need image caching
  Future<List<Map<String, dynamic>>> getCardSetsNeedingImageCache() async {
    final db = await database;
    return await db.rawQuery('''
    SELECT id, icon FROM card_sets 
    WHERE icon LIKE 'http%' AND (local_icon_path IS NULL OR local_icon_path = '')
  ''');
  }
}
