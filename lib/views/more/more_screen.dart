import 'package:flutter/material.dart';
import '../supplements/supplement_screen.dart';
import '../journal/journal_screen.dart';
import '../goals/goals_screen.dart';
import '../calendar/calendar_screen.dart';
import '../OCR_import/ocr_import_screen.dart';
import '../OCR_import/import_history_screen.dart';
import '../export/pdf_export_screen.dart';
import '../export/progress_image_generator_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import '../workout/workout_split_screen.dart';
import '../../core/theme/app_theme.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("More Tools & Features", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppTheme.primaryNeon),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildMenuSection(context, "TRACKING & JOURNALS", [
            _buildMenuItem(context, title: "Workout Split & Weekly Routine", icon: Icons.tune_rounded, color: AppTheme.secondaryNeon, screen: const WorkoutSplitScreen()),
            _buildMenuItem(context, title: "Supplements", icon: Icons.medication_outlined, color: AppTheme.accentAmber, screen: const SupplementScreen()),
            _buildMenuItem(context, title: "Fitness Goals", icon: Icons.flag_outlined, color: AppTheme.primaryNeon, screen: const GoalsScreen()),
            _buildMenuItem(context, title: "Fitness Journal & Notes", icon: Icons.book_outlined, color: AppTheme.secondaryNeon, screen: const JournalScreen()),
            _buildMenuItem(context, title: "Calendar & Timeline", icon: Icons.calendar_month_outlined, color: Colors.purpleAccent, screen: const CalendarScreen()),
          ]),
          const SizedBox(height: 16),
          _buildMenuSection(context, "AI & REPORT IMPORTS", [
            _buildMenuItem(context, title: "OCR Image Import", icon: Icons.document_scanner_outlined, color: AppTheme.primaryNeon, screen: const OCRImportScreen()),
            _buildMenuItem(context, title: "Import History", icon: Icons.history_outlined, color: AppTheme.textSecondaryDark, screen: const ImportHistoryScreen()),
          ]),
          const SizedBox(height: 16),
          _buildMenuSection(context, "EXPORTS & REPORTS", [
            _buildMenuItem(context, title: "PDF Progress Report Export", icon: Icons.picture_as_pdf_outlined, color: AppTheme.accentAmber, screen: const PDFExportScreen()),
            _buildMenuItem(context, title: "Progress Summary Image Generator", icon: Icons.share_outlined, color: AppTheme.secondaryNeon, screen: const ProgressImageGeneratorScreen()),
          ]),
          const SizedBox(height: 16),
          _buildMenuSection(context, "SYSTEM & BACKUP", [
            _buildMenuItem(context, title: "Settings & Local Backup", icon: Icons.settings_outlined, color: AppTheme.textSecondaryDark, screen: const SettingsScreen()),
          ]),
        ],
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context, String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.0, color: AppTheme.textSecondaryDark)),
        const SizedBox(height: 8),
        Card(
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildMenuItem(BuildContext context, {required String title, required IconData icon, required Color color, required Widget screen}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondaryDark, size: 20),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
    );
  }
}
