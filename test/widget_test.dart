// Basic tests for Sportify. Run with:  flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sportify/main.dart';
import 'package:sportify/models/match_model.dart';
import 'package:sportify/services/auth_service.dart';

void main() {
  setUp(() {
    // Fake, empty phone storage for every test.
    SharedPreferences.setMockInitialValues({});
    AuthService.currentUser = null;
  });

  testWidgets('Splash shows tagline then opens Login', (tester) async {
    await tester.pumpWidget(const SportifyApp());
    expect(find.text('YOUR SPORTS. YOUR PASSION.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back!'), findsOneWidget);
  });

  testWidgets('Login form shows errors for empty fields', (tester) async {
    await tester.pumpWidget(const SportifyApp());
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'SIGN IN'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  test('Demo account signs in; wrong password is rejected', () async {
    expect(
      await AuthService.signIn(email: 'admin@sportify.com', password: 'sport123'),
      isNull,
    );
    expect(AuthService.currentUser?.isDemo, isTrue);
    expect(
      await AuthService.signIn(email: 'admin@sportify.com', password: 'nope123'),
      isNotNull,
    );
  });

  test('Sign up creates an account that can sign in later', () async {
    expect(
      await AuthService.signUp(
          name: 'Sara', email: 'Sara@Mail.com', password: 'secret1'),
      isNull,
    );
    await AuthService.signOut();

    expect(
      await AuthService.signIn(email: 'sara@mail.com', password: 'secret1'),
      isNull,
    );
    expect(AuthService.currentUser?.name, 'Sara');
    expect(
      await AuthService.signIn(email: 'sara@mail.com', password: 'wrong'),
      isNotNull,
    );
  });

  test('Sign up rejects duplicate and demo emails', () async {
    await AuthService.signUp(name: 'A', email: 'a@b.com', password: 'secret1');
    expect(
      await AuthService.signUp(name: 'A', email: 'a@b.com', password: 'secret1'),
      isNotNull,
    );
    expect(
      await AuthService.signUp(
          name: 'X', email: 'admin@sportify.com', password: 'secret1'),
      isNotNull,
    );
  });

  test('MatchModel parses API JSON and detects status', () {
    final MatchModel finished = MatchModel.fromJson({
      'idEvent': '1',
      'strEvent': 'A vs B',
      'strHomeTeam': 'A',
      'strAwayTeam': 'B',
      'intHomeScore': '2',
      'intAwayScore': '1',
      'strStatus': 'Match Finished',
      'strTimestamp': '2026-01-01T12:00:00',
    });
    expect(finished.isFinished, isTrue);
    expect(finished.isLive, isFalse);
    expect(finished.hasScore, isTrue);

    final MatchModel live = MatchModel.fromJson(
        {'idEvent': '2', 'strHomeTeam': 'C', 'strAwayTeam': 'D', 'strStatus': '2H'});
    expect(live.isLive, isTrue);

    final MatchModel upcoming = MatchModel.fromJson(
        {'idEvent': '3', 'strHomeTeam': 'E', 'strAwayTeam': 'F', 'strStatus': null});
    expect(upcoming.statusLabel, 'UPCOMING');
  });
}
