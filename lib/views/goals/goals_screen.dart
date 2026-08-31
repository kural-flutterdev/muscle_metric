import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/goal_provider.dart';
import '../../models/fitness_goal.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/empty_state.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final goalProvider = context.watch<GoalProvider>();
    final goals = goalProvider.goals;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Fitness Goals", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.primaryNeon),
            onPressed: () => _showAddGoalDialog(context),
          ),
        ],
      ),
      body: goals.isEmpty
          ? EmptyStateWidget(
              icon: Icons.flag_outlined,
              title: "Set Your First Goal",
              description: "Target Bench Press 100 kg, weight loss, arm size, or weekly workout target.",
              buttonText: "Create Goal",
              onButtonPressed: () => _showAddGoalDialog(context),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: goals.length,
              itemBuilder: (context, index) {
                final goal = goals[index];
                final pct = (goal.progressPercentage / 100.0).clamp(0.0, 1.0);

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        ProgressRing(
                          progress: pct,
                          size: 70,
                          strokeWidth: 7,
                          centerWidget: Text(
                            "${(pct * 100).toStringAsFixed(0)}%",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(goal.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 4),
                              Text("Target: ${goal.targetValue} ${goal.unit} • Current: ${goal.currentValue} ${goal.unit}", style: const TextStyle(fontSize: 12, color: AppTheme.textSecondaryDark)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppTheme.accentCrimson, size: 20),
                          onPressed: () => goalProvider.deleteGoal(goal.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'goals_fab',
        backgroundColor: AppTheme.primaryNeon,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text("CREATE GOAL", style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _showAddGoalDialog(context),
      ),
    );
  }

  void _showAddGoalDialog(BuildContext context) {
    final titleCtrl = TextEditingController(text: 'Bench Press 100 kg');
    final currentCtrl = TextEditingController(text: '82.5');
    final targetCtrl = TextEditingController(text: '100.0');

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Create Fitness Goal"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Goal Title")),
              const SizedBox(height: 10),
              TextField(controller: currentCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Current Value")),
              const SizedBox(height: 10),
              TextField(controller: targetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Target Value")),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("CANCEL")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryNeon, foregroundColor: Colors.black),
              onPressed: () async {
                final goal = FitnessGoal(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleCtrl.text.trim(),
                  goalType: 'targetStrength',
                  currentValue: double.tryParse(currentCtrl.text) ?? 0.0,
                  targetValue: double.tryParse(targetCtrl.text) ?? 100.0,
                  unit: 'kg',
                  targetDate: DateTime.now().add(const Duration(days: 90)),
                );
                await context.read<GoalProvider>().saveGoal(goal);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text("SAVE GOAL"),
            ),
          ],
        );
      },
    );
  }
}
