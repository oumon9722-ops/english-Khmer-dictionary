import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:sqlite3/sqlite3.dart';

import 'db.dart';
import 'openapi.dart';

/// Builds all REST API, health, and Swagger documentation routes.
Router buildApiRouter(DictionaryDb db) {
  final router = Router();

  // Docs & Health
  router.get('/', (Request req) => Response.movedPermanently('/docs'));
  router.get('/docs', (Request req) {
    return Response.ok(swaggerUiHtml, headers: {'content-type': 'text/html; charset=utf-8'});
  });
  router.get('/openapi.json', (Request req) => _json(buildOpenApiSpec()));

  router.get('/health', (Request req) {
    final counts = {
      'englishkhmer': db.queryOne('SELECT COUNT(*) AS count FROM englishkhmer')!['count'],
      'favorites': db.queryOne('SELECT COUNT(*) AS count FROM favorites')!['count'],
      'history': db.queryOne('SELECT COUNT(*) AS count FROM history')!['count'],
      'app_settings': db.queryOne('SELECT COUNT(*) AS count FROM app_settings')!['count'],
    };
    return _json({'status': 'ok', 'tables': counts});
  });

  // Words (englishkhmer)
  router.get('/api/words', (Request req) {
    final q = (req.url.queryParameters['q'] ?? '').trim();
    final limit = _parseClampedInt(req.url.queryParameters['limit'], 50, 1, 200);
    final offset = _parseClampedInt(req.url.queryParameters['offset'], 0, 0, 1000000);

    final rows = q.isEmpty
        ? db.query(
            'SELECT * FROM englishkhmer ORDER BY id ASC LIMIT ? OFFSET ?;',
            [limit, offset],
          )
        : db.query(
            '''
            SELECT * FROM englishkhmer
            WHERE englishword LIKE ?
            ORDER BY
              CASE
                WHEN englishword = ? THEN 1
                WHEN englishword LIKE ? THEN 2
                ELSE 3
              END ASC,
              englishword ASC
            LIMIT ? OFFSET ?;
            ''',
            ['%$q%', q, '$q%', limit, offset],
          );

    return _json({'count': rows.length, 'limit': limit, 'offset': offset, 'data': rows});
  });

  router.get('/api/words/<id>', (Request req, String idRaw) {
    final id = int.tryParse(idRaw);
    if (id == null) return _error(400, 'Invalid word id');

    final row = db.queryOne('SELECT * FROM englishkhmer WHERE id = ?;', [id]);
    if (row == null) return _error(404, 'Word not found');
    return _json({'data': row});
  });

  router.post('/api/words', (Request req) async {
    final body = await _readJsonBody(req);
    if (body == null) return _error(400, 'Invalid JSON body');

    final englishword = (body['englishword'] as String?)?.trim() ?? '';
    if (englishword.isEmpty) {
      return _error(400, 'Field "englishword" is required');
    }

    return _runDbWrite(() {
      final maxRow = db.queryOne('SELECT COALESCE(MAX(id), 0) AS max_id FROM englishkhmer;');
      final nextId = (maxRow!['max_id'] as int) + 1;

      db.execute(
        '''
        INSERT INTO englishkhmer (id, englishword, partofspeech, englishphonetic, khmerphonetic, khmerdef)
        VALUES (?, ?, ?, ?, ?, ?);
        ''',
        [
          nextId,
          englishword,
          body['partofspeech']?.toString(),
          body['englishphonetic']?.toString(),
          body['khmerphonetic']?.toString(),
          body['khmerdef']?.toString(),
        ],
      );

      final created = db.queryOne('SELECT * FROM englishkhmer WHERE id = ?;', [nextId]);
      return _json({'data': created}, status: 201);
    });
  });

  router.put('/api/words/<id>', (Request req, String idRaw) async {
    final id = int.tryParse(idRaw);
    if (id == null) return _error(400, 'Invalid word id');

    final existing = db.queryOne('SELECT * FROM englishkhmer WHERE id = ?;', [id]);
    if (existing == null) return _error(404, 'Word not found');

    final body = await _readJsonBody(req);
    if (body == null) return _error(400, 'Invalid JSON body');

    final englishword = (body['englishword'] as String?)?.trim() ?? existing['englishword'] as String;
    if (englishword.isEmpty) return _error(400, 'Field "englishword" cannot be empty');

    return _runDbWrite(() {
      db.execute(
        '''
        UPDATE englishkhmer
        SET englishword = ?, partofspeech = ?, englishphonetic = ?, khmerphonetic = ?, khmerdef = ?
        WHERE id = ?;
        ''',
        [
          englishword,
          body.containsKey('partofspeech') ? body['partofspeech']?.toString() : existing['partofspeech'],
          body.containsKey('englishphonetic') ? body['englishphonetic']?.toString() : existing['englishphonetic'],
          body.containsKey('khmerphonetic') ? body['khmerphonetic']?.toString() : existing['khmerphonetic'],
          body.containsKey('khmerdef') ? body['khmerdef']?.toString() : existing['khmerdef'],
          id,
        ],
      );

      final updated = db.queryOne('SELECT * FROM englishkhmer WHERE id = ?;', [id]);
      return _json({'data': updated});
    });
  });

  router.delete('/api/words/<id>', (Request req, String idRaw) {
    final id = int.tryParse(idRaw);
    if (id == null) return _error(400, 'Invalid word id');

    final affected = db.execute('DELETE FROM englishkhmer WHERE id = ?;', [id]);
    if (affected == 0) return _error(404, 'Word not found');
    return _json({'deleted': true, 'id': id});
  });

  // Favorites
  router.get('/api/favorites', (Request req) {
    final rows = db.query('''
      SELECT f.id AS favorite_id, f.word_id, f.created_at,
             e.englishword, e.partofspeech, e.englishphonetic, e.khmerphonetic, e.khmerdef
      FROM favorites f
      JOIN englishkhmer e ON e.id = f.word_id
      ORDER BY f.created_at DESC, f.id DESC;
    ''');
    return _json({'count': rows.length, 'data': rows});
  });

  router.post('/api/favorites', (Request req) async {
    final body = await _readJsonBody(req);
    if (body == null) return _error(400, 'Invalid JSON body');

    final wordId = body['word_id'];
    if (wordId is! int) return _error(400, 'Integer field "word_id" is required');

    return _runDbWrite(() {
      db.execute('INSERT INTO favorites (word_id) VALUES (?);', [wordId]);
      final row = db.queryOne(
        '''
        SELECT f.id AS favorite_id, f.word_id, f.created_at,
               e.englishword, e.partofspeech, e.englishphonetic, e.khmerphonetic, e.khmerdef
        FROM favorites f
        JOIN englishkhmer e ON e.id = f.word_id
        WHERE f.id = ?;
        ''',
        [db.lastInsertRowId],
      );
      return _json({'data': row}, status: 201);
    });
  });

  router.delete('/api/favorites/<wordId>', (Request req, String wordIdRaw) {
    final wordId = int.tryParse(wordIdRaw);
    if (wordId == null) return _error(400, 'Invalid word_id');

    final affected = db.execute('DELETE FROM favorites WHERE word_id = ?;', [wordId]);
    if (affected == 0) return _error(404, 'Favorite not found');
    return _json({'deleted': true, 'word_id': wordId});
  });

  router.delete('/api/favorites', (Request req) {
    final affected = db.execute('DELETE FROM favorites;');
    return _json({'cleared': true, 'deleted_count': affected});
  });

  // History
  router.get('/api/history', (Request req) {
    final limit = _parseClampedInt(req.url.queryParameters['limit'], 50, 1, 200);
    final rows = db.query(
      '''
      SELECT h.id AS history_id, h.word_id, h.searched_query, h.viewed_at,
             e.englishword, e.partofspeech, e.englishphonetic, e.khmerphonetic, e.khmerdef
      FROM history h
      JOIN englishkhmer e ON e.id = h.word_id
      ORDER BY h.viewed_at DESC, h.id DESC
      LIMIT ?;
      ''',
      [limit],
    );
    return _json({'count': rows.length, 'data': rows});
  });

  router.post('/api/history', (Request req) async {
    final body = await _readJsonBody(req);
    if (body == null) return _error(400, 'Invalid JSON body');

    final wordId = body['word_id'];
    if (wordId is! int) return _error(400, 'Integer field "word_id" is required');

    final searchedQuery = body['searched_query']?.toString();

    return _runDbWrite(() {
      db.execute(
        'INSERT INTO history (word_id, searched_query) VALUES (?, ?);',
        [wordId, searchedQuery],
      );
      final row = db.queryOne(
        '''
        SELECT h.id AS history_id, h.word_id, h.searched_query, h.viewed_at,
               e.englishword, e.partofspeech, e.englishphonetic, e.khmerphonetic, e.khmerdef
        FROM history h
        JOIN englishkhmer e ON e.id = h.word_id
        WHERE h.id = ?;
        ''',
        [db.lastInsertRowId],
      );
      return _json({'data': row}, status: 201);
    });
  });

  router.delete('/api/history/<id>', (Request req, String idRaw) {
    final id = int.tryParse(idRaw);
    if (id == null) return _error(400, 'Invalid history id');

    final affected = db.execute('DELETE FROM history WHERE id = ?;', [id]);
    if (affected == 0) return _error(404, 'History entry not found');
    return _json({'deleted': true, 'id': id});
  });

  router.delete('/api/history', (Request req) {
    final affected = db.execute('DELETE FROM history;');
    return _json({'cleared': true, 'deleted_count': affected});
  });

  // App Settings
  router.get('/api/settings', (Request req) {
    final rows = db.query('SELECT key, value, updated_at FROM app_settings ORDER BY key ASC;');
    return _json({'count': rows.length, 'data': rows});
  });

  router.put('/api/settings/<key>', (Request req, String key) async {
    final trimmedKey = key.trim();
    if (trimmedKey.isEmpty) return _error(400, 'Setting key cannot be empty');

    final body = await _readJsonBody(req);
    if (body == null || !body.containsKey('value') || body['value'] == null) {
      return _error(400, 'Field "value" is required');
    }

    final value = body['value'].toString();
    db.execute(
      '''
      INSERT INTO app_settings (key, value, updated_at)
      VALUES (?, ?, CURRENT_TIMESTAMP)
      ON CONFLICT(key) DO UPDATE SET
        value = excluded.value,
        updated_at = CURRENT_TIMESTAMP;
      ''',
      [trimmedKey, value],
    );

    final row = db.queryOne('SELECT key, value, updated_at FROM app_settings WHERE key = ?;', [trimmedKey]);
    return _json({'data': row});
  });

  return router;
}

int _parseClampedInt(String? raw, int fallback, int min, int max) {
  final parsed = int.tryParse(raw ?? '');
  if (parsed == null) return fallback;
  if (parsed < min) return min;
  if (parsed > max) return max;
  return parsed;
}

Future<Map<String, Object?>?> _readJsonBody(Request req) async {
  try {
    final raw = await req.readAsString();
    if (raw.trim().isEmpty) return null;
    final decoded = jsonDecode(raw);
    return decoded is Map<String, Object?> ? decoded : null;
  } catch (_) {
    return null;
  }
}

Response _runDbWrite(Response Function() action) {
  try {
    return action();
  } on SqliteException catch (e) {
    final isConstraint = e.resultCode == 19; // SQLITE_CONSTRAINT
    return _error(isConstraint ? 400 : 500, e.message);
  }
}

Response _json(Object body, {int status = 200}) {
  return Response(
    status,
    body: jsonEncode(body),
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

Response _error(int status, String message) {
  return _json({'error': message}, status: status);
}
