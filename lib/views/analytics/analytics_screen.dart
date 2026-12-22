import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import '../../providers/workout_provider.dart';
import '../../providers/photo_provider.dart';
import '../../models/workout.dart';
import '../../core/theme/app_theme.dart';
import '../photos/progress_photo_screen.dart';


class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _timeframeIndex = 1; // 0: 1 WEEK, 1: 1 MONTH, 2: 6 MONTHS

  @override
  Widget build(BuildContext context) {
    final workoutProvider = context.watch<WorkoutProvider>();
    final photoProvider = context.watch<PhotoProvider>();

    final workouts = workoutProvider.workouts;
    final photos = photoProvider.photos;

    final timeframes = ['1 WEEK', '1 MONTH', '6 MONTHS'];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopAppBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Block
                    Text(
                      'PERFORMANCE ARCHIVES',
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: AppTheme.primaryVolt,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'INSIGHTS',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Timeframe Filter Bar
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: List.generate(timeframes.length, (idx) {
                          final isSel = idx == _timeframeIndex;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _timeframeIndex = idx),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSel ? AppTheme.primaryVolt : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  timeframes[idx],
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isSel ? AppTheme.onPrimary : AppTheme.textSecondaryDark,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Progress Reel Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.photo_camera_rounded, color: AppTheme.primaryVolt, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'PROGRESS REEL',
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${photos.isNotEmpty ? photos.length : 12} PHOTOS',
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryVolt,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildPhotoReel(photos),
                    const SizedBox(height: 28),

                    // Recent Logs Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.history_rounded, color: AppTheme.primaryVolt, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'RECENT LOGS',
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'VIEW ALL',
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.outline,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildRecentLogsList(workouts),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppTheme.primaryVolt,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: AppTheme.onPrimary, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                'MUSCLE METRIC',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontStyle: FontStyle.italic,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none_rounded, color: AppTheme.textSecondaryDark, size: 22),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.settings_outlined, color: AppTheme.textSecondaryDark, size: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoReel(List<dynamic> photos) {
    final samplePhotos = [
      {'title': 'Post Chest', 'date': 'Oct 24', 'icon': Icons.fitness_center_rounded},
      {'title': 'Delts & Arms', 'date': 'Oct 22', 'icon': Icons.sports_gymnastics_rounded},
      {'title': 'Leg Day Quad', 'date': 'Oct 20', 'icon': Icons.accessibility_new_rounded},
      {'title': 'Core & Abs', 'date': 'Oct 17', 'icon': Icons.directions_run_rounded},
    ];

    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: photos.isNotEmpty ? photos.length : samplePhotos.length,
        itemBuilder: (ctx, idx) {
          if (photos.isNotEmpty) {
            final photo = photos[idx];
            return GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProgressPhotoScreen()),
                );
              },
              child: Container(
                width: 110,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(photo.photoPath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.photo_rounded, color: AppTheme.outline),
                      ),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.transparent, Colors.black87],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      right: 8,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            photo.poseCategory,
                            style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${photo.date.day}/${photo.date.month}',
                            style: GoogleFonts.manrope(fontSize: 9, color: AppTheme.primaryVolt),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final sample = samplePhotos[idx];
          return GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProgressPhotoScreen()),
              );
            },
            child: Container(
              width: 110,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Icon(sample['icon'] as IconData, color: AppTheme.primaryVolt, size: 28),
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.black87],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    right: 8,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sample['title'] as String,
                          style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        Text(
                          sample['date'] as String,
                          style: GoogleFonts.manrope(fontSize: 9, color: AppTheme.primaryVolt),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentLogsList(List<Workout> workouts) {
    if (workouts.isNotEmpty) {
      return Column(
        children: workouts.take(4).map((w) {
          final durationMins = w.durationSeconds ~/ 60;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      w.name,
                      style: GoogleFonts.spaceGrotesk(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const Icon(Icons.arrow_forward_rounded, color: AppTheme.outline, size: 18),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${w.date.day}/${w.date.month} • ${w.category}',
                  style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.textSecondaryDark),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.timer_rounded, color: AppTheme.primaryVolt, size: 12),
                          const SizedBox(width: 4),
                          Text('$durationMins MIN', style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryVolt.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${w.exercises.length} Exercises',
                        style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryVolt),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    // Default Stitch Mockup Cards
    return Column(
      children: [
        _buildSampleLogCard(
          title: 'Upper Body Crush',
          date: 'Monday, Oct 24 • 1,240 CAL',
          chips: ['Chest', 'Back', 'Shoulders'],
          duration: '72 MIN',
        ),
        _buildSampleLogCard(
          title: 'Quick Cardio Blast',
          date: 'Saturday, Oct 22 • 420 CAL',
          chips: ['HIIT', 'Treadmill'],
          duration: '25 MIN',
        ),
        _buildSampleLogCard(
          title: 'Legs & Power',
          date: 'Thursday, Oct 20 • Volume 14,200 KG',
          chips: ['Squat', 'Quads', 'Hamstrings'],
          duration: '58 MIN',
        ),
      ],
    );
  }

  Widget _buildSampleLogCard({
    required String title,
    required String date,
    required List<String> chips,
    required String duration,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.spaceGrotesk(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const Icon(Icons.arrow_forward_rounded, color: AppTheme.outline, size: 18),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.textSecondaryDark),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ...chips.map((c) => Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      c,
                      style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  )),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.primaryVolt.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_rounded, color: AppTheme.primaryVolt, size: 12),
                    const SizedBox(width: 4),
                    Text(duration, style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryVolt)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
