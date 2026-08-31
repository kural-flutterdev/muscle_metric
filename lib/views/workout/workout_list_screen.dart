import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/workout_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/empty_state.dart';
import 'workout_logger_screen.dart';

class WorkoutListScreen extends StatefulWidget {
  const WorkoutListScreen({super.key});

  @override
  State<WorkoutListScreen> createState() => _WorkoutListScreenState();
}

class _WorkoutListScreenState extends State<WorkoutListScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final workoutProvider = context.watch<WorkoutProvider>();
    final workouts = workoutProvider.filterWorkoutsByCategory(_selectedCategory);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Workout History", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.primaryNeon),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkoutLoggerScreen()));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: ['All', 'Push', 'Pull', 'Legs', 'Chest', 'Back', 'Shoulders', 'Full Body', 'Cardio'].map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: AppTheme.primaryNeon.withOpacity(0.2),
                    checkmarkColor: AppTheme.primaryNeon,
                    onSelected: (selected) {
                      setState(() => _selectedCategory = cat);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: workouts.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.fitness_center,
                    title: "No Workouts Logged Yet",
                    description: "Your first rep starts your journey. Log your training session now!",
                    buttonText: "Start Workout",
                    onButtonPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkoutLoggerScreen()));
                    },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: workouts.length,
                    itemBuilder: (context, index) {
                      final w = workouts[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    w.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryNeon.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      w.category,
                                      style: const TextStyle(
                                        color: AppTheme.primaryNeon,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "${Formatters.formatDate(w.date)} • ${Formatters.formatDuration(w.durationSeconds)}",
                                style: const TextStyle(color: AppTheme.textSecondaryDark, fontSize: 12),
                              ),
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _infoText("Exercises", "${w.exercises.length}"),
                                  _infoText("Sets", "${w.totalSets}"),
                                  _infoText("Reps", "${w.totalReps}"),
                                  _infoText("Volume", Formatters.formatVolume(w.totalVolume, 'kg')),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'workout_list_fab',
        backgroundColor: AppTheme.primaryNeon,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text("NEW WORKOUT", style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkoutLoggerScreen()));
        },
      ),
    );
  }

  Widget _infoText(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label, style: const TextStyle(color: AppTheme.textSecondaryDark, fontSize: 10)),
      ],
    );
  }
}
