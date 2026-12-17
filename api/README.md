# English-Khmer Dictionary REST API (Dart Shelf)

REST API server over `../assets/englishkhmer.db` with Swagger / OpenAPI 3.0 documentation.

## Run

From the `api/` folder:

```bash
dart pub get
dart run bin/server.dart
```

- Server: `http://localhost:8080`
- Swagger UI: `http://localhost:8080/docs`
- OpenAPI JSON: `http://localhost:8080/openapi.json`

Optional environment variables:
- `PORT` (default: `8080`)
- `DB_PATH` (default: `../assets/englishkhmer.db`)

## Endpoints

- `GET /health`
- `GET /api/words?q=book&limit=20&offset=0`
- `GET /api/words/:id`
- `POST /api/words`
- `PUT /api/words/:id`
- `DELETE /api/words/:id`
- `GET /api/favorites`
- `POST /api/favorites` (`{"word_id": 1}`)
- `DELETE /api/favorites/:wordId`
- `DELETE /api/favorites`
- `GET /api/history?limit=50`
- `POST /api/history` (`{"word_id": 1, "searched_query": "A"}`)
- `DELETE /api/history/:id`
- `DELETE /api/history`
- `GET /api/settings`
- `PUT /api/settings/:key` (`{"value": "true"}`)
