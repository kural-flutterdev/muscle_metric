import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/journal_provider.dart';
import '../../models/journal_entry.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/empty_state.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final journalProvider = context.watch<JournalProvider>();
    final entries = journalProvider.entries;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Fitness Journal & Notes", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.primaryNeon),
            onPressed: () => _showAddJournalDialog(context),
          ),
        ],
      ),
      body: entries.isEmpty
          ? EmptyStateWidget(
              icon: Icons.book_outlined,
              title: "Your Fitness Journal",
              description: "Log daily energy levels, recovery notes, diet reflections, or workout feedback.",
              buttonText: "New Journal Note",
              onButtonPressed: () => _showAddJournalDialog(context),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(entry.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(Formatters.formatShortDate(entry.date), style: const TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(entry.content, style: const TextStyle(fontSize: 14)),
                        if (entry.tags.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            children: entry.tags
                                .map((t) => Chip(
                                      label: Text(t),
                                      backgroundColor: AppTheme.primaryNeon.withOpacity(0.15),
                                      labelStyle: const TextStyle(color: AppTheme.primaryNeon, fontSize: 10, fontWeight: FontWeight.bold),
                                    ))
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'journal_fab',
        backgroundColor: AppTheme.primaryNeon,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.edit),
        label: const Text("NEW NOTE", style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _showAddJournalDialog(context),
      ),
    );
  }

  void _showAddJournalDialog(BuildContext context) {
    final titleCtrl = TextEditingController(text: 'Peak Strength Day');
    final contentCtrl = TextEditingController(text: 'Slept 8 hours last night, energy was 10/10 during bench press.');
    List<String> selectedTags = ['Energy', 'Strength'];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("New Journal Entry"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Note Title")),
                const SizedBox(height: 10),
                TextField(controller: contentCtrl, maxLines: 4, decoration: const InputDecoration(labelText: "Notes & Reflections")),
                const SizedBox(height: 12),
                const Text("Select Tags:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: AppConstants.journalTags.map((tag) {
                    final isSel = selectedTags.contains(tag);
                    return ChoiceChip(
                      label: Text(tag),
                      selected: isSel,
                      onSelected: (sel) {
                        if (sel) {
                          selectedTags.add(tag);
                        } else {
                          selectedTags.remove(tag);
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("CANCEL")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryNeon, foregroundColor: Colors.black),
              onPressed: () async {
                final entry = JournalEntry(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleCtrl.text.trim(),
                  content: contentCtrl.text.trim(),
                  date: DateTime.now(),
                  tags: selectedTags,
                );
                await context.read<JournalProvider>().saveJournalEntry(entry);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text("SAVE NOTE"),
            ),
          ],
        );
      },
    );
  }
}
