import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/photo_provider.dart';
import '../../models/progress_photo.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

class PhotoComparisonScreen extends StatefulWidget {
  const PhotoComparisonScreen({super.key});

  @override
  State<PhotoComparisonScreen> createState() => _PhotoComparisonScreenState();
}

class _PhotoComparisonScreenState extends State<PhotoComparisonScreen> {
  ProgressPhoto? _oldPhoto;
  ProgressPhoto? _newPhoto;

  @override
  void initState() {
    super.initState();
    final photos = context.read<PhotoProvider>().photos;
    if (photos.length >= 2) {
      _newPhoto = photos.first;
      _oldPhoto = photos.last;
    } else if (photos.isNotEmpty) {
      _newPhoto = photos.first;
      _oldPhoto = photos.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final photos = context.watch<PhotoProvider>().photos;

    final daysDiff = (_oldPhoto != null && _newPhoto != null)
        ? _newPhoto!.date.difference(_oldPhoto!.date).inDays.abs()
        : 0;

    final weightDiff = (_oldPhoto?.weight != null && _newPhoto?.weight != null)
        ? _newPhoto!.weight! - _oldPhoto!.weight!
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Before vs After", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: photos.isEmpty
          ? const Center(child: Text("Add at least 2 progress photos to compare."))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Selection dropdowns
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<ProgressPhoto>(
                        initialValue: _oldPhoto,
                        decoration: const InputDecoration(labelText: "BEFORE Photo"),
                        items: photos.map((p) => DropdownMenuItem(value: p, child: Text(Formatters.formatShortDate(p.date)))).toList(),
                        onChanged: (val) => setState(() => _oldPhoto = val),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<ProgressPhoto>(
                        initialValue: _newPhoto,
                        decoration: const InputDecoration(labelText: "AFTER Photo"),
                        items: photos.map((p) => DropdownMenuItem(value: p, child: Text(Formatters.formatShortDate(p.date)))).toList(),
                        onChanged: (val) => setState(() => _newPhoto = val),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Side-by-side Image Container
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Text("BEFORE", style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textSecondaryDark)),
                          const SizedBox(height: 6),
                          Container(
                            height: 240,
                            decoration: BoxDecoration(
                              color: AppTheme.darkCard,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.darkBorder),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: _oldPhoto != null && File(_oldPhoto!.photoPath).existsSync()
                                ? Image.file(File(_oldPhoto!.photoPath), fit: BoxFit.cover)
                                : const Center(child: Icon(Icons.image)),
                          ),
                          const SizedBox(height: 4),
                          Text(_oldPhoto != null ? Formatters.formatDate(_oldPhoto!.date) : "-", style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        children: [
                          const Text("AFTER", style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryNeon)),
                          const SizedBox(height: 6),
                          Container(
                            height: 240,
                            decoration: BoxDecoration(
                              color: AppTheme.darkCard,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.primaryNeon, width: 1.5),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: _newPhoto != null && File(_newPhoto!.photoPath).existsSync()
                                ? Image.file(File(_newPhoto!.photoPath), fit: BoxFit.cover)
                                : const Center(child: Icon(Icons.image)),
                          ),
                          const SizedBox(height: 4),
                          Text(_newPhoto != null ? Formatters.formatDate(_newPhoto!.date) : "-", style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Transformation Delta Box
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("TRANSFORMATION SUMMARY", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.0)),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _deltaCol("Time Difference", "$daysDiff Days"),
                            _deltaCol("Weight Change", Formatters.formatDiff(weightDiff, 'kg')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _deltaCol(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryNeon)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondaryDark)),
      ],
    );
  }
}
