import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/photo_provider.dart';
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
          IconButton(
            icon: const Icon(Icons.add_a_photo, color: AppTheme.primaryNeon),
            onPressed: () => _pickAndSavePhoto(context),
          ),
        ],
      ),
      body: photos.isEmpty
          ? EmptyStateWidget(
              icon: Icons.photo_camera_outlined,
              title: "No Progress Photos Yet",
              description: "Capture visual physique changes over time. Your photos remain 100% private and stored locally on your device.",
              buttonText: "Add Progress Photo",
              onButtonPressed: () => _pickAndSavePhoto(context),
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
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: File(photo.photoPath).existsSync()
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
                          padding: const EdgeInsets.all(8),
                          color: Colors.black.withOpacity(0.75),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                Formatters.formatDate(photo.date),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white),
                              ),
                              Text(
                                "${photo.poseCategory} ${photo.weight != null ? '• ${photo.weight} kg' : ''}",
                                style: const TextStyle(fontSize: 10, color: AppTheme.primaryNeon),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: Colors.black54,
                          child: IconButton(
                            icon: const Icon(Icons.delete, size: 14, color: AppTheme.accentCrimson),
                            onPressed: () => photoProvider.deletePhoto(photo.id),
                          ),
                        ),
                      ),
                    ],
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
        onPressed: () => _pickAndSavePhoto(context),
      ),
    );
  }

  void _pickAndSavePhoto(BuildContext context) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final photo = ProgressPhoto(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      photoPath: image.path,
      date: DateTime.now(),
      weight: 80.0,
      poseCategory: 'Front',
      optionalMeasurements: {},
    );

    if (context.mounted) {
      await context.read<PhotoProvider>().savePhoto(photo);
    }
  }
}
