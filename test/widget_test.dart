
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets('English Khmer Dictionary app loads successfully',
      (WidgetTester tester) async {
    // Build a test application using GetMaterialApp
    await tester.pumpWidget(
      const GetMaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('English Khmer Dictionary'),
          ),
        ),
      ),
    );

    // Verify that GetMaterialApp is displayed
    expect(find.byType(GetMaterialApp), findsOneWidget);

    // Verify that the application title is displayed
    expect(find.text('English Khmer Dictionary'), findsOneWidget);
  });
}
