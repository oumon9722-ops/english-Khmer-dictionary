
import 'database_path_stub.dart'
    if (dart.library.io) 'database_path_io.dart' as platform;

Future<String> prepareDatabase(
  String assetPath,
  String databaseName,
) {
  return platform.prepareDatabase(assetPath, databaseName);
}
