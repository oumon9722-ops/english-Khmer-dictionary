import 'package:sqflite/sqflite.dart';

import 'database_path.dart';

class DBHelper {
  Database? db;

  Future<void> initDB() async {
    if (db != null) return;
    db = await loadDB();
  }

  Future<Database> loadDB() async {
    final path = await prepareDatabase(
      'assets/englishkhmer.db',
      'englishkhmer.db',
    );

    final database = await openDatabase(
      path,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON;');
      },
    );

    await _ensureSchema(database);
    return database;
  }

  Future<void> _ensureSchema(Database database) async {
    await database.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_englishkhmer_id ON englishkhmer(id);',
    );
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_englishkhmer_word ON englishkhmer(englishword);',
    );
    await database.execute('''
      CREATE TABLE IF NOT EXISTS favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        word_id INTEGER NOT NULL UNIQUE,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (word_id)
          REFERENCES englishkhmer(id)
          ON DELETE CASCADE
          ON UPDATE CASCADE
      );
    ''');
    await database.execute('''
      CREATE TABLE IF NOT EXISTS history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        word_id INTEGER NOT NULL,
        searched_query TEXT,
        viewed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (word_id)
          REFERENCES englishkhmer(id)
          ON DELETE CASCADE
          ON UPDATE CASCADE
      );
    ''');
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_history_viewed_at ON history(viewed_at DESC);',
    );
    await database.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      );
    ''');
  }

  // Get all words
  Future<List<Map<String, dynamic>>> getAllWords() async {
    await initDB();
    return await db!.query('englishkhmer');
  }

  // Search by English word
  Future<List<Map<String, dynamic>>> searchWord(String text) async {
    await initDB();

    return await db!.rawQuery('''
      SELECT * FROM englishkhmer
      WHERE englishword LIKE ?
      ORDER BY
        CASE
          WHEN englishword = ? THEN 1
          WHEN englishword LIKE ? THEN 2
          ELSE 3
        END ASC,
        englishword ASC
      LIMIT 100;
    ''', [
      '%$text%',
      text,
      '$text%',
    ]);
  }

  // Insert new word and return its assigned id
  Future<int> insertWord({
    required String englishword,
    required String englishphonetic,
    required String khmerphonetic,
    required String partofspeech,
    String khmerdef = '',
  }) async {
    await initDB();

    final maxIdResult = await db!.rawQuery(
      'SELECT MAX(id) as max_id FROM englishkhmer',
    );

    int nextId = 1;
    if (maxIdResult.isNotEmpty && maxIdResult[0]['max_id'] != null) {
      nextId = (maxIdResult[0]['max_id'] as num).toInt() + 1;
    }

    await db!.insert(
      'englishkhmer',
      {
        'id': nextId,
        'englishword': englishword,
        'englishphonetic': englishphonetic,
        'khmerphonetic': khmerphonetic,
        'partofspeech': partofspeech,
        'khmerdef': khmerdef,
      },
    );

    return nextId;
  }

  // Update word
  Future<int> updateWord(Map<String, dynamic> word) async {
    await initDB();

    return await db!.update(
      'englishkhmer',
      word,
      where: 'id = ?',
      whereArgs: [word['id']],
    );
  }

  // Favorites operations
  Future<List<Map<String, dynamic>>> getFavorites() async {
    await initDB();

    return await db!.rawQuery('''
      SELECT englishkhmer.*
      FROM favorites
      INNER JOIN englishkhmer
      ON favorites.word_id = englishkhmer.id
      ORDER BY favorites.id DESC;
    ''');
  }

  Future<int> addFavorite(Map<String, dynamic> word) async {
    await initDB();

    return await db!.insert(
      'favorites',
      {'word_id': word['id']},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<int> removeFavorite(String englishword) async {
    await initDB();

    return await db!.rawDelete('''
      DELETE FROM favorites
      WHERE word_id IN (
        SELECT id FROM englishkhmer
        WHERE englishword = ?
      );
    ''', [englishword]);
  }

  Future<int> clearFavorites() async {
    await initDB();
    return await db!.delete('favorites');
  }

  // History operations
  Future<List<Map<String, dynamic>>> getHistory() async {
    await initDB();

    return await db!.rawQuery('''
      SELECT
        history.id AS history_id,
        history.searched_query,
        history.viewed_at,
        englishkhmer.*
      FROM history
      INNER JOIN englishkhmer
      ON history.word_id = englishkhmer.id
      ORDER BY history.viewed_at DESC
      LIMIT 100;
    ''');
  }

  Future<int> addHistory(Map<String, dynamic> word) async {
    await initDB();

    return await db!.insert(
      'history',
      {
        'word_id': word['id'],
        'searched_query': word['englishword'] ?? '',
      },
    );
  }

  Future<int> deleteHistoryByWord(String englishword) async {
    await initDB();

    return await db!.rawDelete('''
      DELETE FROM history
      WHERE word_id IN (
        SELECT id FROM englishkhmer
        WHERE englishword = ?
      );
    ''', [englishword]);
  }

  Future<int> clearHistory() async {
    await initDB();
    return await db!.delete('history');
  }
}
