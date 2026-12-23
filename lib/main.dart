
import 'package:app/Controller/mydata.dart';
import 'package:app/Screens/aboutapp.dart';
import 'package:app/Screens/detail.dart';
import 'package:app/Screens/favorite.dart';
import 'package:app/Screens/history.dart';
import 'package:app/Screens/home.dart';
import 'package:app/Screens/setting.dart';
import 'package:app/Screens/splash.dart';
import 'package:app/dbhelper.dart';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize database factory based on platform
  if (kIsWeb) {
    // Chrome / Edge
    databaseFactory = databaseFactoryFfiWeb;
  } else if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS) {
    // Desktop
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // 2. Initialize database first
  DBHelper helper = DBHelper();
  await helper.initDB();

  // 3. Load initial dictionary words
  List<Map<String, dynamic>> result =
      await helper.db!.rawQuery(
    "SELECT * FROM englishkhmer WHERE englishword LIKE 'A%' LIMIT 50;",
  );

  // 4. Initialize GetX controller after database
  Get.put(MyData());

  Get.find<MyData>().words.assignAll(result);

  // 5. Run application
  runApp(
    GetMaterialApp(
      title: "Smart Dictionary",
      initialRoute: '/splash',

      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
        ),
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.grey[900],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey[850],
          foregroundColor: Colors.white,
        ),
      ),

      routes: {
        '/splash': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
        '/detail': (context) => const DetailScreen(),
        '/favorite': (context) => const FavoriteScreen(),
        '/history': (context) => const HistoryScreen(),
        '/setting': (context) => const SettingsScreen(),
        '/aboutapp': (context) => const AboutAppScreen(),
      },

      debugShowCheckedModeBanner: false,
    ),
  );
}
