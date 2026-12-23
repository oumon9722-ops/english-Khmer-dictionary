
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

Future<String> prepareDatabase(
  String assetPath,
  String databaseName,
) async {
  final databasesPath = await getDatabasesPath();
  final path = join(databasesPath, databaseName);

  if (!await File(path).exists()) {
    final data = await rootBundle.load(assetPath);

    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );

    await File(path).writeAsBytes(
      bytes,
      flush: true,
    );
  }

  return path;
}
