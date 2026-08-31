import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/supplement_provider.dart';
import '../../models/supplement.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/empty_state.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: const Text("Supplement Tracker", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.primaryNeon),
            onPressed: () => _showAddSupplementDialog(context),
          ),
        ],
      ),
      body: supplements.isEmpty
          ? EmptyStateWidget(
              icon: Icons.medication_outlined,
              title: "No Supplements Added",
              description: "Add your supplements to track daily intake consistency and adherence history.",
              buttonText: "Add First Supplement",
              onButtonPressed: () => _showAddSupplementDialog(context),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Today's Adherence Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.darkBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("TODAY'S ADHERENCE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.0, color: AppTheme.textSecondaryDark)),
                          Text("${completionPct.toStringAsFixed(0)}%", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryNeon)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: completionPct / 100.0,
                          minHeight: 8,
                          backgroundColor: AppTheme.darkBorder,
                          color: AppTheme.primaryNeon,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                const Text("DAILY LOG (TAP TO TOGGLE TAKEN)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.0, color: AppTheme.textSecondaryDark)),
                const SizedBox(height: 12),

                ...List.generate(supplements.length, (index) {
                  final supp = supplements[index];
                  final status = supplementProvider.getLogStatusForSupplement(supp.id, _today);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      onTap: () => supplementProvider.toggleLogStatus(supp.id, _today, status),
                      leading: CircleAvatar(
                        backgroundColor: _statusColor(status).withOpacity(0.2),
                        child: Icon(_statusIcon(status), color: _statusColor(status)),
                      ),
                      title: Text(supp.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${supp.servingAmount.toStringAsFixed(1)} ${supp.servingUnit} • ${supp.preferredTime}"),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _statusColor(status).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: TextStyle(color: _statusColor(status), fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'supplement_fab',
        backgroundColor: AppTheme.primaryNeon,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text("ADD SUPPLEMENT", style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _showAddSupplementDialog(context),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'taken':
        return AppTheme.secondaryNeon;
      case 'skipped':
        return AppTheme.accentCrimson;
      case 'pending':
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
      case 'pending':
      default:
        return Icons.schedule;
    }
  }

  void _showAddSupplementDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: 'Whey Protein');
    final brandCtrl = TextEditingController(text: 'Optimum Nutrition');
    final amountCtrl = TextEditingController(text: '1.0');
    String selectedUnit = 'scoop';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Add New Supplement"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Supplement Name")),
                const SizedBox(height: 10),
                TextField(controller: brandCtrl, decoration: const InputDecoration(labelText: "Brand (Optional)")),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Serving Amount"))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedUnit,
                        decoration: const InputDecoration(labelText: "Unit"),
                        items: AppConstants.servingUnits.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                        onChanged: (val) {
                          if (val != null) selectedUnit = val;
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("CANCEL")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryNeon, foregroundColor: Colors.black),
              onPressed: () async {
                final supp = Supplement(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameCtrl.text.trim(),
                  brand: brandCtrl.text.trim(),
                  servingAmount: double.tryParse(amountCtrl.text) ?? 1.0,
                  servingUnit: selectedUnit,
                  startDate: DateTime.now(),
                );
                await context.read<SupplementProvider>().saveSupplement(supp);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text("SAVE SUPPLEMENT"),
            ),
          ],
        );
      },
    );
  }
}
