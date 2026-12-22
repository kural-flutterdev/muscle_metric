import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/measurement_provider.dart';
import '../../providers/user_preferences_provider.dart';
import '../../models/body_measurement.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/custom_chart.dart';
import '../../widgets/empty_state.dart';

class MeasurementScreen extends StatefulWidget {
  const MeasurementScreen({super.key});

  @override
  State<MeasurementScreen> createState() => _MeasurementScreenState();
}

class _MeasurementScreenState extends State<MeasurementScreen> {
  String _selectedMetric = 'Weight';
  String _selectedRange = '30 Days';

  final List<String> _metricsList = [
    'Weight',
    'Waist',
    'Chest',
    'Biceps',
    'Shoulder',
    'Thigh',
    'Calf',
  ];

  final List<String> _rangesList = [
    '7 Days',
    '30 Days',
    '3 Months',
    '6 Months',
    '1 Year',
    'All Time',
  ];

  @override
  Widget build(BuildContext context) {
    final measurementProvider = context.watch<MeasurementProvider>();
    final userPrefs = context.watch<UserPreferencesProvider>().preferences;
    final measurements = measurementProvider.measurements;

    final latest = measurementProvider.latestMeasurement;
    final previous = measurements.length >= 2 ? measurements[1] : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Body Measurements", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: measurements.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.straighten,
              title: "Start Measuring Progress",
              description: "Track your body weight, waist, biceps, and physical body composition over time.",
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Metric Selector & Range Selector
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _metricsList.map((m) {
                      final isSelected = _selectedMetric == m;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(m),
                          selected: isSelected,
                          selectedColor: AppTheme.primaryNeon.withOpacity(0.2),
                          onSelected: (selected) => setState(() => _selectedMetric = m),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("TIME FILTER", style: TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark, fontWeight: FontWeight.bold)),
                    DropdownButton<String>(
                      value: _selectedRange,
                      isDense: true,
                      dropdownColor: AppTheme.darkCard,
                      items: _rangesList.map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 12)))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedRange = val);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Chart Box
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$_selectedMetric Trend",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        _buildMetricChart(measurements, userPrefs),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Highlights Summary Card
                if (latest != null) _buildMetricHighlightsCard(latest, previous, userPrefs),
                const SizedBox(height: 20),

                // Measurement History Header
                const Text("MEASUREMENT HISTORY", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0, fontSize: 12, color: AppTheme.textSecondaryDark)),
                const SizedBox(height: 12),

                ...List.generate(measurements.length, (index) {
                  final entry = measurements[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      title: Text(Formatters.formatDate(entry.date), style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        "Weight: ${entry.weight != null ? '${entry.weight} kg' : '-'} • Waist: ${entry.waist != null ? '${entry.waist} cm' : '-'} • Biceps: ${entry.rightBicep ?? entry.leftBicep ?? '-'} cm",
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppTheme.accentCrimson, size: 18),
                        onPressed: () => _confirmDeleteMeasurement(context, entry),
                      ),
                    ),
                  );
                }),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'measurement_fab',
        backgroundColor: AppTheme.primaryNeon,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text("LOG MEASUREMENT", style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _showAddMeasurementDialog(context),
      ),
    );
  }

  Widget _buildMetricChart(List<BodyMeasurement> measurements, dynamic userPrefs) {
    final List<FlSpot> spots = [];
    final List<String> dateLabels = [];

    final sorted = List<BodyMeasurement>.from(measurements)..sort((a, b) => a.date.compareTo(b.date));

    for (int i = 0; i < sorted.length; i++) {
      final item = sorted[i];
      double? val;

      switch (_selectedMetric) {
        case 'Weight':
          val = item.weight;
          break;
        case 'Waist':
          val = item.waist;
          break;
        case 'Chest':
          val = item.chest;
          break;
        case 'Biceps':
          val = item.rightBicep ?? item.leftBicep;
          break;
        case 'Shoulder':
          val = item.shoulder;
          break;
        case 'Thigh':
          val = item.rightThigh ?? item.leftThigh;
          break;
        case 'Calf':
          val = item.rightCalf ?? item.leftCalf;
          break;
      }

      if (val != null) {
        spots.add(FlSpot(spots.length.toDouble(), val));
        dateLabels.add(Formatters.formatShortDate(item.date));
      }
    }

    final unit = _selectedMetric == 'Weight' ? userPrefs.weightUnit : userPrefs.lengthUnit;
    return CustomTrendChart(spots: spots, dateLabels: dateLabels, yUnit: unit);
  }

  Widget _buildMetricHighlightsCard(BodyMeasurement latest, BodyMeasurement? previous, dynamic userPrefs) {
    double? currentVal;
    double? prevVal;
    final unit = _selectedMetric == 'Weight' ? userPrefs.weightUnit : userPrefs.lengthUnit;

    switch (_selectedMetric) {
      case 'Weight':
        currentVal = latest.weight;
        prevVal = previous?.weight;
        break;
      case 'Waist':
        currentVal = latest.waist;
        prevVal = previous?.waist;
        break;
      case 'Chest':
        currentVal = latest.chest;
        prevVal = previous?.chest;
        break;
      case 'Biceps':
        currentVal = latest.rightBicep ?? latest.leftBicep;
        prevVal = previous?.rightBicep ?? previous?.leftBicep;
        break;
      default:
        currentVal = latest.weight;
        prevVal = previous?.weight;
    }

    final double diff = (currentVal != null && prevVal != null) ? currentVal - prevVal : 0.0;
    final double pct = (currentVal != null && prevVal != null && prevVal > 0) ? ((currentVal - prevVal) / prevVal) * 100 : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                Text(currentVal != null ? "${currentVal.toStringAsFixed(1)} $unit" : "-", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryNeon)),
                const Text("Current", style: TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark)),
              ],
            ),
            Column(
              children: [
                Text(prevVal != null ? "${prevVal.toStringAsFixed(1)} $unit" : "-", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const Text("Previous", style: TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark)),
              ],
            ),
            Column(
              children: [
                Text(
                  Formatters.formatDiff(diff, unit),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: diff < 0 ? AppTheme.secondaryNeon : AppTheme.accentAmber,
                  ),
                ),
                Text("${pct.toStringAsFixed(1)}% Change", style: const TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteMeasurement(BuildContext context, BodyMeasurement entry) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Measurement?"),
        content: Text("Delete entry from ${Formatters.formatDate(entry.date)}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCEL")),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentCrimson),
            onPressed: () async {
              await context.read<MeasurementProvider>().deleteMeasurement(entry.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text("DELETE"),
          ),
        ],
      ),
    );
  }

  void _showAddMeasurementDialog(BuildContext context) {
    final userPrefs = context.read<UserPreferencesProvider>().preferences;
    final latest = context.read<MeasurementProvider>().latestMeasurement;

    final defaultWeight = latest?.weight ?? userPrefs.currentWeight;
    final defaultWaist = latest?.waist ?? 80.0;
    final defaultChest = latest?.chest ?? 100.0;
    final defaultBicep = latest?.rightBicep ?? latest?.leftBicep ?? 36.0;

    final weightCtrl = TextEditingController(text: defaultWeight.toStringAsFixed(1));
    final waistCtrl = TextEditingController(text: defaultWaist.toStringAsFixed(1));
    final chestCtrl = TextEditingController(text: defaultChest.toStringAsFixed(1));
    final bicepCtrl = TextEditingController(text: defaultBicep.toStringAsFixed(1));

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Log Physical Measurement"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: weightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: "Body Weight (${userPrefs.weightUnit})",
                    suffixText: userPrefs.weightUnit,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: waistCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: "Waist Circumference (${userPrefs.lengthUnit})",
                    suffixText: userPrefs.lengthUnit,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: chestCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: "Chest Circumference (${userPrefs.lengthUnit})",
                    suffixText: userPrefs.lengthUnit,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bicepCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: "Biceps Circumference (${userPrefs.lengthUnit})",
                    suffixText: userPrefs.lengthUnit,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("CANCEL")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryNeon, foregroundColor: Colors.black),
              onPressed: () async {
                final entry = BodyMeasurement(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  date: DateTime.now(),
                  weight: double.tryParse(weightCtrl.text),
                  waist: double.tryParse(waistCtrl.text),
                  chest: double.tryParse(chestCtrl.text),
                  rightBicep: double.tryParse(bicepCtrl.text),
                  leftBicep: double.tryParse(bicepCtrl.text),
                  customFields: {},
                );
                await context.read<MeasurementProvider>().saveMeasurement(entry);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text("SAVE LOG", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
