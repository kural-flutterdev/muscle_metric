import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/photo_provider.dart';
import '../../providers/user_preferences_provider.dart';
import '../../providers/measurement_provider.dart';
import '../../models/progress_photo.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/empty_state.dart';
import 'photo_comparison_screen.dart';

class ProgressPhotoScreen extends StatelessWidget {
  const ProgressPhotoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final photoProvider = context.watch<PhotoProvider>();
    final photos = photoProvider.photos;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress Photos", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (photos.length >= 2)
            IconButton(
              icon: const Icon(Icons.compare, color: AppTheme.primaryNeon),
              tooltip: 'Compare Before vs After',
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const PhotoComparisonScreen()));
              },
            ),
        ],
      ),
      body: photos.isEmpty
          ? EmptyStateWidget(
              icon: Icons.photo_camera_outlined,
              title: "No Progress Photos Yet",
              description: "Capture visual physique changes over time. Your photos remain 100% private and stored locally on your device.",
              buttonText: "Add Progress Photo",
              onButtonPressed: () => _showAddPhotoSourceSheet(context),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemCount: photos.length,
              itemBuilder: (context, index) {
                final photo = photos[index];
                final fileExists = File(photo.photoPath).existsSync();

                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      if (fileExists) {
                        _showFullScreenPhotoViewer(context, photo);
                      }
                    },
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: fileExists
                              ? Image.file(File(photo.photoPath), fit: BoxFit.cover)
                              : Container(
                                  color: AppTheme.darkCard,
                                  child: const Center(child: Icon(Icons.broken_image, color: AppTheme.textSecondaryDark)),
                                ),
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.85)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  Formatters.formatDate(photo.date),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white),
                                ),
                                Text(
                                  "${photo.poseCategory}${photo.weight != null ? ' • ${photo.weight} kg' : ''}",
                                  style: const TextStyle(fontSize: 10, color: AppTheme.primaryNeon, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 6,
                          right: 6,
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.black54,
                            child: IconButton(
                              icon: const Icon(Icons.delete, size: 14, color: AppTheme.accentCrimson),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () => _confirmDeletePhoto(context, photo),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'progress_photo_fab',
        backgroundColor: AppTheme.primaryNeon,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add_a_photo),
        label: const Text("ADD PHOTO", style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _showAddPhotoSourceSheet(context),
      ),
    );
  }

  void _showFullScreenPhotoViewer(BuildContext context, ProgressPhoto photo) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        child: Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${photo.poseCategory} Pose",
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  "${Formatters.formatDate(photo.date)}${photo.weight != null ? ' • ${photo.weight} kg' : ''}",
                  style: const TextStyle(color: AppTheme.primaryNeon, fontSize: 12),
                ),
              ],
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              panEnabled: true,
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.file(File(photo.photoPath), fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDeletePhoto(BuildContext context, ProgressPhoto photo) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Photo?"),
        content: const Text("Are you sure you want to permanently delete this progress photo?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCEL")),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentCrimson),
            onPressed: () async {
              HapticFeedback.mediumImpact();
              await context.read<PhotoProvider>().deletePhoto(photo.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text("DELETE"),
          ),
        ],
      ),
    );
  }

  void _showAddPhotoSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Add Physique Photo",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF1B2B20),
                  child: Icon(Icons.camera_alt, color: AppTheme.primaryNeon),
                ),
                title: const Text("Take Photo with Camera", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("Snap an immediate physique check", style: TextStyle(fontSize: 12)),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _pickImageAndConfigure(context, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF1B2B20),
                  child: Icon(Icons.photo_library, color: AppTheme.secondaryNeon),
                ),
                title: const Text("Choose from Gallery", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("Select from device photo album", style: TextStyle(fontSize: 12)),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _pickImageAndConfigure(context, ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pickImageAndConfigure(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: source);
    if (image == null || !context.mounted) return;

    final userPrefs = context.read<UserPreferencesProvider>().preferences;
    final latestMeas = context.read<MeasurementProvider>().latestMeasurement;
    final defaultWeight = latestMeas?.weight ?? userPrefs.currentWeight;

    final weightCtrl = TextEditingController(text: defaultWeight.toStringAsFixed(1));
    String selectedPose = 'Front';
    final poses = ['Front', 'Side', 'Back', 'Legs', 'Flexed', 'Custom'];

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: const Text("Photo Details"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(File(image.path), width: 120, height: 120, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedPose,
                  decoration: const InputDecoration(labelText: "Pose Category"),
                  items: poses.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedPose = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: weightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: "Current Bodyweight (${userPrefs.weightUnit})",
                    suffixText: userPrefs.weightUnit,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text("CANCEL")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryNeon, foregroundColor: Colors.black),
              onPressed: () async {
                HapticFeedback.mediumImpact();
                final photo = ProgressPhoto(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  photoPath: image.path,
                  date: DateTime.now(),
                  weight: double.tryParse(weightCtrl.text) ?? defaultWeight,
                  poseCategory: selectedPose,
                  optionalMeasurements: {},
                );
                await context.read<PhotoProvider>().savePhoto(photo);
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              },
              child: const Text("SAVE PHOTO", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
