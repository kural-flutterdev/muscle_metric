import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/workout_provider.dart';
import '../../providers/supplement_provider.dart';
import '../../providers/journal_provider.dart';
import '../../providers/import_provider.dart';
import '../../core/theme/app_theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _queryController = TextEditingController();
  String _query = '';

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

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _queryController,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Search workouts, exercises, supplements, journal...",
            border: InputBorder.none,
            hintStyle: TextStyle(color: AppTheme.textSecondaryDark),
          ),
          onChanged: (val) => setState(() => _query = val.trim()),
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _queryController.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
      body: _query.isEmpty
          ? const Center(
              child: Text("Type a search term above.", style: TextStyle(color: AppTheme.textSecondaryDark)),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (filteredWorkouts.isNotEmpty) _searchCategory("Workouts", filteredWorkouts.map((w) => "${w.name} (${w.category})").toList(), Icons.fitness_center),
                if (filteredExercises.isNotEmpty) _searchCategory("Exercises", filteredExercises.map((e) => "${e.name} (${e.muscleGroup})").toList(), Icons.fitness_center),
                if (filteredSupplements.isNotEmpty) _searchCategory("Supplements", filteredSupplements.map((s) => s.name).toList(), Icons.medication),
                if (filteredJournal.isNotEmpty) _searchCategory("Journal Entries", filteredJournal.map((j) => j.title).toList(), Icons.book),
                if (filteredImports.isNotEmpty) _searchCategory("Imported Documents", filteredImports.map((i) => i.sourceFileName).toList(), Icons.document_scanner),
              ],
            ),
    );
  }

  Widget _searchCategory(String title, List<String> items, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.primaryNeon, letterSpacing: 1.0)),
        const SizedBox(height: 6),
        Card(
          child: Column(
            children: items.map((item) {
              return ListTile(
                leading: Icon(icon, color: AppTheme.primaryNeon, size: 20),
                title: Text(item, style: const TextStyle(fontSize: 14)),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
