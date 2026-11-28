import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_story_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App boots and shows the loading screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const LifeStoryApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}