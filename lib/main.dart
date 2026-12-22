import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/hive_service.dart';
import 'providers/user_preferences_provider.dart';
import 'providers/workout_provider.dart';
import 'providers/measurement_provider.dart';
import 'providers/photo_provider.dart';
import 'providers/supplement_provider.dart';
import 'providers/goal_provider.dart';
import 'providers/journal_provider.dart';
import 'providers/import_provider.dart';
import 'core/theme/app_theme.dart';
import 'views/main_navigation.dart';
import 'views/onboarding/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Central Hive Box Initialization
  final hiveService = HiveService();
  await hiveService.init();

  // Firebase Initialization
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase initialization note: $e");
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserPreferencesProvider()),
        ChangeNotifierProvider(create: (_) => WorkoutProvider()),
        ChangeNotifierProvider(create: (_) => MeasurementProvider()),
        ChangeNotifierProvider(create: (_) => PhotoProvider()),
        ChangeNotifierProvider(create: (_) => SupplementProvider()),
        ChangeNotifierProvider(create: (_) => GoalProvider()),
        ChangeNotifierProvider(create: (_) => JournalProvider()),
        ChangeNotifierProvider(create: (_) => ImportProvider()),
      ],
      child: const MuscleMetricApp(),
    ),
  );
}

class MuscleMetricApp extends StatelessWidget {
  const MuscleMetricApp({super.key});

  @override
  Widget build(BuildContext context) {
    final prefsProvider = context.watch<UserPreferencesProvider>();
    final isOnboarded = prefsProvider.preferences.isOnboarded;

    return MaterialApp(
      title: 'MuscleMetric',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: prefsProvider.themeMode,
      home: isOnboarded ? const MainNavigationScreen() : const OnboardingScreen(),
    );
  }
}
