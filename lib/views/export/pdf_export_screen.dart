import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_preferences_provider.dart';
import '../../providers/workout_provider.dart';
import '../../providers/measurement_provider.dart';
import '../../providers/supplement_provider.dart';
import '../../providers/goal_provider.dart';
import '../../services/pdf_service.dart';
import '../../core/theme/app_theme.dart';

class PDFExportScreen extends StatefulWidget {
  const PDFExportScreen({super.key});

  @override
  State<PDFExportScreen> createState() => _PDFExportScreenState();
}

class _PDFExportScreenState extends State<PDFExportScreen> {
  String _dateRange = 'Last 30 Days';
  bool _includeWorkouts = true;
  bool _includeMeasurements = true;
  bool _includePRs = true;
  bool _includeSupplements = true;
  bool _includeGoals = true;
  bool _isGenerating = false;

  final List<String> _ranges = [
    'Last 7 Days',
    'Last 30 Days',
    'Last 3 Months',
    'Last 6 Months',
    'Last Year',
    'All Time',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Export PDF Progress Report", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Range Dropdown
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("REPORT DATE RANGE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.0, color: AppTheme.textSecondaryDark)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _dateRange,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    items: _ranges.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _dateRange = val);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Toggles Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("SELECT SECTIONS TO INCLUDE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.0, color: AppTheme.textSecondaryDark)),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: const Text("Workout History Summary"),
                    subtitle: const Text("Includes total workouts, volume, duration & exercise sets"),
                    value: _includeWorkouts,
                    activeThumbColor: AppTheme.primaryNeon,
                    onChanged: (val) => setState(() => _includeWorkouts = val),
                  ),
                  SwitchListTile(
                    title: const Text("Body Measurements Log"),
                    subtitle: const Text("Includes body weight, waist, chest & arm growth"),
                    value: _includeMeasurements,
                    activeThumbColor: AppTheme.primaryNeon,
                    onChanged: (val) => setState(() => _includeMeasurements = val),
                  ),
                  SwitchListTile(
                    title: const Text("Personal Records (PRs)"),
                    subtitle: const Text("Highlights heaviest lifts and records achieved"),
                    value: _includePRs,
                    activeThumbColor: AppTheme.primaryNeon,
                    onChanged: (val) => setState(() => _includePRs = val),
                  ),
                  SwitchListTile(
                    title: const Text("Supplement Adherence"),
                    subtitle: const Text("Includes daily completion rates and consistency"),
                    value: _includeSupplements,
                    activeThumbColor: AppTheme.primaryNeon,
                    onChanged: (val) => setState(() => _includeSupplements = val),
                  ),
                  SwitchListTile(
                    title: const Text("Goal Progress Summary"),
                    subtitle: const Text("Includes active goals and progress percentages"),
                    value: _includeGoals,
                    activeThumbColor: AppTheme.primaryNeon,
                    onChanged: (val) => setState(() => _includeGoals = val),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          if (_isGenerating)
            const Center(child: CircularProgressIndicator(color: AppTheme.primaryNeon))
          else
            ElevatedButton.icon(
              onPressed: _generateAndSharePDF,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryNeon,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text("GENERATE & SHARE PDF REPORT", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ),
        ],
      ),
    );
  }

  void _generateAndSharePDF() async {
    setState(() => _isGenerating = true);

    final prefs = context.read<UserPreferencesProvider>().preferences;
    final workouts = context.read<WorkoutProvider>().workouts;
    final measurements = context.read<MeasurementProvider>().measurements;
    final prs = context.read<WorkoutProvider>().prs;
    final supplementLogs = context.read<SupplementProvider>().logs;
    final goals = context.read<GoalProvider>().goals;

    final pdfFile = await PDFService.generateProgressReportPDF(
      userName: prefs.name,
      dateRangeTitle: _dateRange,
      workouts: workouts,
      measurements: measurements,
      prs: prs,
      supplementLogs: supplementLogs,
      goals: goals,
      includeWorkouts: _includeWorkouts,
      includeMeasurements: _includeMeasurements,
      includePRs: _includePRs,
      includeSupplements: _includeSupplements,
      includeGoals: _includeGoals,
    );

    setState(() => _isGenerating = false);

    await PDFService.sharePDF(pdfFile);
  }
}
