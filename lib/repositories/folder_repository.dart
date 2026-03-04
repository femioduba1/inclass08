import '../db/database_helper.dart';
import '../models/folder.dart';

class FolderWithCount {
  final Folder folder;
  final int cardCount;

  FolderWithCount({required this.folder, required this.cardCount});
}

class FolderRepository {
  Future<List<FolderWithCount>> getFoldersWithCounts() async {
    final db = await DatabaseHelper.instance.database;

    final rows = await db.rawQuery('''
      SELECT f.id, f.folder_name, f.timestamp,
             COUNT(c.id) as card_count
      FROM folders f
      LEFT JOIN cards c ON c.folder_id = f.id
      GROUP BY f.id
      ORDER BY f.folder_name ASC
    ''');

    return rows.map((r) {
      final folder = Folder(
        id: r['id'] as int?,
        folderName: r['folder_name'] as String,
        timestamp: r['timestamp'] as String,
      );

      final count = (r['card_count'] as int?) ?? 0;

      return FolderWithCount(folder: folder, cardCount: count);
    }).toList();
  }

  Future<int> insertFolder(Folder folder) async {
    final db = await DatabaseHelper.instance.database;
    return db.insert('folders', folder.toMap());
  }

  Future<int> deleteFolder(int folderId) async {
    final db = await DatabaseHelper.instance.database;
    return db.delete('folders', where: 'id = ?', whereArgs: [folderId]);
  }
}