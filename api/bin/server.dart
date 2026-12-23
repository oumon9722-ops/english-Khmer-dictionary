
import 'dart:io';
import 'dart:developer' as developer;

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

// Import from dictionary_api package
import 'package:dictionary_api/db.dart';
import 'package:dictionary_api/routes.dart';

Middleware _corsHeaders() {
  const headers = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept',
  };

  return (Handler innerHandler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: headers);
      }

      final response = await innerHandler(request);
      return response.change(headers: headers);
    };
  };
}

Future<void> main() async {
  // Database configuration
  final dbPath =
      Platform.environment['DB_PATH'] ?? '../assets/englishkhmer.db';

  // Server port
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;

  // Open SQLite database
  final db = DictionaryDb.open(dbPath);

  // Create API router
  final router = buildApiRouter(db);

  // Configure middleware
  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(_corsHeaders())
      .addHandler(router.call);

  // Start API server
  final server = await shelf_io.serve(
    handler,
    InternetAddress.anyIPv4,
    port,
  );

  developer.log(
    'Dictionary API running at http://localhost:${server.port}',
  );

  developer.log(
    'Swagger UI docs available at http://localhost:${server.port}/docs',
  );

  // Handle server shutdown
  ProcessSignal.sigint.watch().listen((_) async {
    developer.log('Shutting down Dictionary API...');

    await server.close(force: true);
    db.close();

    exit(0);
  });
}
