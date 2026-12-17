/// OpenAPI 3.0.3 specification for the English-Khmer Dictionary REST API.
Map<String, Object?> buildOpenApiSpec() {
  const idParam = {
    'name': 'id',
    'in': 'path',
    'required': true,
    'schema': {'type': 'integer'},
  };

  const wordSchema = {
    'type': 'object',
    'properties': {
      'id': {'type': 'integer', 'example': 1},
      'englishword': {'type': 'string', 'example': 'book'},
      'partofspeech': {'type': 'string', 'nullable': true, 'example': 'noun'},
      'englishphonetic': {'type': 'string', 'nullable': true, 'example': 'bʊk'},
      'khmerphonetic': {'type': 'string', 'nullable': true, 'example': 'ប៊ុកខ៍'},
      'khmerdef': {'type': 'string', 'nullable': true, 'example': '<p>សៀវភៅ</p>'},
    },
  };

  const wordInputSchema = {
    'type': 'object',
    'required': ['englishword'],
    'properties': {
      'englishword': {'type': 'string', 'example': 'hello'},
      'partofspeech': {'type': 'string', 'example': 'interjection'},
      'englishphonetic': {'type': 'string', 'example': 'həˈləʊ'},
      'khmerphonetic': {'type': 'string', 'example': 'ហេឡូ'},
      'khmerdef': {'type': 'string', 'example': '<p>សួស្តី</p>'},
    },
  };

  return {
    'openapi': '3.0.3',
    'info': {
      'title': 'English-Khmer Dictionary API',
      'version': '1.0.0',
      'description': 'Dart Shelf REST API backed by assets/englishkhmer.db (englishkhmer, favorites, history, app_settings).',
    },
    'servers': [
      {'url': '/', 'description': 'Current server'},
    ],
    'tags': [
      {'name': 'System', 'description': 'Health check'},
      {'name': 'Words', 'description': 'Dictionary entries (englishkhmer table)'},
      {'name': 'Favorites', 'description': 'Bookmarked words (favorites table)'},
      {'name': 'History', 'description': 'Lookup history (history table)'},
      {'name': 'Settings', 'description': 'App preferences (app_settings table)'},
    ],
    'components': {
      'schemas': {
        'Word': wordSchema,
        'WordInput': wordInputSchema,
      },
    },
    'paths': {
      '/health': {
        'get': {
          'tags': ['System'],
          'summary': 'Check server and database health',
          'responses': {
            '200': {'description': 'Database counts and status'},
          },
        },
      },
      '/api/words': {
        'get': {
          'tags': ['Words'],
          'summary': 'Search or list dictionary words',
          'parameters': [
            {'name': 'q', 'in': 'query', 'schema': {'type': 'string'}, 'description': 'Search term for englishword'},
            {'name': 'limit', 'in': 'query', 'schema': {'type': 'integer', 'default': 50}},
            {'name': 'offset', 'in': 'query', 'schema': {'type': 'integer', 'default': 0}},
          ],
          'responses': {
            '200': {'description': 'Matching words list'},
          },
        },
        'post': {
          'tags': ['Words'],
          'summary': 'Create a new dictionary word',
          'requestBody': {
            'required': true,
            'content': {
              'application/json': {'schema': {'\$ref': '#/components/schemas/WordInput'}},
            },
          },
          'responses': {
            '201': {'description': 'Created word'},
            '400': {'description': 'Validation error'},
          },
        },
      },
      '/api/words/{id}': {
        'get': {
          'tags': ['Words'],
          'summary': 'Get a word by ID',
          'parameters': [idParam],
          'responses': {
            '200': {'description': 'Word details'},
            '404': {'description': 'Word not found'},
          },
        },
        'put': {
          'tags': ['Words'],
          'summary': 'Update an existing word',
          'parameters': [idParam],
          'requestBody': {
            'required': true,
            'content': {
              'application/json': {'schema': {'\$ref': '#/components/schemas/WordInput'}},
            },
          },
          'responses': {
            '200': {'description': 'Updated word'},
            '404': {'description': 'Word not found'},
          },
        },
        'delete': {
          'tags': ['Words'],
          'summary': 'Delete a word (cascades to favorites and history)',
          'parameters': [idParam],
          'responses': {
            '200': {'description': 'Deleted'},
            '404': {'description': 'Word not found'},
          },
        },
      },
      '/api/favorites': {
        'get': {
          'tags': ['Favorites'],
          'summary': 'List all favorited words',
          'responses': {'200': {'description': 'Favorites joined with englishkhmer'}},
        },
        'post': {
          'tags': ['Favorites'],
          'summary': 'Add a word to favorites',
          'requestBody': {
            'required': true,
            'content': {
              'application/json': {
                'schema': {
                  'type': 'object',
                  'required': ['word_id'],
                  'properties': {'word_id': {'type': 'integer', 'example': 1}},
                },
              },
            },
          },
          'responses': {
            '201': {'description': 'Added to favorites'},
            '400': {'description': 'Invalid word_id or duplicate'},
          },
        },
        'delete': {
          'tags': ['Favorites'],
          'summary': 'Clear all favorites',
          'responses': {'200': {'description': 'All favorites cleared'}},
        },
      },
      '/api/favorites/{wordId}': {
        'delete': {
          'tags': ['Favorites'],
          'summary': 'Remove a word from favorites by word_id',
          'parameters': [
            {'name': 'wordId', 'in': 'path', 'required': true, 'schema': {'type': 'integer'}},
          ],
          'responses': {
            '200': {'description': 'Removed from favorites'},
            '404': {'description': 'Favorite not found'},
          },
        },
      },
      '/api/history': {
        'get': {
          'tags': ['History'],
          'summary': 'List lookup history (newest first)',
          'parameters': [
            {'name': 'limit', 'in': 'query', 'schema': {'type': 'integer', 'default': 50}},
          ],
          'responses': {'200': {'description': 'History entries joined with englishkhmer'}},
        },
        'post': {
          'tags': ['History'],
          'summary': 'Record a word lookup in history',
          'requestBody': {
            'required': true,
            'content': {
              'application/json': {
                'schema': {
                  'type': 'object',
                  'required': ['word_id'],
                  'properties': {
                    'word_id': {'type': 'integer', 'example': 1},
                    'searched_query': {'type': 'string', 'example': 'A'},
                  },
                },
              },
            },
          },
          'responses': {
            '201': {'description': 'History entry created'},
            '400': {'description': 'Invalid word_id'},
          },
        },
        'delete': {
          'tags': ['History'],
          'summary': 'Clear all lookup history',
          'responses': {'200': {'description': 'History cleared'}},
        },
      },
      '/api/history/{id}': {
        'delete': {
          'tags': ['History'],
          'summary': 'Delete a single history entry by id',
          'parameters': [idParam],
          'responses': {
            '200': {'description': 'Deleted'},
            '404': {'description': 'History entry not found'},
          },
        },
      },
      '/api/settings': {
        'get': {
          'tags': ['Settings'],
          'summary': 'List all saved app settings',
          'responses': {'200': {'description': 'Settings list'}},
        },
      },
      '/api/settings/{key}': {
        'put': {
          'tags': ['Settings'],
          'summary': 'Create or update a setting by key',
          'parameters': [
            {'name': 'key', 'in': 'path', 'required': true, 'schema': {'type': 'string', 'example': 'is_dark_mode'}},
          ],
          'requestBody': {
            'required': true,
            'content': {
              'application/json': {
                'schema': {
                  'type': 'object',
                  'required': ['value'],
                  'properties': {'value': {'type': 'string', 'example': 'true'}},
                },
              },
            },
          },
          'responses': {'200': {'description': 'Setting saved'}},
        },
      },
    },
  };
}

/// HTML page serving Swagger UI loaded with /openapi.json.
const String swaggerUiHtml = '''<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>English-Khmer Dictionary API Docs</title>
  <link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist@5/swagger-ui.css" />
</head>
<body>
  <div id="swagger-ui"></div>
  <script src="https://unpkg.com/swagger-ui-dist@5/swagger-ui-bundle.js"></script>
  <script>
    window.onload = () => {
      SwaggerUIBundle({
        url: '/openapi.json',
        dom_id: '#swagger-ui',
      });
    };
  </script>
</body>
</html>
''';
