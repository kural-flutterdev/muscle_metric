import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_preferences_provider.dart';
import '../../providers/workout_provider.dart';
import '../../providers/measurement_provider.dart';
import '../../providers/supplement_provider.dart';
import '../../providers/goal_provider.dart';
import '../../providers/photo_provider.dart';
import '../../services/analytics_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/pr_celebration_dialog.dart';
import '../workout/workout_logger_screen.dart';
import '../measurements/measurement_screen.dart';
import '../photos/progress_photo_screen.dart';
import '../supplements/supplement_screen.dart';
import '../OCR_import/ocr_import_screen.dart';
import '../analytics/analytics_screen.dart';
import '../export/progress_image_generator_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  @override
  Widget build(BuildContext context) {
    final userPrefs = context.watch<UserPreferencesProvider>().preferences;
    final workoutProvider = context.watch<WorkoutProvider>();
    final measurementProvider = context.watch<MeasurementProvider>();
    final supplementProvider = context.watch<SupplementProvider>();
    final goalProvider = context.watch<GoalProvider>();

    final workouts = workoutProvider.workouts;
    final measurements = measurementProvider.measurements;
    final prs = workoutProvider.prs;
    final goals = goalProvider.goals;

    // Check for PR celebration modal popup trigger
    if (workoutProvider.newlyAchievedPR != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          builder: (_) => PRCelebrationDialog(
            pr: workoutProvider.newlyAchievedPR!,
            onDismiss: () => workoutProvider.clearPRCelebration(),
          ),
        );
      });
    }

    final streak = AnalyticsService.calculateActivityStreak(
      workouts: workouts,
      measurements: measurements,
      supplementLogs: supplementProvider.logs,
    );
    final weeklyCount = AnalyticsService.getWeeklyWorkoutCount(workouts);
    final consistency = AnalyticsService.getWeeklyConsistencyPercentage(workouts, userPrefs.weeklyWorkoutTarget);

    final latestMeas = measurementProvider.latestMeasurement;
    final weightDisplay = latestMeas?.weight != null
        ? Formatters.formatWeight(latestMeas!.weight!, userPrefs.weightUnit)
        : Formatters.formatWeight(userPrefs.currentWeight, userPrefs.weightUnit);

    final insights = AnalyticsService.generateDynamicInsights(
      workouts: workouts,
      measurements: measurements,
      goals: goals,
      prs: prs,
      weeklyTarget: userPrefs.weeklyWorkoutTarget,
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppTheme.darkCard,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.fitness_center, color: AppTheme.primaryNeon, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getGreeting(),
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondaryDark),
                ),
                Text(
                  userPrefs.name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: AppTheme.primaryNeon),
            tooltip: 'Share Progress Card',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProgressImageGeneratorScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          workoutProvider.loadData();
          measurementProvider.loadMeasurements();
          supplementProvider.loadData();
        },
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Streak Banner Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E2A38), Color(0xFF0F1722)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.primaryNeon.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.local_fire_department, color: AppTheme.accentAmber, size: 24),
                          const SizedBox(width: 6),
                          Text(
                            "$streak DAY STREAK",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.accentAmber,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Consistency: ${consistency.toStringAsFixed(0)}% of weekly goal",
                        style: const TextStyle(color: AppTheme.textSecondaryDark, fontSize: 13),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryNeon.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "$weeklyCount / ${userPrefs.weeklyWorkoutTarget} WEEKS",
                      style: const TextStyle(
                        color: AppTheme.primaryNeon,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Dynamic Motivational Insights Card
            if (insights.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.darkBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: AppTheme.secondaryNeon, size: 28),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "PROGRESS INSIGHT",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textSecondaryDark,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            insights.first,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Stats Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
              children: [
                StatCard(
                  title: "Body Weight",
                  value: weightDisplay,
                  subtitle: "Latest Entry",
                  icon: Icons.monitor_weight_outlined,
                  color: AppTheme.primaryNeon,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const MeasurementScreen()));
                  },
                ),
                StatCard(
                  title: "Total Workouts",
                  value: "${workouts.length}",
                  subtitle: "$weeklyCount this week",
                  icon: Icons.fitness_center,
                  color: AppTheme.secondaryNeon,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkoutLoggerScreen()));
                  },
                ),
                StatCard(
                  title: "Supplements",
                  value: "${supplementProvider.getTodayCompletionPercentage().toStringAsFixed(0)}%",
                  subtitle: "Today Completed",
                  icon: Icons.medication_outlined,
                  color: AppTheme.accentAmber,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const SupplementScreen()));
                  },
                ),
                StatCard(
                  title: "Latest PR",
                  value: prs.isNotEmpty ? "${prs.first.value.toStringAsFixed(0)} kg" : "None",
                  subtitle: prs.isNotEmpty ? prs.first.exerciseName : "Crush records!",
                  icon: Icons.emoji_events_outlined,
                  color: AppTheme.accentAmber,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Access Action Cards
            const Text(
              "QUICK ACTIONS",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
                color: AppTheme.textSecondaryDark,
              ),
            ),
            const SizedBox(height: 12),

            _buildActionTile(
              context,
              title: "Log Workout",
              subtitle: "Track sets, reps, weight & duration",
              icon: Icons.add_circle_outline,
              color: AppTheme.primaryNeon,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkoutLoggerScreen())),
            ),
            _buildActionTile(
              context,
              title: "Record Measurements",
              subtitle: "Log body weight, waist, biceps & chest",
              icon: Icons.straighten,
              color: AppTheme.secondaryNeon,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MeasurementScreen())),
            ),
            _buildActionTile(
              context,
              title: "Progress Photos",
              subtitle: "Compare Before vs After physique changes",
              icon: Icons.photo_camera_outlined,
              color: Colors.purpleAccent,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProgressPhotoScreen())),
            ),
            _buildActionTile(
              context,
              title: "Import OCR / PDF",
              subtitle: "Scan gym notes, reports & workout logs",
              icon: Icons.document_scanner_outlined,
              color: AppTheme.accentAmber,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OCRImportScreen())),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
          trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondaryDark),
        ),
      ),
    );
  }
}
