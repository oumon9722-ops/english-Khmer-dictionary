import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

import '../lib/db.dart';
import '../lib/routes.dart';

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
  final dbPath = Platform.environment['DB_PATH'] ?? '../assets/englishkhmer.db';
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;

  final db = DictionaryDb.open(dbPath);
  final router = buildApiRouter(db);

  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(_corsHeaders())
      .addHandler(router.call);

  final server = await shelf_io.serve(handler, InternetAddress.anyIPv4, port);
  print('Dictionary API running at http://localhost:${server.port}');
  print('Swagger UI docs available at http://localhost:${server.port}/docs');

  ProcessSignal.sigint.watch().listen((_) async {
    await server.close(force: true);
    db.close();
    exit(0);
  });
}
