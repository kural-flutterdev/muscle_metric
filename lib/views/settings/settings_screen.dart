import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/user_preferences_provider.dart';
import '../../services/backup_service.dart';
import '../../services/hive_service.dart';
import '../../core/theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prefsProvider = context.watch<UserPreferencesProvider>();
    final prefs = prefsProvider.preferences;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings & Data Management", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Privacy Note Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryNeon.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primaryNeon.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, color: AppTheme.primaryNeon, size: 28),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("LOCAL & PRIVACY FIRST", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.primaryNeon, letterSpacing: 0.5)),
                      SizedBox(height: 2),
                      Text("Your fitness data, photos, and measurements are stored 100% locally on your device using Hive.", style: TextStyle(fontSize: 12, color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Theme Settings Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("THEME PREFERENCE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textSecondaryDark, letterSpacing: 1.0)),
                  const SizedBox(height: 8),
                  RadioListTile<String>(
                    title: const Text("Dark Theme (Recommended)"),
                    value: 'dark',
                    groupValue: prefs.themeMode,
                    activeColor: AppTheme.primaryNeon,
                    onChanged: (val) => prefsProvider.updatePreferences(themeMode: val),
                  ),
                  RadioListTile<String>(
                    title: const Text("Light Theme"),
                    value: 'light',
                    groupValue: prefs.themeMode,
                    activeColor: AppTheme.primaryNeon,
                    onChanged: (val) => prefsProvider.updatePreferences(themeMode: val),
                  ),
                  RadioListTile<String>(
                    title: const Text("System Theme"),
                    value: 'system',
                    groupValue: prefs.themeMode,
                    activeColor: AppTheme.primaryNeon,
                    onChanged: (val) => prefsProvider.updatePreferences(themeMode: val),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Backup & Restore Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("BACKUP & RESTORE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textSecondaryDark, letterSpacing: 1.0)),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const Icon(Icons.download, color: AppTheme.primaryNeon),
                    title: const Text("Export Backup JSON"),
                    subtitle: const Text("Create a local JSON backup archive of all Hive data"),
                    onTap: () async {
                      final file = await BackupService.exportBackup();
                      await Share.shareXFiles([XFile(file.path)], text: 'MuscleMetric Local Data Backup');
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Data Management (Destructive Actions)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("DATA MANAGEMENT", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.accentCrimson, letterSpacing: 1.0)),
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(Icons.delete_sweep, color: AppTheme.accentCrimson),
                    title: const Text("Clear Workout History"),
                    onTap: () => _confirmAction(context, "Clear all workouts?", () async {
                      await HiveService().clearWorkouts();
                    }),
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete_sweep, color: AppTheme.accentCrimson),
                    title: const Text("Clear Body Measurements"),
                    onTap: () => _confirmAction(context, "Clear all measurements?", () async {
                      await HiveService().clearMeasurements();
                    }),
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete_sweep, color: AppTheme.accentCrimson),
                    title: const Text("Clear Supplements"),
                    onTap: () => _confirmAction(context, "Clear all supplements?", () async {
                      await HiveService().clearSupplements();
                    }),
                  ),
                  const Divider(color: AppTheme.darkBorder),
                  ListTile(
                    leading: const Icon(Icons.warning, color: AppTheme.accentCrimson),
                    title: const Text("Delete All Application Data", style: TextStyle(color: AppTheme.accentCrimson, fontWeight: FontWeight.bold)),
                    onTap: () => _confirmAction(context, "Delete ALL application data permanently?", () async {
                      await HiveService().clearAllData();
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmAction(BuildContext context, String title, Future<void> Function() onConfirm) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: const Text("This action is destructive and cannot be undone."),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentCrimson, foregroundColor: Colors.white),
              onPressed: () async {
                await onConfirm();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data action completed.")));
                }
              },
              child: const Text("DELETE"),
            ),
          ],
        );
      },
    );
  }
}
