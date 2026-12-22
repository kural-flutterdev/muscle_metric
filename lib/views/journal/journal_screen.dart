import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/journal_provider.dart';
import '../../models/journal_entry.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/empty_state.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  String _selectedTagFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final journalProvider = context.watch<JournalProvider>();
    final allEntries = journalProvider.entries;

    final filteredEntries = _selectedTagFilter == 'All'
        ? allEntries
        : allEntries.where((e) => e.tags.contains(_selectedTagFilter)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Fitness Journal & Notes", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Filter Tags Bar
          if (allEntries.isNotEmpty)
            Container(
              height: 44,
              margin: const EdgeInsets.only(top: 8, bottom: 4),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: ['All', ...AppConstants.journalTags].map((tag) {
                  final isSel = _selectedTagFilter == tag;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: ChoiceChip(
                      label: Text(tag, style: const TextStyle(fontSize: 12)),
                      selected: isSel,
                      selectedColor: AppTheme.primaryNeon.withValues(alpha: 0.2),
                      onSelected: (sel) {
                        if (sel) setState(() => _selectedTagFilter = tag);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          Expanded(
            child: filteredEntries.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.book_outlined,
                    title: _selectedTagFilter == 'All' ? "Your Fitness Journal" : "No '$_selectedTagFilter' Notes",
                    description: "Log daily energy levels, recovery notes, diet reflections, or workout feedback.",
                    buttonText: "New Journal Note",
                    onButtonPressed: () => _showAddOrEditJournalDialog(context),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredEntries.length,
                    itemBuilder: (context, index) {
                      final entry = filteredEntries[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _showAddOrEditJournalDialog(context, existing: entry),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        entry.title,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                    ),
                                    Text(
                                      Formatters.formatShortDate(entry.date),
                                      style: const TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark),
                                    ),
                                    PopupMenuButton<String>(
                                      icon: const Icon(Icons.more_vert, size: 18, color: AppTheme.textSecondaryDark),
                                      padding: EdgeInsets.zero,
                                      onSelected: (val) {
                                        if (val == 'edit') {
                                          _showAddOrEditJournalDialog(context, existing: entry);
                                        } else if (val == 'delete') {
                                          _confirmDeleteEntry(context, entry);
                                        }
                                      },
                                      itemBuilder: (ctx) => [
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(Icons.edit_outlined, size: 18),
                                              SizedBox(width: 8),
                                              Text("Edit Note"),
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
                                const SizedBox(height: 8),
                                Text(
                                  entry.content,
                                  style: const TextStyle(fontSize: 14, height: 1.4),
                                ),
                                if (entry.tags.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 6,
                                    children: entry.tags
                                        .map((t) => Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: AppTheme.primaryNeon.withValues(alpha: 0.12),
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(color: AppTheme.primaryNeon.withValues(alpha: 0.25)),
                                              ),
                                              child: Text(
                                                t,
                                                style: const TextStyle(color: AppTheme.primaryNeon, fontSize: 10, fontWeight: FontWeight.bold),
                                              ),
                                            ))
                                        .toList(),
                                  ),
                                ],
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
        heroTag: 'journal_fab',
        backgroundColor: AppTheme.primaryNeon,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.edit),
        label: const Text("NEW NOTE", style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _showAddOrEditJournalDialog(context),
      ),
    );
  }

  void _confirmDeleteEntry(BuildContext context, JournalEntry entry) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Note?"),
        content: Text("Are you sure you want to delete '${entry.title}'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCEL")),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentCrimson),
            onPressed: () async {
              HapticFeedback.mediumImpact();
              await context.read<JournalProvider>().deleteJournalEntry(entry.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text("DELETE"),
          ),
        ],
      ),
    );
  }

  void _showAddOrEditJournalDialog(BuildContext context, {JournalEntry? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? 'Peak Strength Session');
    final contentCtrl = TextEditingController(
      text: existing?.content ?? 'Slept 8 hours last night, energy was 10/10 during bench press. Felt great.',
    );
    final List<String> selectedTags = existing != null ? List<String>.from(existing.tags) : ['Energy', 'Strength'];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(existing != null ? "Edit Journal Entry" : "New Journal Entry"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Note Title", hintText: "e.g. Leg Day Review")),
                    const SizedBox(height: 12),
                    TextField(controller: contentCtrl, maxLines: 4, decoration: const InputDecoration(labelText: "Notes & Reflections", hintText: "Energy, pumps, recovery notes...")),
                    const SizedBox(height: 14),
                    const Text("Tags:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textSecondaryDark)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: AppConstants.journalTags.map((tag) {
                        final isSel = selectedTags.contains(tag);
                        return ChoiceChip(
                          label: Text(tag, style: const TextStyle(fontSize: 11)),
                          selected: isSel,
                          selectedColor: AppTheme.primaryNeon.withValues(alpha: 0.2),
                          onSelected: (sel) {
                            setDialogState(() {
                              if (sel) {
                                selectedTags.add(tag);
                              } else {
                                selectedTags.remove(tag);
                              }
                            });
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
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    HapticFeedback.mediumImpact();
                    final entry = JournalEntry(
                      id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                      title: title,
                      content: contentCtrl.text.trim(),
                      date: existing?.date ?? DateTime.now(),
                      tags: selectedTags,
                    );
                    await context.read<JournalProvider>().saveJournalEntry(entry);
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                  },
                  child: Text(existing != null ? "UPDATE" : "SAVE NOTE", style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
