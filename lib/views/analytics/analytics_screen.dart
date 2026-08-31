import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/workout_provider.dart';
import '../../services/analytics_service.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/custom_heatmap.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final workoutProvider = context.watch<WorkoutProvider>();
    final workouts = workoutProvider.workouts;

    final muscleSets = AnalyticsService.getMuscleSetDistribution(workouts);

    // Prepare heatmap dataset
    final Map<DateTime, int> heatmapData = {};
    for (final w in workouts) {
      final dateKey = DateTime(w.date.year, w.date.month, w.date.day);
      heatmapData[dateKey] = (heatmapData[dateKey] ?? 0) + 2;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress Analytics", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Activity Heatmap
          CustomHeatmapWidget(dataset: heatmapData),
          const SizedBox(height: 20),

          // Muscle Distribution Breakdown Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("MUSCLE TRAINING DISTRIBUTION", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 16),
                  muscleSets.isEmpty
                      ? const Center(child: Padding(padding: EdgeInsets.all(16), child: Text("No exercise sets logged yet")))
                      : Column(
                          children: muscleSets.entries.map((entry) {
                            final totalAllSets = muscleSets.values.fold(0, (a, b) => a + b);
                            final pct = totalAllSets > 0 ? (entry.value / totalAllSets) : 0.0;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text("${entry.value} Sets (${(pct * 100).toStringAsFixed(0)}%)", style: const TextStyle(color: AppTheme.primaryNeon, fontSize: 12)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: pct,
                                      minHeight: 6,
                                      backgroundColor: AppTheme.darkBorder,
                                      color: AppTheme.primaryNeon,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // PR Highlights Summary Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("PERSONAL RECORDS SUMMARY", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 12),
                  workoutProvider.prs.isEmpty
                      ? const Text("No personal records broken yet.", style: TextStyle(color: AppTheme.textSecondaryDark))
                      : Column(
                          children: workoutProvider.prs.take(5).map((pr) {
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.emoji_events, color: AppTheme.accentAmber),
                              title: Text(pr.exerciseName, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(pr.recordType.replaceAll('_', ' ').toUpperCase()),
                              trailing: Text("${pr.value.toStringAsFixed(1)} KG", style: const TextStyle(color: AppTheme.primaryNeon, fontWeight: FontWeight.bold)),
                            );
                          }).toList(),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
