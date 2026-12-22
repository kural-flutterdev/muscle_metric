import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/workout_provider.dart';
import '../../models/workout.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/empty_state.dart';
import '../../core/constants/app_constants.dart';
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
      ),
      body: Column(
        children: [
          // Modern Filter Pills
          Container(
            height: 44,
            margin: const EdgeInsets.only(top: 8, bottom: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['All', ...AppConstants.defaultWorkoutCategories].map((cat) {
                final isSelected = _selectedCategory == cat;
                final allWorkouts = workoutProvider.workouts;
                final count = cat == 'All'
                    ? allWorkouts.length
                    : allWorkouts.where((w) => w.category.toLowerCase() == cat.toLowerCase()).length;
                return _buildFilterChip(
                  category: cat,
                  isSelected: isSelected,
                  count: count,
                  onTap: () {
                    setState(() => _selectedCategory = cat);
                  },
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
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => WorkoutLoggerScreen(existingWorkout: w)),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        w.name,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryNeon.withValues(alpha: 0.15),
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
                                    PopupMenuButton<String>(
                                      icon: const Icon(Icons.more_vert, size: 20, color: AppTheme.textSecondaryDark),
                                      padding: EdgeInsets.zero,
                                      onSelected: (val) {
                                        if (val == 'edit') {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (_) => WorkoutLoggerScreen(existingWorkout: w)),
                                          );
                                        } else if (val == 'delete') {
                                          _confirmDeleteWorkout(context, workoutProvider, w);
                                        }
                                      },
                                      itemBuilder: (ctx) => [
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(Icons.edit_outlined, size: 18),
                                              SizedBox(width: 8),
                                              Text("View / Edit"),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(Icons.delete_outline, size: 18, color: AppTheme.accentCrimson),
                                              SizedBox(width: 8),
                                              Text("Delete", style: TextStyle(color: AppTheme.accentCrimson)),
                                            ],
                                          ),
                                        ),
                                      ],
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

  IconData _getCategoryIcon(String cat) {
    switch (cat.toLowerCase()) {
      case 'all':
        return Icons.tune_rounded;
      case 'push':
        return Icons.fitness_center_rounded;
      case 'pull':
        return Icons.swap_vert_rounded;
      case 'legs':
      case 'quads':
      case 'hamstrings':
      case 'calves':
      case 'glutes':
        return Icons.directions_run_rounded;
      case 'chest':
        return Icons.shield_outlined;
      case 'back':
        return Icons.accessibility_new_rounded;
      case 'shoulders':
        return Icons.sports_gymnastics_rounded;
      case 'arms':
      case 'biceps':
      case 'triceps':
      case 'forearms':
        return Icons.sports_kabaddi_rounded;
      case 'abs':
      case 'core':
        return Icons.adjust_rounded;
      case 'cardio':
      case 'hiit':
        return Icons.bolt_rounded;
      case 'upper body':
      case 'lower body':
      case 'full body':
        return Icons.layers_outlined;
      default:
        return Icons.fitness_center_outlined;
    }
  }

  Widget _buildFilterChip({
    required String category,
    required bool isSelected,
    required int count,
    required VoidCallback onTap,
  }) {
    final icon = _getCategoryIcon(category);

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? const LinearGradient(
                      colors: [AppTheme.primaryNeon, Color(0xFF00B4D8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isSelected ? null : AppTheme.darkCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : AppTheme.darkBorder.withValues(alpha: 0.8),
                width: 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppTheme.primaryNeon.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: isSelected ? const Color(0xFF0D0F12) : AppTheme.textSecondaryDark,
                ),
                const SizedBox(width: 7),
                Text(
                  category,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    letterSpacing: 0.2,
                    color: isSelected ? const Color(0xFF0D0F12) : Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                if (count > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF0D0F12).withValues(alpha: 0.18)
                          : Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? const Color(0xFF0D0F12)
                            : AppTheme.textSecondaryDark,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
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

  void _confirmDeleteWorkout(BuildContext context, WorkoutProvider workoutProvider, Workout workout) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text("Delete Workout?"),
        content: Text("Are you sure you want to delete '${workout.name}'? This cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text("CANCEL"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentCrimson, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(dialogCtx);
              await workoutProvider.deleteWorkout(workout.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Deleted '${workout.name}'"),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text("DELETE"),
          ),
        ],
      ),
    );
  }
}
