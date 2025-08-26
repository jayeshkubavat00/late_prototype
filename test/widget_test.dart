// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:inter_city_mob/app.dart';

void main() {
  testWidgets('Login screen displays correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LateApp());

    // Verify that the login screen elements are present
    expect(find.text('Welcome back!'), findsOneWidget);
    expect(find.text('Login to your account'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text("Don't have an account?"), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget);
  });

  testWidgets('Demo credentials button works', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LateApp());

    // Find the demo credentials button and tap it
    await tester.tap(find.text('Use Demo Credentials'));
    await tester.pump();

    // Verify that the email field has been filled
    expect(find.text('test@example.com'), findsOneWidget);
  });
}
