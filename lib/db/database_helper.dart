import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('cards.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        // MUST enable foreign keys in SQLite
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE folders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        folder_name TEXT NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        card_name TEXT NOT NULL,
        suit TEXT NOT NULL,
        image_url TEXT,
        folder_id INTEGER NOT NULL,
        FOREIGN KEY (folder_id) REFERENCES folders (id) ON DELETE CASCADE
      )
    ''');

    // Prepopulate folders + cards
    await _prepopulate(db);
  }

  Future<void> _prepopulate(Database db) async {
    final now = DateTime.now().toIso8601String();

    // 4 folders (safe choice)
    final suits = ['Hearts', 'Spades', 'Diamonds', 'Clubs'];

    // Insert folders and store their generated ids
    final Map<String, int> folderIds = {};

    for (final suit in suits) {
      final id = await db.insert('folders', {
        'folder_name': suit,
        'timestamp': now,
      });
      folderIds[suit] = id;
    }

    // Card ranks
    final ranks = [
      'Ace', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'Jack', 'Queen', 'King'
    ];

    // If you have asset images, keep a consistent naming scheme.
    // Example scheme (you can change it later):
    // assets/cards/ace_of_hearts.png, 2_of_hearts.png, ... king_of_spades.png
    String assetPath(String rank, String suit) {
      final r = rank.toLowerCase();
      final s = suit.toLowerCase();
      return 'assets/cards/${r}_of_${s}.png';
    }

    for (final suit in suits) {
      for (final rank in ranks) {
        await db.insert('cards', {
          'card_name': rank,
          'suit': suit,
          'image_url': assetPath(rank, suit),
          'folder_id': folderIds[suit]!,
        });
      }
    }
  }

  // Debug helper to quickly check counts
  Future<int> countRows(String table) async {
    final db = await instance.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM $table');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }
}