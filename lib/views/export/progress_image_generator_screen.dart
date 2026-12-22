import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../../providers/user_preferences_provider.dart';
import '../../providers/workout_provider.dart';
import '../../providers/measurement_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../services/analytics_service.dart';

class ProgressImageGeneratorScreen extends StatefulWidget {
  const ProgressImageGeneratorScreen({super.key});

  @override
  State<ProgressImageGeneratorScreen> createState() => _ProgressImageGeneratorScreenState();
}

class _ProgressImageGeneratorScreenState extends State<ProgressImageGeneratorScreen> {
  final GlobalKey _cardKey = GlobalKey();
  String _aspectRatioFormat = 'Story (9:16)';
  bool _isGenerating = false;

  Future<void> _captureAndShareCard() async {
    setState(() => _isGenerating = true);
    HapticFeedback.lightImpact();

    try {
      final boundary = _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception("Render boundary not ready");
      }
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw Exception("Failed to encode PNG bytes");

      final pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/muscle_metric_progress_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(pngBytes);

      HapticFeedback.mediumImpact();
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'My training progress on MuscleMetric! 💪',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Could not generate image: $e"),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<UserPreferencesProvider>().preferences;
    final workouts = context.watch<WorkoutProvider>().workouts;
    final measurements = context.watch<MeasurementProvider>().measurements;
    final prs = context.watch<WorkoutProvider>().prs;

    final consistency = AnalyticsService.getWeeklyConsistencyPercentage(workouts, prefs.weeklyWorkoutTarget);

    final firstWeight = measurements.isNotEmpty && measurements.last.weight != null ? measurements.last.weight! : prefs.currentWeight;
    final latestWeight = measurements.isNotEmpty && measurements.first.weight != null ? measurements.first.weight! : prefs.currentWeight;

    final cardWidth = _aspectRatioFormat == 'Square (1:1)' ? 320.0 : (_aspectRatioFormat == 'Portrait' ? 300.0 : 320.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress Graphic Generator", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Aspect Ratio Selection
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8.0,
            runSpacing: 8.0,
            children: ['Story (9:16)', 'Square (1:1)', 'Portrait'].map((fmt) {
              final isSel = _aspectRatioFormat == fmt;
              return ChoiceChip(
                label: Text(
                  fmt,
                  style: TextStyle(
                    fontSize: 11,
                    color: isSel ? AppTheme.primaryNeon : Colors.white,
                    fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                checkmarkColor: AppTheme.primaryNeon,
                selected: isSel,
                selectedColor: AppTheme.primaryNeon.withValues(alpha: 0.2),
                onSelected: (sel) => setState(() => _aspectRatioFormat = fmt),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Render Shareable Graphic Container wrapped in RepaintBoundary
          Center(
            child: RepaintBoundary(
              key: _cardKey,
              child: Container(
                width: cardWidth,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0B140D), Color(0xFF142417)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.primaryNeon, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryNeon.withValues(alpha: 0.2),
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
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.asset(AppConstants.appIcon, width: 24, height: 24, fit: BoxFit.cover),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              "MUSCLE METRIC",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryNeon,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        const Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              "ATHLETE PROGRESS",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textSecondaryDark,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      prefs.name.toUpperCase(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      prefs.mainGoal,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppTheme.secondaryNeon, fontWeight: FontWeight.w600),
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
                      _graphicStatRow("Top PR", "${prs.first.exerciseName} ${prs.first.value.toStringAsFixed(0)} kg"),
                    ],

                    const SizedBox(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.verified_outlined, size: 14, color: AppTheme.primaryNeon.withValues(alpha: 0.8)),
                        const SizedBox(width: 6),
                        const Flexible(
                          child: Text(
                            "Tracked locally with MuscleMetric",
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10, color: AppTheme.textSecondaryDark, letterSpacing: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Action Button
          ElevatedButton.icon(
            onPressed: _isGenerating ? null : _captureAndShareCard,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryNeon,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 2,
            ),
            icon: _isGenerating
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                : const Icon(Icons.share_rounded),
            label: Text(
              _isGenerating ? "GENERATING IMAGE..." : "SHARE PROGRESS IMAGE",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.5),
            ),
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
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
