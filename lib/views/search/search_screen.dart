import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/workout_provider.dart';
import '../../providers/supplement_provider.dart';
import '../../providers/journal_provider.dart';
import '../../providers/import_provider.dart';
import '../../core/theme/app_theme.dart';
import '../workout/workout_logger_screen.dart';
import '../supplements/supplement_screen.dart';
import '../journal/journal_screen.dart';
import '../OCR_import/import_history_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _queryController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workouts = context.watch<WorkoutProvider>().workouts;
    final exercises = context.watch<WorkoutProvider>().exerciseLibrary;
    final supplements = context.watch<SupplementProvider>().supplements;
    final journalEntries = context.watch<JournalProvider>().entries;
    final importRecords = context.watch<ImportProvider>().records;

    final filteredWorkouts = workouts.where((w) => w.name.toLowerCase().contains(_query.toLowerCase()) || w.category.toLowerCase().contains(_query.toLowerCase())).toList();
    final filteredExercises = exercises.where((e) => e.name.toLowerCase().contains(_query.toLowerCase()) || e.muscleGroup.toLowerCase().contains(_query.toLowerCase())).toList();
    final filteredSupplements = supplements.where((s) => s.name.toLowerCase().contains(_query.toLowerCase())).toList();
    final filteredJournal = journalEntries.where((j) => j.title.toLowerCase().contains(_query.toLowerCase()) || j.content.toLowerCase().contains(_query.toLowerCase())).toList();
    final filteredImports = importRecords.where((i) => i.sourceFileName.toLowerCase().contains(_query.toLowerCase())).toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _queryController,
          autofocus: true,
          style: TextStyle(color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight, fontSize: 16),
          decoration: const InputDecoration(
            hintText: "Search workouts, exercises, supplements...",
            border: InputBorder.none,
            hintStyle: TextStyle(color: AppTheme.textSecondaryDark, fontSize: 14),
          ),
          onChanged: (val) => setState(() => _query = val.trim()),
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_rounded),
              onPressed: () {
                _queryController.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
      body: _query.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_rounded, size: 56, color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                  const SizedBox(height: 12),
                  const Text("Search across your fitness journey", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  const Text("Find workouts, exercises, supplements, and journal logs", style: TextStyle(color: AppTheme.textSecondaryDark, fontSize: 12)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Exercises
                if (filteredExercises.isNotEmpty) ...[
                  _buildSectionHeader("EXERCISES (${filteredExercises.length})"),
                  Card(
                    child: Column(
                      children: filteredExercises.map((e) {
                        return ListTile(
                          leading: const CircleAvatar(
                            radius: 16,
                            backgroundColor: Color(0xFF1B2B20),
                            child: Icon(Icons.fitness_center, color: AppTheme.primaryNeon, size: 16),
                          ),
                          title: Text(e.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          subtitle: Text("${e.muscleGroup} • ${e.equipment}", style: const TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark)),
                          trailing: const Icon(Icons.info_outline, color: AppTheme.textSecondaryDark, size: 18),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                                title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Target Muscle: ${e.muscleGroup}", style: const TextStyle(color: AppTheme.primaryNeon, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text("Equipment: ${e.equipment}", style: const TextStyle(color: AppTheme.textSecondaryDark, fontSize: 12)),
                                    const SizedBox(height: 10),
                                    Text(
                                      e.instructions.isNotEmpty ? e.instructions : "Standard form with strict control through full range of motion.",
                                      style: const TextStyle(fontSize: 13, height: 1.3),
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CLOSE")),
                                ],
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Workouts
                if (filteredWorkouts.isNotEmpty) ...[
                  _buildSectionHeader("WORKOUTS (${filteredWorkouts.length})"),
                  Card(
                    child: Column(
                      children: filteredWorkouts.map((w) {
                        return ListTile(
                          leading: const CircleAvatar(
                            radius: 16,
                            backgroundColor: Color(0xFF1B2B20),
                            child: Icon(Icons.fitness_center, color: AppTheme.secondaryNeon, size: 16),
                          ),
                          title: Text(w.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          subtitle: Text("${w.category} • ${w.exercises.length} Exercises", style: const TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark)),
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textSecondaryDark),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => WorkoutLoggerScreen(existingWorkout: w)),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Supplements
                if (filteredSupplements.isNotEmpty) ...[
                  _buildSectionHeader("SUPPLEMENTS (${filteredSupplements.length})"),
                  Card(
                    child: Column(
                      children: filteredSupplements.map((s) {
                        return ListTile(
                          leading: const CircleAvatar(
                            radius: 16,
                            backgroundColor: Color(0xFF2B281B),
                            child: Icon(Icons.medication, color: AppTheme.accentAmber, size: 16),
                          ),
                          title: Text(s.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          subtitle: Text("${s.servingAmount} ${s.servingUnit}${s.brand.isNotEmpty ? ' • ${s.brand}' : ''}", style: const TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark)),
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textSecondaryDark),
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const SupplementScreen()));
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Journal Entries
                if (filteredJournal.isNotEmpty) ...[
                  _buildSectionHeader("JOURNAL NOTES (${filteredJournal.length})"),
                  Card(
                    child: Column(
                      children: filteredJournal.map((j) {
                        return ListTile(
                          leading: const CircleAvatar(
                            radius: 16,
                            backgroundColor: Color(0xFF1B282B),
                            child: Icon(Icons.book, color: AppTheme.secondaryNeon, size: 16),
                          ),
                          title: Text(j.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          subtitle: Text(j.content, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark)),
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textSecondaryDark),
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const JournalScreen()));
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Import Records
                if (filteredImports.isNotEmpty) ...[
                  _buildSectionHeader("IMPORTED DOCUMENTS (${filteredImports.length})"),
                  Card(
                    child: Column(
                      children: filteredImports.map((i) {
                        return ListTile(
                          leading: const CircleAvatar(
                            radius: 16,
                            backgroundColor: Color(0xFF231B2B),
                            child: Icon(Icons.document_scanner, color: Colors.purpleAccent, size: 16),
                          ),
                          title: Text(i.sourceFileName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          subtitle: Text("${i.extractedFieldsCount} fields extracted", style: const TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark)),
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textSecondaryDark),
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const ImportHistoryScreen()));
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 6.0),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.primaryNeon, letterSpacing: 0.8),
      ),
    );
  }
}
