import 'dart:io';
import 'package:sqlite3/sqlite3.dart';

/// Manages the SQLite connection to the English-Khmer dictionary database.
class DictionaryDb {
  final Database db;

  DictionaryDb._(this.db);

  /// Opens the SQLite database at [path] and enables foreign key enforcement.
  factory DictionaryDb.open(String path) {
    final file = File(path);
    if (!file.existsSync()) {
      throw StateError('SQLite database file not found at: ${file.absolute.path}');
    }
    final database = sqlite3.open(file.absolute.path);
    database.execute('PRAGMA foreign_keys = ON;');
    return DictionaryDb._(database);
  }

  /// Runs a SELECT query and returns rows as plain maps.
  List<Map<String, Object?>> query(String sql, [List<Object?> params = const []]) {
    final result = db.select(sql, params);
    return result.map((row) => Map<String, Object?>.from(row)).toList();
  }

  /// Runs a SELECT query and returns the first row or null.
  Map<String, Object?>? queryOne(String sql, [List<Object?> params = const []]) {
    final rows = query(sql, params);
    return rows.isEmpty ? null : rows.first;
  }

  /// Executes a write statement and returns the number of affected rows.
  int execute(String sql, [List<Object?> params = const []]) {
    db.execute(sql, params);
    return db.updatedRows;
  }

  int get lastInsertRowId => db.lastInsertRowId;

  void close() => db.dispose();
}
