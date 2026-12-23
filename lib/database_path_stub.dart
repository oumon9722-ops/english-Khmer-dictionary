
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

Future<String> prepareDatabase(
  String assetPath,
  String databaseName,
) async {
  // Check whether the database already exists in browser storage.
  final exists = await databaseFactory.databaseExists(databaseName);

  if (!exists) {
    // Load database from Flutter assets.
    final data = await rootBundle.load(assetPath);

    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );

    // Save database bytes into browser IndexedDB.
    await databaseFactory.writeDatabaseBytes(
      databaseName,
      bytes,
    );
  }

  return databaseName;
}
