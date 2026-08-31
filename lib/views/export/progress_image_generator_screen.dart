import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/user_preferences_provider.dart';
import '../../providers/workout_provider.dart';
import '../../providers/measurement_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../services/analytics_service.dart';

class ProgressImageGeneratorScreen extends StatefulWidget {
  const ProgressImageGeneratorScreen({super.key});

  @override
  State<ProgressImageGeneratorScreen> createState() => _ProgressImageGeneratorScreenState();
}

class _ProgressImageGeneratorScreenState extends State<ProgressImageGeneratorScreen> {
  String _aspectRatioFormat = 'Story (9:16)';

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<UserPreferencesProvider>().preferences;
    final workouts = context.watch<WorkoutProvider>().workouts;
    final measurements = context.watch<MeasurementProvider>().measurements;
    final prs = context.watch<WorkoutProvider>().prs;

    final consistency = AnalyticsService.getWeeklyConsistencyPercentage(workouts, prefs.weeklyWorkoutTarget);

    final firstWeight = measurements.isNotEmpty && measurements.last.weight != null ? measurements.last.weight! : prefs.currentWeight;
    final latestWeight = measurements.isNotEmpty && measurements.first.weight != null ? measurements.first.weight! : prefs.currentWeight;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress Graphic Generator", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: AppTheme.primaryNeon),
            onPressed: () {
              Share.share("Check out my progress on MuscleMetric: ${workouts.length} workouts completed with ${consistency.toStringAsFixed(0)}% consistency!");
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Aspect Ratio Selection
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: ['Story (9:16)', 'Square (1:1)', 'Portrait'].map((fmt) {
              final isSel = _aspectRatioFormat == fmt;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: ChoiceChip(
                  label: Text(fmt, style: const TextStyle(fontSize: 11)),
                  selected: isSel,
                  selectedColor: AppTheme.primaryNeon.withOpacity(0.2),
                  onSelected: (sel) => setState(() => _aspectRatioFormat = fmt),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Render Shareable Graphic Container
          Center(
            child: Container(
              width: 320,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0D131D), Color(0xFF1A2332)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.primaryNeon, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryNeon.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "MUSCLE METRIC",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryNeon,
                          letterSpacing: 2.0,
                        ),
                      ),
                      Text(
                        "MY PROGRESS",
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textSecondaryDark,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    prefs.name.toUpperCase(),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prefs.mainGoal,
                    style: const TextStyle(fontSize: 12, color: AppTheme.secondaryNeon),
                  ),
                  const SizedBox(height: 24),

                  // Key Stat Rows
                  _graphicStatRow("Weight", "${firstWeight.toStringAsFixed(1)} kg → ${latestWeight.toStringAsFixed(1)} kg"),
                  const Divider(color: AppTheme.darkBorder, height: 24),
                  _graphicStatRow("Total Workouts", "${workouts.length} Sessions"),
                  const Divider(color: AppTheme.darkBorder, height: 24),
                  _graphicStatRow("Consistency", "${consistency.toStringAsFixed(0)}% Weekly Goal"),
                  if (prs.isNotEmpty) ...[
                    const Divider(color: AppTheme.darkBorder, height: 24),
                    _graphicStatRow("Top PR", "${prs.first.exerciseName} ${prs.first.value.toStringAsFixed(0)}kg"),
                  ],

                  const SizedBox(height: 28),
                  const Text(
                    "Tracked locally with MuscleMetric",
                    style: TextStyle(fontSize: 10, color: AppTheme.textSecondaryDark, letterSpacing: 0.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          ElevatedButton.icon(
            onPressed: () {
              Share.share("My MuscleMetric Progress Summary: ${workouts.length} Workouts completed, ${consistency.toStringAsFixed(0)}% consistency!");
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryNeon,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.share),
            label: const Text("SHARE PROGRESS CARD", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ),
        ],
      ),
    );
  }

  Widget _graphicStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label.toUpperCase(), style: const TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }
}
