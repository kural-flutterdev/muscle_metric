import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/import_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/empty_state.dart';

class ImportHistoryScreen extends StatelessWidget {
  const ImportHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final records = context.watch<ImportProvider>().records;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Import History", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: records.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.history,
              title: "No Previous Imports",
              description: "Imported OCR image readings and PDF reports will appear here.",
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final rec = records[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: rec.sourceType == 'pdf' ? AppTheme.accentAmber.withOpacity(0.2) : AppTheme.primaryNeon.withOpacity(0.2),
                      child: Icon(rec.sourceType == 'pdf' ? Icons.picture_as_pdf : Icons.image, color: rec.sourceType == 'pdf' ? AppTheme.accentAmber : AppTheme.primaryNeon),
                    ),
                    title: Text(rec.sourceFileName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("${Formatters.formatDate(rec.date)} • ${rec.extractedFieldsCount} fields extracted"),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppTheme.secondaryNeon.withOpacity(0.2), borderRadius: BorderRadius.circular(6)),
                      child: Text(rec.status.toUpperCase(), style: const TextStyle(color: AppTheme.secondaryNeon, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
