import 'package:flutter/material.dart';
import '../models/personal_record.dart';
import '../core/theme/app_theme.dart';

class PRCelebrationDialog extends StatelessWidget {
  final PersonalRecord pr;
  final VoidCallback onDismiss;

  const PRCelebrationDialog({
    super.key,
    required this.pr,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.darkSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.accentAmber.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.emoji_events,
                    color: AppTheme.accentAmber,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "NEW PERSONAL RECORD!",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.accentAmber,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  pr.exerciseName,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.accentAmber, width: 1.5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "${pr.value.toStringAsFixed(1)} KG",
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryNeon,
                        ),
                      ),
                      if (pr.secondaryValue > 0) ...[
                        const SizedBox(width: 8),
                        Text(
                          "× ${pr.secondaryValue.toInt()}",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (pr.previousValue > 0) ...[
                  const SizedBox(height: 12),
                  Text(
                    "Previous Record: ${pr.previousValue.toStringAsFixed(1)} KG",
                    style: const TextStyle(
                      color: AppTheme.textSecondaryDark,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).pop();
                    onDismiss();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryNeon,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "KEEP CRUSHING IT",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 8,
            top: 8,
            child: IconButton(
              icon: const Icon(Icons.close, color: AppTheme.textSecondaryDark, size: 20),
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop();
                onDismiss();
              },
            ),
          ),
        ],
      ),
    );
  }
}
