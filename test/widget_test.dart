// Smoke test for the Trainix Flutter app shell.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trainix/app.dart';
import 'package:trainix/strings.dart';

void main() {
  testWidgets('Trainix settings screen is visible', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const TrainixApp());

    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.generateWorkout), findsOneWidget);
  });
}
