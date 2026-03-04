import '../db/database_helper.dart';
import '../models/playing_card.dart';

class CardRepository {
  Future<List<PlayingCard>> getCardsByFolder(int folderId) async {
    final db = await DatabaseHelper.instance.database;

    final rows = await db.query(
      'cards',
      where: 'folder_id = ?',
      whereArgs: [folderId],
      orderBy: 'id ASC',
    );

    return rows.map((r) => PlayingCard.fromMap(r)).toList();
  }

  Future<int> insertCard(PlayingCard card) async {
    final db = await DatabaseHelper.instance.database;
    return db.insert('cards', card.toMap());
  }

  Future<int> updateCard(PlayingCard card) async {
    final db = await DatabaseHelper.instance.database;
    return db.update(
      'cards',
      card.toMap(),
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }

  Future<int> deleteCard(int cardId) async {
    final db = await DatabaseHelper.instance.database;
    return db.delete('cards', where: 'id = ?', whereArgs: [cardId]);
  }
}