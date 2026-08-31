import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';

class CustomHeatmapWidget extends StatelessWidget {
  final Map<DateTime, int> dataset; // Date -> intensity level 0 to 4
  final Function(DateTime date)? onDayTap;

  const CustomHeatmapWidget({
    super.key,
    required this.dataset,
    this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 90)); // Show last 90 days grid

    final List<DateTime> days = [];
    for (int i = 0; i <= 90; i++) {
      days.add(startDate.add(Duration(days: i)));
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "ACTIVITY MATRIX (90 DAYS)",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
              ),
              const Row(
                children: [
                  Text("Less ", style: TextStyle(fontSize: 10, color: AppTheme.textSecondaryDark)),
                  _HeatmapBox(intensity: 0),
                  SizedBox(width: 2),
                  _HeatmapBox(intensity: 1),
                  SizedBox(width: 2),
                  _HeatmapBox(intensity: 2),
                  SizedBox(width: 2),
                  _HeatmapBox(intensity: 3),
                  SizedBox(width: 2),
                  _HeatmapBox(intensity: 4),
                  Text(" More", style: TextStyle(fontSize: 10, color: AppTheme.textSecondaryDark)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 13, // 13 columns for weeks
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: days.length,
            itemBuilder: (context, index) {
              final date = days[index];
              final dateKey = DateTime(date.year, date.month, date.day);
              final intensity = dataset[dateKey] ?? 0;

              return Tooltip(
                message: "${Formatters.formatShortDate(date)} - Intensity $intensity",
                child: GestureDetector(
                  onTap: () {
                    if (onDayTap != null) onDayTap!(date);
                  },
                  child: _HeatmapBox(intensity: intensity),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HeatmapBox extends StatelessWidget {
  final int intensity;

  const _HeatmapBox({required this.intensity});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (intensity) {
      case 1:
        color = AppTheme.primaryNeon.withOpacity(0.3);
        break;
      case 2:
        color = AppTheme.primaryNeon.withOpacity(0.5);
        break;
      case 3:
        color = AppTheme.primaryNeon.withOpacity(0.8);
        break;
      case 4:
        color = AppTheme.secondaryNeon;
        break;
      case 0:
      default:
        color = AppTheme.darkBorder.withOpacity(0.5);
    }

    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}
