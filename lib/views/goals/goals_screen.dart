import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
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
      ),
      body: goals.isEmpty
          ? EmptyStateWidget(
              icon: Icons.flag_outlined,
              title: "Set Your First Goal",
              description: "Target Bench Press 100 kg, target body weight, arm size, or workout targets.",
              buttonText: "Create Goal",
              onButtonPressed: () => _showAddOrEditGoalDialog(context),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: goals.length,
              itemBuilder: (context, index) {
                final goal = goals[index];
                final pct = (goal.progressPercentage / 100.0).clamp(0.0, 1.0);
                final isAchieved = pct >= 1.0;

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ProgressRing(
                              progress: pct,
                              size: 64,
                              strokeWidth: 6,
                              centerWidget: isAchieved
                                  ? const Icon(Icons.emoji_events, color: AppTheme.accentAmber, size: 24)
                                  : Text(
                                      "${(pct * 100).toStringAsFixed(0)}%",
                                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                                    ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          goal.title,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                      ),
                                      if (isAchieved)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppTheme.accentAmber.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: AppTheme.accentAmber.withValues(alpha: 0.4)),
                                          ),
                                          child: const Text(
                                            "ACHIEVED",
                                            style: TextStyle(
                                              color: AppTheme.accentAmber,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Current: ${goal.currentValue % 1 == 0 ? goal.currentValue.toInt() : goal.currentValue} ${goal.unit}  •  Target: ${goal.targetValue % 1 == 0 ? goal.targetValue.toInt() : goal.targetValue} ${goal.unit}",
                                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondaryDark),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Target Date: ${DateFormat('MMM d, yyyy').format(goal.targetDate)}",
                                    style: const TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, size: 18, color: AppTheme.textSecondaryDark),
                              padding: EdgeInsets.zero,
                              onSelected: (val) {
                                if (val == 'update') {
                                  _showUpdateProgressDialog(context, goal);
                                } else if (val == 'edit') {
                                  _showAddOrEditGoalDialog(context, existing: goal);
                                } else if (val == 'delete') {
                                  _confirmDeleteGoal(context, goal);
                                }
                              },
                              itemBuilder: (ctx) => [
                                const PopupMenuItem(
                                  value: 'update',
                                  child: Row(
                                    children: [
                                      Icon(Icons.trending_up, size: 18, color: AppTheme.primaryNeon),
                                      SizedBox(width: 8),
                                      Text("Log Progress"),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit_outlined, size: 18),
                                      SizedBox(width: 8),
                                      Text("Edit Goal"),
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
                        const SizedBox(height: 12),
                        // Quick Log Progress Action Button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.primaryNeon,
                                visualDensity: VisualDensity.compact,
                              ),
                              icon: const Icon(Icons.add_rounded, size: 16),
                              label: const Text("Update Progress", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              onPressed: () => _showUpdateProgressDialog(context, goal),
                            ),
                          ],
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
        onPressed: () => _showAddOrEditGoalDialog(context),
      ),
    );
  }

  void _showUpdateProgressDialog(BuildContext context, FitnessGoal goal) {
    final valCtrl = TextEditingController(
      text: goal.currentValue % 1 == 0 ? goal.currentValue.toInt().toString() : goal.currentValue.toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Update '${goal.title}'"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Enter your new logged value (${goal.unit}):", style: const TextStyle(fontSize: 13, color: AppTheme.textSecondaryDark)),
            const SizedBox(height: 12),
            TextField(
              controller: valCtrl,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: "Current ${goal.unit}",
                suffixText: goal.unit,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCEL")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryNeon, foregroundColor: Colors.black),
            onPressed: () async {
              final newCurrent = double.tryParse(valCtrl.text.trim());
              if (newCurrent != null) {
                HapticFeedback.mediumImpact();
                goal.currentValue = newCurrent;
                if (goal.currentValue >= goal.targetValue) {
                  goal.isCompleted = true;
                }
                await context.read<GoalProvider>().saveGoal(goal);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text("SAVE PROGRESS", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteGoal(BuildContext context, FitnessGoal goal) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Goal?"),
        content: Text("Are you sure you want to remove the goal '${goal.title}'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCEL")),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentCrimson),
            onPressed: () async {
              HapticFeedback.mediumImpact();
              await context.read<GoalProvider>().deleteGoal(goal.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text("DELETE"),
          ),
        ],
      ),
    );
  }

  void _showAddOrEditGoalDialog(BuildContext context, {FitnessGoal? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? 'Bench Press 100 kg');
    final currentCtrl = TextEditingController(
      text: existing != null ? (existing.currentValue % 1 == 0 ? existing.currentValue.toInt().toString() : existing.currentValue.toString()) : '82.5',
    );
    final targetCtrl = TextEditingController(
      text: existing != null ? (existing.targetValue % 1 == 0 ? existing.targetValue.toInt().toString() : existing.targetValue.toString()) : '100.0',
    );
    String selectedUnit = existing?.unit ?? 'kg';
    DateTime targetDate = existing?.targetDate ?? DateTime.now().add(const Duration(days: 90));

    final units = ['kg', 'lbs', '%', 'cm', 'inches', 'reps', 'km'];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(existing != null ? "Edit Fitness Goal" : "Create Fitness Goal"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Goal Title", hintText: "e.g. 100kg Bench Press")),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: currentCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(labelText: "Current Value ($selectedUnit)"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: targetCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(labelText: "Target Value ($selectedUnit)"),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: selectedUnit,
                      decoration: const InputDecoration(labelText: "Measurement Unit"),
                      items: units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedUnit = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text("Target Date", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      subtitle: Text(DateFormat('MMM d, yyyy').format(targetDate), style: const TextStyle(fontSize: 12, color: AppTheme.primaryNeon)),
                      trailing: const Icon(Icons.calendar_today, size: 18),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: targetDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                        );
                        if (picked != null) {
                          setDialogState(() => targetDate = picked);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("CANCEL")),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryNeon, foregroundColor: Colors.black),
                  onPressed: () async {
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    HapticFeedback.mediumImpact();
                    final goal = FitnessGoal(
                      id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                      title: title,
                      goalType: 'targetStrength',
                      currentValue: double.tryParse(currentCtrl.text) ?? 0.0,
                      targetValue: double.tryParse(targetCtrl.text) ?? 100.0,
                      unit: selectedUnit,
                      targetDate: targetDate,
                      isCompleted: existing?.isCompleted ?? false,
                    );
                    await context.read<GoalProvider>().saveGoal(goal);
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                  },
                  child: Text(existing != null ? "UPDATE" : "SAVE GOAL", style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
