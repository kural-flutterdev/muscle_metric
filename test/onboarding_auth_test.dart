import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:muscle_metric/widgets/google_sign_in_button.dart';
import 'package:muscle_metric/views/auth/login_screen.dart';
import 'package:muscle_metric/views/onboarding/onboarding_screen.dart';
import 'package:muscle_metric/providers/user_preferences_provider.dart';

import 'package:muscle_metric/views/settings/settings_screen.dart';
import 'package:muscle_metric/services/auth_service.dart';

void main() {
  group('Google Sign-In & Login UI Tests', () {
    testWidgets('GoogleSignInButton renders GoogleLogo and text and handles tap', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: GoogleSignInButton(
                text: 'Sign in with Google',
                onPressed: () {
                  tapped = true;
                },
              ),
            ),
          ),
        ),
      );

      expect(find.text('Sign in with Google'), findsOneWidget);
      expect(find.byType(GoogleLogo), findsOneWidget);

      await tester.tap(find.byType(GoogleSignInButton));
      expect(tapped, isTrue);
    });

    testWidgets('GoogleSignInButton displays progress indicator when loading', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: GoogleSignInButton(
                isLoading: true,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Continue with Google'), findsNothing);
    });

    testWidgets('LoginScreen displays app icon branding and Google sign-in button', (tester) async {
      final prefsProvider = UserPreferencesProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<UserPreferencesProvider>.value(
          value: prefsProvider,
          child: const MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('MUSCLEMETRIC'), findsOneWidget);
      expect(find.text('YOUR PERSONAL FITNESS OS'), findsOneWidget);
      expect(find.byType(GoogleSignInButton), findsOneWidget);
      expect(find.text('Sign in with Google'), findsOneWidget);
      expect(find.text('Continue as Guest'), findsOneWidget);
    });
  });

  group('Onboarding 4-Step Flow Tests', () {
    testWidgets('OnboardingScreen starts at Step 1 with Name, Goal, and Experience and advances to Step 2', (tester) async {
      final prefsProvider = UserPreferencesProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<UserPreferencesProvider>.value(
          value: prefsProvider,
          child: const MaterialApp(
            home: OnboardingScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Step 1 titles & elements
      expect(find.textContaining('Step 01 / Initialize'), findsOneWidget);
      expect(find.textContaining('Welcome to'), findsOneWidget);
      expect(find.text("What's your name?"), findsOneWidget);
      expect(find.text('Build Muscle'), findsOneWidget);
      expect(find.text('Get Stronger'), findsOneWidget);
      expect(find.text('Beginner'), findsOneWidget);
      expect(find.text('Intermediate'), findsOneWidget);

      // Advance to Step 2
      final nextBtn = find.text('Continue');
      expect(nextBtn, findsOneWidget);
      await tester.tap(nextBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Step 2 titles & elements
      expect(find.textContaining('STEP 02 / ANATOMY'), findsOneWidget);
      expect(find.text('What do you\nwant to train?'), findsOneWidget);
      expect(find.text('Chest'), findsOneWidget);
      expect(find.text('Push / Pull / Legs'), findsOneWidget);
    });
  });

  group('Settings Screen Name Change Tests', () {
    testWidgets('Change Name button in Settings opens dialog and SAVE button updates user name', (tester) async {
      final prefsProvider = UserPreferencesProvider();
      await prefsProvider.updatePreferences(name: 'Initial Athlete');

      await tester.pumpWidget(
        ChangeNotifierProvider<UserPreferencesProvider>.value(
          value: prefsProvider,
          child: const MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify initial name is displayed
      expect(find.text('Change Name'), findsOneWidget);
      expect(find.text('Name: Initial Athlete'), findsOneWidget);

      // Tap Change Name
      await tester.tap(find.text('Change Name'));
      await tester.pumpAndSettle();

      // Dialog is open
      expect(find.text('Enter your new athlete display name:'), findsOneWidget);
      expect(find.text('SAVE'), findsOneWidget);

      // Enter new name
      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);
      await tester.enterText(textField, 'Champion Titan');
      await tester.pump();

      // Tap SAVE
      await tester.tap(find.text('SAVE'));
      await tester.pumpAndSettle();

      // Verify name is updated in provider and in UI
      expect(prefsProvider.preferences.name, 'Champion Titan');
      expect(find.text('Name: Champion Titan'), findsOneWidget);
    });

    testWidgets('Settings screen shows Google Account card with Sign In option', (tester) async {
      final prefsProvider = UserPreferencesProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<UserPreferencesProvider>.value(
          value: prefsProvider,
          child: const MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('GOOGLE ACCOUNT'), findsOneWidget);
      expect(find.text('Guest / Offline Mode'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });
  });

  group('AuthService & Guest Flow Tests', () {
    test('AuthService has valid web client ID configured', () {
      expect(AuthService.serverClientId, isNotEmpty);
      expect(AuthService.serverClientId, contains('.apps.googleusercontent.com'));
    });

    testWidgets('LoginScreen Continue as Guest sets isOnboarded to true and triggers navigation', (tester) async {
      final prefsProvider = UserPreferencesProvider();
      expect(prefsProvider.preferences.isOnboarded, isFalse);
      bool navigated = false;

      await tester.pumpWidget(
        ChangeNotifierProvider<UserPreferencesProvider>.value(
          value: prefsProvider,
          child: MaterialApp(
            home: LoginScreen(
              onNavigateToHome: () {
                navigated = true;
              },
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final guestBtn = find.text('Continue as Guest');
      expect(guestBtn, findsOneWidget);
      await tester.tap(guestBtn);
      await tester.pump();

      expect(prefsProvider.preferences.isOnboarded, isTrue);
      expect(navigated, isTrue);
    });

    testWidgets('LoginScreen SKIP button sets isOnboarded to true and triggers navigation', (tester) async {
      final prefsProvider = UserPreferencesProvider();
      expect(prefsProvider.preferences.isOnboarded, isFalse);
      bool navigated = false;

      await tester.pumpWidget(
        ChangeNotifierProvider<UserPreferencesProvider>.value(
          value: prefsProvider,
          child: MaterialApp(
            home: LoginScreen(
              onNavigateToHome: () {
                navigated = true;
              },
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final skipBtn = find.text('SKIP');
      expect(skipBtn, findsOneWidget);
      await tester.tap(skipBtn);
      await tester.pump();

      expect(prefsProvider.preferences.isOnboarded, isTrue);
      expect(navigated, isTrue);
    });
  });
}
