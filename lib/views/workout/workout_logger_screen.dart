import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/workout_provider.dart';
import '../../models/workout.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';

class WorkoutLoggerScreen extends StatefulWidget {
  final Workout? existingWorkout;

  const WorkoutLoggerScreen({super.key, this.existingWorkout});

  @override
  State<WorkoutLoggerScreen> createState() => _WorkoutLoggerScreenState();
}

class _WorkoutLoggerScreenState extends State<WorkoutLoggerScreen> {
  late TextEditingController _nameController;
  late TextEditingController _notesController;

  late String _category;
  late DateTime _startDate;
  int _durationSeconds = 2700; // Default 45 mins
  List<ExerciseLog> _loggedExercises = [];

  @override
  void initState() {
    super.initState();
    _startDate = widget.existingWorkout?.date ?? DateTime.now();
    _nameController = TextEditingController(text: widget.existingWorkout?.name ?? 'Push Day');
    _notesController = TextEditingController(text: widget.existingWorkout?.notes ?? '');
    _category = widget.existingWorkout?.category ?? 'Push';

    if (widget.existingWorkout != null) {
      _loggedExercises = widget.existingWorkout!.exercises;
    } else {
      // Pre-populate sample exercises for fast logging
      _loggedExercises = [
        ExerciseLog(
          id: 'ex_log_1',
          exerciseId: 'bench_press',
          name: 'Bench Press',
          targetMuscle: 'Chest',
          sets: [
            ExerciseSet(id: 'set_1', setNumber: 1, weight: 60.0, reps: 10),
            ExerciseSet(id: 'set_2', setNumber: 2, weight: 65.0, reps: 8),
            ExerciseSet(id: 'set_3', setNumber: 3, weight: 70.0, reps: 6),
          ],
        ),
      ];
    }
  }

  double get _totalVolume => _loggedExercises.fold(0.0, (sum, ex) => sum + ex.totalVolume);
  int get _totalSets => _loggedExercises.fold(0, (sum, ex) => sum + ex.totalSets);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingWorkout != null ? "Edit Workout" : "Log Workout"),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.check, color: AppTheme.primaryNeon),
            label: const Text("SAVE", style: TextStyle(color: AppTheme.primaryNeon, fontWeight: FontWeight.bold)),
            onPressed: _saveWorkout,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Workout Metadata Header Box
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: "Workout Name",
                      prefixIcon: Icon(Icons.fitness_center),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: AppConstants.defaultWorkoutCategories.contains(_category) ? _category : 'Custom',
                          decoration: const InputDecoration(labelText: "Category"),
                          items: AppConstants.defaultWorkoutCategories
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _category = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            labelText: "Duration (mins)",
                            prefixIcon: Icon(Icons.timer_outlined),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (val) {
                            final mins = int.tryParse(val) ?? 45;
                            _durationSeconds = mins * 60;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Workout Stats Summary Bar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.darkBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _summaryStat("Total Sets", "$_totalSets"),
                _summaryStat("Total Volume", Formatters.formatVolume(_totalVolume, 'kg')),
                _summaryStat("Exercises", "${_loggedExercises.length}"),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Exercises Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("EXERCISES", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0)),
              TextButton.icon(
                icon: const Icon(Icons.add, color: AppTheme.primaryNeon),
                label: const Text("ADD EXERCISE", style: TextStyle(color: AppTheme.primaryNeon)),
                onPressed: _showAddExerciseBottomSheet,
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Exercise Log Items
          ...List.generate(_loggedExercises.length, (exIdx) {
            final exLog = _loggedExercises[exIdx];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(exLog.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(exLog.targetMuscle, style: const TextStyle(color: AppTheme.textSecondaryDark, fontSize: 12)),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppTheme.accentCrimson, size: 20),
                          onPressed: () {
                            setState(() => _loggedExercises.removeAt(exIdx));
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Sets Header Table
                    const Row(
                      children: [
                        SizedBox(width: 30, child: Text("SET", style: TextStyle(fontSize: 10, color: AppTheme.textSecondaryDark))),
                        Expanded(child: Text("KG", style: TextStyle(fontSize: 10, color: AppTheme.textSecondaryDark))),
                        Expanded(child: Text("REPS", style: TextStyle(fontSize: 10, color: AppTheme.textSecondaryDark))),
                        Expanded(child: Text("RPE", style: TextStyle(fontSize: 10, color: AppTheme.textSecondaryDark))),
                        SizedBox(width: 40),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Sets Rows
                    ...List.generate(exLog.sets.length, (setIdx) {
                      final set = exLog.sets[setIdx];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          children: [
                            SizedBox(width: 30, child: Text("${set.setNumber}", style: const TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(
                              child: TextField(
                                controller: TextEditingController(text: set.weight == 0 ? '' : set.weight.toString()),
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                                onChanged: (val) => set.weight = double.tryParse(val) ?? 0.0,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: TextEditingController(text: set.reps == 0 ? '' : set.reps.toString()),
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                                onChanged: (val) => set.reps = int.tryParse(val) ?? 0,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: TextEditingController(text: set.rpe.toString()),
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                                onChanged: (val) => set.rpe = double.tryParse(val) ?? 8.0,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 16, color: AppTheme.textSecondaryDark),
                              onPressed: () {
                                setState(() => exLog.sets.removeAt(setIdx));
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text("Add Set", style: TextStyle(fontSize: 12)),
                          onPressed: () {
                            setState(() {
                              final lastWeight = exLog.sets.isNotEmpty ? exLog.sets.last.weight : 50.0;
                              final lastReps = exLog.sets.isNotEmpty ? exLog.sets.last.reps : 10;
                              exLog.sets.add(
                                ExerciseSet(
                                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                                  setNumber: exLog.sets.length + 1,
                                  weight: lastWeight,
                                  reps: lastReps,
                                ),
                              );
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _summaryStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryNeon)),
        Text(label, style: const TextStyle(color: AppTheme.textSecondaryDark, fontSize: 11)),
      ],
    );
  }

  void _showAddExerciseBottomSheet() {
    final definitions = context.read<WorkoutProvider>().exerciseLibrary;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.darkSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          maxChildSize: 0.8,
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Select Exercise", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: definitions.length,
                    itemBuilder: (context, index) {
                      final def = definitions[index];
                      return ListTile(
                        title: Text(def.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("${def.muscleGroup} • ${def.equipment}"),
                        trailing: const Icon(Icons.add_circle_outline, color: AppTheme.primaryNeon),
                        onTap: () {
                          setState(() {
                            _loggedExercises.add(
                              ExerciseLog(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                exerciseId: def.id,
                                name: def.name,
                                targetMuscle: def.muscleGroup,
                                sets: [
                                  ExerciseSet(id: 'set_1', setNumber: 1, weight: 60.0, reps: 10),
                                ],
                              ),
                            );
                          });
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _saveWorkout() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter a workout name.")));
      return;
    }

    final workout = Workout(
      id: widget.existingWorkout?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      date: _startDate,
      startTime: _startDate,
      endTime: DateTime.now(),
      durationSeconds: _durationSeconds,
      category: _category,
      notes: _notesController.text.trim(),
      exercises: _loggedExercises,
    );

    await context.read<WorkoutProvider>().saveWorkout(workout);
    if (mounted) Navigator.pop(context);
  }
}
