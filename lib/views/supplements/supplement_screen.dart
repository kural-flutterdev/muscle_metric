import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/supplement_provider.dart';
import '../../models/supplement.dart';
import '../../core/theme/app_theme.dart';

class SupplementScreen extends StatefulWidget {
  const SupplementScreen({super.key});

  @override
  State<SupplementScreen> createState() => _SupplementScreenState();
}

class _SupplementScreenState extends State<SupplementScreen> {
  final DateTime _today = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final supplementProvider = context.watch<SupplementProvider>();
    final supplements = supplementProvider.supplements;
    final completionPct = supplementProvider.getTodayCompletionPercentage();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Supplement Tracker", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.playlist_add_check),
            tooltip: "Choose Supplements",
            onPressed: () => _openChooseSupplementsSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Add Custom Supplement",
            onPressed: () => _showSupplementDialog(context),
          ),
        ],
      ),
      body: supplements.isEmpty
          ? _buildEmptyState(context, isDark)
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Today's Adherence Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "TODAY'S ADHERENCE",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              letterSpacing: 0.8,
                              color: AppTheme.textSecondaryDark,
                            ),
                          ),
                          Text(
                            "${completionPct.toStringAsFixed(0)}%",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.primaryNeon,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          height: 8,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryNeon.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (completionPct / 100.0).clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppTheme.primaryNeon,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "${supplements.where((s) => supplementProvider.getLogStatusForSupplement(s.id, _today) == 'taken').length} of ${supplements.length} taken today",
                        style: const TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Header row with "Manage Stack" button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "DAILY STACK",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            letterSpacing: 0.8,
                            color: AppTheme.textSecondaryDark,
                          ),
                        ),
                        Text(
                          "Tap item to mark taken or skipped",
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white54 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openChooseSupplementsSheet(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        side: BorderSide(color: AppTheme.primaryNeon.withValues(alpha: 0.6)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.playlist_add_check, size: 16, color: AppTheme.primaryNeon),
                      label: const Text(
                        "Manage Stack",
                        style: TextStyle(fontSize: 12, color: AppTheme.primaryNeon, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Only the user-chosen supplements
                ...supplements.map((supp) {
                  final status = supplementProvider.getLogStatusForSupplement(supp.id, _today);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        supplementProvider.toggleLogStatus(supp.id, _today, status);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: _statusColor(status).withValues(alpha: 0.18),
                              child: Icon(_statusIcon(status), color: _statusColor(status), size: 18),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    supp.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${supp.formattedScoopLevel} • ${supp.formattedMgLevel} • ${supp.preferredTime}",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.primaryNeon,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: _statusColor(status).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                status.toUpperCase(),
                                style: TextStyle(
                                  color: _statusColor(status),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, size: 18, color: AppTheme.textSecondaryDark),
                              padding: EdgeInsets.zero,
                              onSelected: (val) async {
                                if (val == 'edit') {
                                  _showSupplementDialog(context, existing: supp);
                                } else if (val == 'delete') {
                                  await supplementProvider.deleteSupplement(supp.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text("Removed ${supp.name} from daily stack")),
                                    );
                                  }
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'edit', child: Text("Edit")),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text("Remove from Stack", style: TextStyle(color: AppTheme.accentCrimson)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 80),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'supplement_fab',
        backgroundColor: AppTheme.primaryNeon,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text("ADD / CHOOSE", style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _openChooseSupplementsSheet(context),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCard : AppTheme.lightCard,
                shape: BoxShape.circle,
                border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
              ),
              child: const Icon(Icons.medication_outlined, size: 48, color: AppTheme.primaryNeon),
            ),
            const SizedBox(height: 20),
            Text(
              "No Supplements in Daily Stack",
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "Choose the supplements you actually use to build your daily stack, or add a custom one if not listed.",
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _openChooseSupplementsSheet(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryNeon,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.playlist_add_check, color: Colors.black),
              label: const Text("CHOOSE MY SUPPLEMENTS", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _showSupplementDialog(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                side: const BorderSide(color: AppTheme.primaryNeon),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.add, color: AppTheme.primaryNeon),
              label: const Text(
                "+ ADD CUSTOM SUPPLEMENT",
                style: TextStyle(color: AppTheme.primaryNeon, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openChooseSupplementsSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Consumer<SupplementProvider>(
          builder: (context, provider, _) {
            final presets = provider.catalogPresets;

            return SafeArea(
              child: DraggableScrollableSheet(
                initialChildSize: 0.85,
                minChildSize: 0.5,
                maxChildSize: 0.95,
                expand: false,
                builder: (_, scrollController) {
                  return Column(
                    children: [
                      // Drag Handle
                      Center(
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),

                      // Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.checklist, color: AppTheme.primaryNeon, size: 22),
                                SizedBox(width: 8),
                                Text(
                                  "Choose Your Supplements",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(sheetContext),
                              child: const Text(
                                "DONE",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryNeon,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          "Select only what you actually use. Only chosen supplements appear in your daily stack.",
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Custom Supplement Card (If not in the list, use custom)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            _showSupplementDialog(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryNeon.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.primaryNeon.withValues(alpha: 0.4)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryNeon.withValues(alpha: 0.18),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.add, color: AppTheme.primaryNeon, size: 20),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Not in the list? Add Custom",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: AppTheme.primaryNeon,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        "Tap to enter custom name, dosage & timing",
                                        style: TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right, color: AppTheme.primaryNeon, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Presets List Header
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "POPULAR SUPPLEMENTS",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              color: AppTheme.textSecondaryDark,
                            ),
                          ),
                        ),
                      ),

                      // Presets List
                      Expanded(
                        child: ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          itemCount: presets.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 6),
                          itemBuilder: (context, index) {
                            final preset = presets[index];
                            final isChosen = provider.isSupplementChosen(preset);

                            return Card(
                              margin: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: isChosen
                                      ? AppTheme.primaryNeon.withValues(alpha: 0.6)
                                      : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                                ),
                              ),
                              child: ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                leading: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: isChosen
                                      ? AppTheme.primaryNeon.withValues(alpha: 0.2)
                                      : (isDark ? Colors.white10 : Colors.black12),
                                  child: Icon(
                                    _categoryIcon(preset.category),
                                    color: isChosen ? AppTheme.primaryNeon : AppTheme.textSecondaryDark,
                                    size: 16,
                                  ),
                                ),
                                title: Text(
                                  preset.name,
                                  style: TextStyle(
                                    fontWeight: isChosen ? FontWeight.bold : FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  "${preset.formattedScoopLevel} • ${preset.formattedMgLevel} • ${preset.preferredTime}",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isChosen ? AppTheme.primaryNeon : AppTheme.textSecondaryDark,
                                  ),
                                ),
                                trailing: Checkbox(
                                  value: isChosen,
                                  activeColor: AppTheme.primaryNeon,
                                  checkColor: Colors.black,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                  onChanged: (_) {
                                    HapticFeedback.lightImpact();
                                    provider.toggleCatalogSupplement(preset);
                                  },
                                ),
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  provider.toggleCatalogSupplement(preset);
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  IconData _categoryIcon(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('protein')) return Icons.fitness_center;
    if (lower.contains('creatine')) return Icons.bolt;
    if (lower.contains('vitamin')) return Icons.medication;
    if (lower.contains('omega') || lower.contains('fat')) return Icons.water_drop;
    if (lower.contains('pre-workout')) return Icons.electric_bolt;
    if (lower.contains('amino')) return Icons.bubble_chart;
    if (lower.contains('joint')) return Icons.accessibility_new;
    return Icons.spa;
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'taken':
        return AppTheme.secondaryNeon;
      case 'skipped':
        return AppTheme.accentCrimson;
      default:
        return AppTheme.accentAmber;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'taken':
        return Icons.check_circle;
      case 'skipped':
        return Icons.cancel;
      default:
        return Icons.schedule;
    }
  }

  void _showSupplementDialog(BuildContext context, {Supplement? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final scoopCtrl = TextEditingController(text: existing?.formattedScoopLevel ?? '1 Scoop');
    final mgCtrl = TextEditingController(text: existing != null ? existing.dosageMg.round().toString() : '5000');
    final timeCtrl = TextEditingController(text: existing?.preferredTime ?? 'Morning');

    final timingSuggestions = [
      'Morning',
      'Pre-Workout',
      'Intra-Workout',
      'Post-Workout',
      'With Meal',
      'Evening',
      'Night',
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(existing != null ? "Edit Supplement" : "Add Custom Supplement"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      autofocus: existing == null,
                      decoration: const InputDecoration(
                        labelText: "Supplement Name",
                        hintText: "e.g. Whey Protein, Creatine, Omega-3",
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: scoopCtrl,
                      decoration: const InputDecoration(
                        labelText: "Scoop / Tablet Level",
                        hintText: "e.g. 1 Scoop, 0.5 Scoop, 1 Tablet, 2 Capsules",
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: mgCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Dosage / Strength (mg)",
                        hintText: "e.g. 30000, 5000, 1000, 500",
                        suffixText: "mg",
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: timeCtrl,
                      decoration: const InputDecoration(
                        labelText: "Preferred Timing",
                        hintText: "e.g. Morning, Post-Workout, With Meal",
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Quick Timing Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: timingSuggestions.map((t) {
                          final isSelected = timeCtrl.text.trim().toLowerCase() == t.toLowerCase();
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(t, style: const TextStyle(fontSize: 11)),
                              selected: isSelected,
                              onSelected: (_) {
                                setDialogState(() {
                                  timeCtrl.text = t;
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text("CANCEL"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryNeon,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    HapticFeedback.mediumImpact();
                    final scoopText = scoopCtrl.text.trim().isEmpty ? '1 Scoop' : scoopCtrl.text.trim();
                    final isTab = scoopText.toLowerCase().contains('tab') || scoopText.toLowerCase().contains('cap');

                    final supp = Supplement(
                      id: existing?.id ?? "custom_${DateTime.now().millisecondsSinceEpoch}",
                      name: name,
                      category: existing?.category ?? Supplement.inferCategory(name),
                      servingAmount: existing?.servingAmount ?? 1.0,
                      servingUnit: isTab ? 'tablet' : 'scoop',
                      scoopLevel: scoopText,
                      dosageMg: double.tryParse(mgCtrl.text.trim()) ?? 1000.0,
                      preferredTime: timeCtrl.text.trim().isEmpty ? 'Morning' : timeCtrl.text.trim(),
                      startDate: existing?.startDate ?? DateTime.now(),
                    );
                    await context.read<SupplementProvider>().saveSupplement(supp);
                    if (dialogContext.mounted) Navigator.pop(dialogContext);

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            existing != null ? "Updated ${supp.name}" : "Added ${supp.name} to Daily Stack",
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(
                    existing != null ? "UPDATE" : "ADD TO STACK",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
