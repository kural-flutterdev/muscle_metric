import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../providers/workout_provider.dart';
import '../../providers/photo_provider.dart';
import '../../models/workout.dart';
import '../../models/progress_photo.dart';
import '../../core/theme/app_theme.dart';
import '../settings/settings_screen.dart';
import '../main_navigation.dart';

class WorkoutLoggerScreen extends StatefulWidget {
  final Workout? existingWorkout;
  const WorkoutLoggerScreen({super.key, this.existingWorkout});

  @override
  State<WorkoutLoggerScreen> createState() => _WorkoutLoggerScreenState();
}

class _WorkoutLoggerScreenState extends State<WorkoutLoggerScreen> {
  // Primary Target Muscles matching Stitch design
  final Set<String> _selectedMuscles = {'Chest', 'Back', 'Shoulders'};
  final Set<String> _checkedExerciseIds = {};

  int _durationMinutes = 65;
  double _waterLiters = 2.4;
  int _sleepHours = 8;
  final int _sleepMinutes = 30;
  File? _capturedPhoto;
  final TextEditingController _workoutNameController = TextEditingController(text: 'Upper Body Crush');
  final TextEditingController _notesController = TextEditingController();

  List<ExerciseLog> _exercises = [];

  @override
  void initState() {
    super.initState();
    if (widget.existingWorkout != null) {
      _workoutNameController.text = widget.existingWorkout!.name;
      _durationMinutes = widget.existingWorkout!.durationSeconds ~/ 60;
      _exercises = List.from(widget.existingWorkout!.exercises);
      _notesController.text = widget.existingWorkout!.notes;
      _selectedMuscles.clear();
      for (final ex in _exercises) {
        _selectedMuscles.add(ex.targetMuscle);
        _checkedExerciseIds.add(ex.id);
      }
    } else {
      // Default initial exercises matching design screenshot (Chest, Back, Shoulders)
      _populateDefaultExercisesForSelectedMuscles();
    }
  }

  void _populateDefaultExercisesForSelectedMuscles() {
    _exercises.clear();
    _checkedExerciseIds.clear();

    for (final muscle in _selectedMuscles) {
      final templates = _getDefaultTemplatesForMuscle(muscle);
      for (final tmpl in templates) {
        if (!_exercises.any((e) => e.name.toLowerCase() == tmpl.name.toLowerCase())) {
          _exercises.add(tmpl);
          _checkedExerciseIds.add(tmpl.id);
        }
      }
    }
  }

  List<ExerciseLog> _getDefaultTemplatesForMuscle(String muscle) {
    switch (muscle.toLowerCase()) {
      case 'chest':
        return [
          ExerciseLog(
            id: 'ex_chest_1',
            exerciseId: 'incline_db_bench_press',
            name: 'Incline Dumbbell Bench Press',
            targetMuscle: 'Chest',
            sets: List.generate(
              4,
              (i) => ExerciseSet(id: 's_c_${i + 1}', setNumber: i + 1, weight: 32.0, reps: 10, isCompleted: true),
            ),
          ),
        ];
      case 'back':
        return [
          ExerciseLog(
            id: 'ex_back_1',
            exerciseId: 'lat_pulldown_cable_row',
            name: 'Lat Pulldown / Cable Row',
            targetMuscle: 'Back',
            sets: List.generate(
              3,
              (i) => ExerciseSet(id: 's_b_${i + 1}', setNumber: i + 1, weight: 65.0, reps: 12, isCompleted: true),
            ),
          ),
        ];
      case 'shoulders':
        return [
          ExerciseLog(
            id: 'ex_sh_1',
            exerciseId: 'db_lateral_raises',
            name: 'Dumbbell Lateral Raises',
            targetMuscle: 'Shoulders',
            sets: List.generate(
              4,
              (i) => ExerciseSet(id: 's_sh_${i + 1}', setNumber: i + 1, weight: 12.0, reps: 15, isCompleted: true),
            ),
          ),
        ];
      case 'legs':
        return [
          ExerciseLog(
            id: 'ex_legs_1',
            exerciseId: 'barbell_back_squat',
            name: 'Barbell Back Squat',
            targetMuscle: 'Legs',
            sets: List.generate(
              4,
              (i) => ExerciseSet(id: 's_l_${i + 1}', setNumber: i + 1, weight: 100.0, reps: 8, isCompleted: true),
            ),
          ),
        ];
      case 'arms':
        return [
          ExerciseLog(
            id: 'ex_arms_1',
            exerciseId: 'barbell_bicep_curl',
            name: 'Barbell Bicep Curl',
            targetMuscle: 'Arms',
            sets: List.generate(
              3,
              (i) => ExerciseSet(id: 's_a_${i + 1}', setNumber: i + 1, weight: 35.0, reps: 12, isCompleted: true),
            ),
          ),
        ];
      case 'core':
        return [
          ExerciseLog(
            id: 'ex_core_1',
            exerciseId: 'hanging_leg_raises',
            name: 'Hanging Leg Raises',
            targetMuscle: 'Core',
            sets: List.generate(
              3,
              (i) => ExerciseSet(id: 's_cr_${i + 1}', setNumber: i + 1, weight: 0.0, reps: 15, isCompleted: true),
            ),
          ),
        ];
      default:
        return [];
    }
  }

  void _onToggleMuscle(String muscle) {
    setState(() {
      if (_selectedMuscles.contains(muscle)) {
        _selectedMuscles.remove(muscle);
        // Remove exercises that belong to this muscle
        _exercises.removeWhere((e) => e.targetMuscle.toLowerCase() == muscle.toLowerCase());
        _checkedExerciseIds.removeWhere((id) => !_exercises.any((e) => e.id == id));
      } else {
        _selectedMuscles.add(muscle);
        // Add default exercises for this muscle and ensure checked
        final templates = _getDefaultTemplatesForMuscle(muscle);
        for (final tmpl in templates) {
          if (!_exercises.any((e) => e.name.toLowerCase() == tmpl.name.toLowerCase())) {
            _exercises.add(tmpl);
            _checkedExerciseIds.add(tmpl.id);
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _workoutNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, imageQuality: 85);
      if (picked != null) {
        setState(() {
          _capturedPhoto = File(picked.path);
        });
      }
    } catch (e) {
      debugPrint("Photo picker error: $e");
    }
  }

  void _saveLog() async {
    final workoutProvider = context.read<WorkoutProvider>();
    final photoProvider = context.read<PhotoProvider>();

    final workoutId = widget.existingWorkout?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final name = _workoutNameController.text.trim().isEmpty ? 'Workout Session' : _workoutNameController.text.trim();
    final now = DateTime.now();
    final startTime = now.subtract(Duration(minutes: _durationMinutes));

    // Save only checked exercises with updated completion
    final savedExercises = _exercises.map((ex) {
      final isChecked = _checkedExerciseIds.contains(ex.id);
      return ExerciseLog(
        id: ex.id,
        exerciseId: ex.exerciseId,
        name: ex.name,
        targetMuscle: ex.targetMuscle,
        notes: ex.notes,
        sets: ex.sets.map((s) => ExerciseSet(
          id: s.id,
          setNumber: s.setNumber,
          weight: s.weight,
          reps: s.reps,
          restSeconds: s.restSeconds,
          rpe: s.rpe,
          isCompleted: isChecked,
        )).toList(),
      );
    }).toList();

    final workout = Workout(
      id: workoutId,
      name: name,
      category: _selectedMuscles.isNotEmpty ? _selectedMuscles.first : 'Push',
      date: now,
      startTime: startTime,
      endTime: now,
      durationSeconds: _durationMinutes * 60,
      exercises: savedExercises,
      notes: _notesController.text.trim(),
    );

    await workoutProvider.saveWorkout(workout);

    // If a photo was captured, save to PhotoProvider
    if (_capturedPhoto != null) {
      final photo = ProgressPhoto(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        photoPath: _capturedPhoto!.path,
        date: DateTime.now(),
        poseCategory: _selectedMuscles.isNotEmpty ? _selectedMuscles.first : 'Workout Pump',
        notes: name,
        optionalMeasurements: {},
      );
      await photoProvider.savePhoto(photo);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Session "$name" committed successfully! 🔥'),
          backgroundColor: AppTheme.surfaceContainerHighest,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  Color _getMuscleTagColor(String muscle) {
    switch (muscle.toLowerCase()) {
      case 'chest':
        return Colors.white70;
      case 'back':
        return AppTheme.electricCyan;
      case 'shoulders':
        return AppTheme.electricViolet;
      case 'legs':
        return AppTheme.accentAmber;
      case 'arms':
        return AppTheme.primaryVolt;
      case 'core':
        return const Color(0xFF00E5FF);
      default:
        return AppTheme.primaryVolt;
    }
  }

  @override
  Widget build(BuildContext context) {
    const allMuscles = ['Chest', 'Back', 'Legs', 'Shoulders', 'Arms', 'Core'];
    final activeExercisesCount = _exercises.where((e) => _checkedExerciseIds.contains(e.id)).length;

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
                    // Hero Title
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryVolt.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'SESSION COMPLETE',
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          color: AppTheme.primaryVolt,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'LOG DATA.\nSTAY METRIC.',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        height: 1.08,
                        letterSpacing: -0.5,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Workout Name Input
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.surfaceContainerHighest,
                          width: 1,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _workoutNameController,
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Workout Title (e.g. Upper Body Crush)',
                          hintStyle: TextStyle(color: AppTheme.outline),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // 1. Target Muscles Selection
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'TARGET MUSCLES',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'MULTI-SELECT',
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                            color: AppTheme.outline,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: allMuscles.map((muscle) {
                        final isSelected = _selectedMuscles.contains(muscle);
                        return GestureDetector(
                          onTap: () => _onToggleMuscle(muscle),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? AppTheme.primaryVolt : AppTheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.primaryVolt
                                    : AppTheme.outlineVariant.withValues(alpha: 0.5),
                                width: 1.2,
                              ),
                              boxShadow: isSelected ? AppTheme.voltGlow : null,
                            ),
                            child: Text(
                              muscle,
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.black : Colors.white,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // 2. EXERCISES PERFORMED Card (Based on Target Muscles)
                    _buildExercisesPerformedCard(activeExercisesCount),
                    const SizedBox(height: 24),

                    // 3. Photo Progress Section
                    _buildPhotoProgressSection(),
                    const SizedBox(height: 24),

                    // 4. Grid for Inputs (Duration & Water)
                    Row(
                      children: [
                        // Duration Stepper Card
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.surfaceContainerHighest,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Icon(Icons.timer_rounded, color: AppTheme.primaryVolt, size: 16),
                                    SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Session Duration',
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondaryDark),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        if (_durationMinutes > 15) {
                                          setState(() => _durationMinutes -= 15);
                                        }
                                      },
                                      borderRadius: BorderRadius.circular(16),
                                      child: const Padding(
                                        padding: EdgeInsets.all(4),
                                        child: Icon(Icons.remove_circle_outline_rounded, color: AppTheme.outline, size: 20),
                                      ),
                                    ),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text('$_durationMinutes', style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryVolt)),
                                        const SizedBox(width: 3),
                                        Text('MIN', style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondaryDark)),
                                      ],
                                    ),
                                    InkWell(
                                      onTap: () {
                                        if (_durationMinutes < 180) {
                                          setState(() => _durationMinutes += 15);
                                        }
                                      },
                                      borderRadius: BorderRadius.circular(16),
                                      child: const Padding(
                                        padding: EdgeInsets.all(4),
                                        child: Icon(Icons.add_circle_outline_rounded, color: AppTheme.primaryVolt, size: 20),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Water Intake Stepper Card
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.surfaceContainerHighest,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Icon(Icons.water_drop_rounded, color: AppTheme.electricCyan, size: 16),
                                    SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Water Intake',
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondaryDark),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        if (_waterLiters > 0.5) {
                                          setState(() => _waterLiters = (_waterLiters - 0.25).clamp(0.0, 10.0));
                                        }
                                      },
                                      borderRadius: BorderRadius.circular(16),
                                      child: const Padding(
                                        padding: EdgeInsets.all(4),
                                        child: Icon(Icons.remove_circle_outline_rounded, color: AppTheme.outline, size: 20),
                                      ),
                                    ),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text(_waterLiters.toStringAsFixed(1), style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.electricCyan)),
                                        const SizedBox(width: 3),
                                        Text('L', style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondaryDark)),
                                      ],
                                    ),
                                    InkWell(
                                      onTap: () {
                                        if (_waterLiters < 8.0) {
                                          setState(() => _waterLiters = (_waterLiters + 0.25).clamp(0.0, 10.0));
                                        }
                                      },
                                      borderRadius: BorderRadius.circular(16),
                                      child: const Padding(
                                        padding: EdgeInsets.all(4),
                                        child: Icon(Icons.add_circle_outline_rounded, color: AppTheme.electricCyan, size: 20),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 5. Sleep Duration Card
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.surfaceContainerHighest,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.bedtime_rounded, color: AppTheme.electricViolet, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Sleep Duration',
                                        style: GoogleFonts.spaceGrotesk(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        'Optimal 8h+ recovery',
                                        style: GoogleFonts.manrope(fontSize: 10, color: AppTheme.textSecondaryDark),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: () {
                                  if (_sleepHours > 4) {
                                    setState(() => _sleepHours--);
                                  }
                                },
                                borderRadius: BorderRadius.circular(16),
                                child: const Padding(
                                  padding: EdgeInsets.all(4),
                                  child: Icon(Icons.remove_circle_outline_rounded, color: AppTheme.outline, size: 20),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${_sleepHours.toString().padLeft(2, '0')} HR : ${_sleepMinutes.toString().padLeft(2, '0')} MIN',
                                style: GoogleFonts.spaceGrotesk(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.electricViolet),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () {
                                  if (_sleepHours < 12) {
                                    setState(() => _sleepHours++);
                                  }
                                },
                                borderRadius: BorderRadius.circular(16),
                                child: const Padding(
                                  padding: EdgeInsets.all(4),
                                  child: Icon(Icons.add_circle_outline_rounded, color: AppTheme.electricViolet, size: 20),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 6. Summary of Intensity
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.surfaceContainerHighest,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.local_fire_department_rounded, color: AppTheme.primaryVolt, size: 20),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryVolt,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text('12D', style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.onPrimary)),
                              ),
                              const SizedBox(width: 8),
                              Text('Summary of Intensity', style: GoogleFonts.spaceGrotesk(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: TextSpan(
                              style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.textSecondaryDark, height: 1.4),
                              children: const [
                                TextSpan(text: 'Your current streak is '),
                                TextSpan(text: '12 DAYS', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryVolt)),
                                TextSpan(text: '. Keep this momentum to hit peak hypertrophy targets this block.'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // 7. Commit Button
                    GestureDetector(
                      onTap: _saveLog,
                      child: Container(
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(27),
                          boxShadow: AppTheme.voltGlow,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Save Log',
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                                color: AppTheme.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, color: AppTheme.onPrimary, size: 18),
                          ],
                        ),
                      ),
                    ),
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

  // -------------------------------------------------------------
  // Exercises Performed Component
  // -------------------------------------------------------------
  Widget _buildExercisesPerformedCard(int activeCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.surfaceContainerHighest.withValues(alpha: 0.8),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.fitness_center_rounded,
                    color: AppTheme.primaryVolt,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'EXERCISES PERFORMED',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$activeCount ACTIVE',
                      style: GoogleFonts.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        color: AppTheme.primaryVolt,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _showAddExerciseSheet,
                    child: Text(
                      '+ ADD',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        color: AppTheme.primaryVolt,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Exercise Items List
          if (_exercises.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Select a target muscle above to auto-populate workouts.',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color: AppTheme.textSecondaryDark,
                  ),
                ),
              ),
            )
          else
            ...List.generate(_exercises.length, (idx) {
              final ex = _exercises[idx];
              final isChecked = _checkedExerciseIds.contains(ex.id);
              final tagColor = _getMuscleTagColor(ex.targetMuscle);
              final setsCount = ex.sets.length;
              final repsCount = ex.sets.isNotEmpty ? ex.sets.first.reps : 10;
              final weightKg = ex.sets.isNotEmpty ? ex.sets.first.weight.toStringAsFixed(0) : '30';

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isChecked
                        ? AppTheme.surfaceContainerHighest
                        : AppTheme.surfaceContainerHighest.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    // Checkbox (Interactive & Checked by default)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isChecked) {
                            _checkedExerciseIds.remove(ex.id);
                          } else {
                            _checkedExerciseIds.add(ex.id);
                          }
                        });
                      },
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isChecked ? AppTheme.primaryVolt : AppTheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isChecked ? AppTheme.primaryVolt : AppTheme.outline,
                            width: 1.5,
                          ),
                        ),
                        child: isChecked
                            ? const Center(
                                child: Icon(
                                  Icons.check_rounded,
                                  color: Colors.black,
                                  size: 16,
                                  weight: 800,
                                ),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Exercise Title & Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  ex.name,
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: isChecked ? Colors.white : AppTheme.textSecondaryDark,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: tagColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: tagColor.withValues(alpha: 0.5),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  ex.targetMuscle.toUpperCase(),
                                  style: GoogleFonts.manrope(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                    color: tagColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$setsCount sets × $repsCount reps • $weightKg kg',
                            style: GoogleFonts.manrope(
                              fontSize: 11,
                              color: AppTheme.textSecondaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Popup Menu (⋮)
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded, color: AppTheme.outline, size: 18),
                      color: AppTheme.surfaceContainerHighest,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onSelected: (val) {
                        if (val == 'edit') {
                          _showEditExerciseDialog(ex);
                        } else if (val == 'remove') {
                          setState(() {
                            _exercises.remove(ex);
                            _checkedExerciseIds.remove(ex.id);
                          });
                        }
                      },
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 16, color: Colors.white),
                              SizedBox(width: 8),
                              Text('Edit Sets & Reps', style: TextStyle(color: Colors.white, fontSize: 12)),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'remove',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline_rounded, size: 16, color: AppTheme.accentCrimson),
                              SizedBox(width: 8),
                              Text('Remove', style: TextStyle(color: AppTheme.accentCrimson, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 6),

          // + ADD CUSTOM EXERCISE Button
          GestureDetector(
            onTap: _showAddCustomExerciseDialog,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerHighest.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.outlineVariant.withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_circle_outline_rounded,
                    color: AppTheme.primaryVolt,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '+ ADD CUSTOM EXERCISE',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: AppTheme.textSecondaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // Photo Progress Section
  // -------------------------------------------------------------
  Widget _buildPhotoProgressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PHOTO PROGRESS',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: Colors.white,
              ),
            ),
            Text(
              'VISUAL LOG',
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: AppTheme.outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: AppTheme.surfaceContainerHighest,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
              builder: (ctx) => Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.camera_alt_rounded, color: AppTheme.primaryVolt),
                      title: const Text('Take Pump Photo', style: TextStyle(color: Colors.white)),
                      onTap: () {
                        Navigator.pop(ctx);
                        _pickPhoto(ImageSource.camera);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.photo_library_rounded, color: AppTheme.electricCyan),
                      title: const Text('Choose from Gallery', style: TextStyle(color: Colors.white)),
                      onTap: () {
                        Navigator.pop(ctx);
                        _pickPhoto(ImageSource.gallery);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
          child: Container(
            width: double.infinity,
            height: 150,
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppTheme.surfaceContainerHighest.withValues(alpha: 0.8),
                width: 1.5,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: _capturedPhoto != null
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(_capturedPhoto!, fit: BoxFit.cover),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.verified_rounded, color: AppTheme.primaryVolt, size: 14),
                              SizedBox(width: 4),
                              Text('Verified Photo', style: TextStyle(color: Colors.white, fontSize: 10)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceContainerHighest,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.photo_camera_rounded, color: AppTheme.primaryVolt, size: 24),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'TAP TO CAPTURE OR UPLOAD',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          color: AppTheme.textSecondaryDark,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // Add Exercise from Library Sheet
  // -------------------------------------------------------------
  void _showAddExerciseSheet() {
    final workoutProvider = context.read<WorkoutProvider>();
    final allLibrary = workoutProvider.exerciseLibrary;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ADD EXERCISE',
                    style: GoogleFonts.spaceGrotesk(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: allLibrary.length,
                itemBuilder: (c, idx) {
                  final item = allLibrary[idx];
                  final alreadyInList = _exercises.any((e) => e.name.toLowerCase() == item.name.toLowerCase());

                  return ListTile(
                    leading: const Icon(Icons.fitness_center_rounded, color: AppTheme.primaryVolt, size: 20),
                    title: Text(item.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    subtitle: Text(item.muscleGroup, style: const TextStyle(color: AppTheme.textSecondaryDark, fontSize: 12)),
                    trailing: alreadyInList
                        ? const Icon(Icons.check_circle_rounded, color: AppTheme.primaryVolt, size: 20)
                        : const Icon(Icons.add_circle_outline_rounded, color: Colors.white70, size: 20),
                    onTap: () {
                      if (!alreadyInList) {
                        setState(() {
                          final newLog = ExerciseLog(
                            id: 'ex_${DateTime.now().microsecondsSinceEpoch}',
                            exerciseId: item.id,
                            name: item.name,
                            targetMuscle: item.muscleGroup,
                            sets: List.generate(
                              4,
                              (i) => ExerciseSet(id: 's_${i + 1}', setNumber: i + 1, weight: 30.0, reps: 10, isCompleted: true),
                            ),
                          );
                          _exercises.add(newLog);
                          _checkedExerciseIds.add(newLog.id);
                          if (!_selectedMuscles.contains(item.muscleGroup)) {
                            _selectedMuscles.add(item.muscleGroup);
                          }
                        });
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Added "${item.name}" to workout!'),
                            duration: const Duration(milliseconds: 1200),
                            backgroundColor: AppTheme.surfaceContainerHighest,
                          ),
                        );
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // Add Custom Exercise Dialog
  // -------------------------------------------------------------
  void _showAddCustomExerciseDialog() {
    final nameCtrl = TextEditingController();
    String selectedMuscle = _selectedMuscles.isNotEmpty ? _selectedMuscles.first : 'Chest';
    final setsCtrl = TextEditingController(text: '4');
    final repsCtrl = TextEditingController(text: '10');
    final weightCtrl = TextEditingController(text: '30');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surfaceContainerHigh,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Add Custom Exercise',
            style: GoogleFonts.spaceGrotesk(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Exercise Name',
                    hintText: 'e.g. Incline Cable Flyes',
                    labelStyle: TextStyle(color: AppTheme.textSecondaryDark),
                    hintStyle: TextStyle(color: AppTheme.outline),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedMuscle,
                  dropdownColor: AppTheme.surfaceContainerHighest,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Target Muscle',
                    labelStyle: TextStyle(color: AppTheme.textSecondaryDark),
                  ),
                  items: const ['Chest', 'Back', 'Legs', 'Shoulders', 'Arms', 'Core'].map((m) {
                    return DropdownMenuItem(value: m, child: Text(m));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedMuscle = val);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: setsCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Sets',
                          labelStyle: TextStyle(color: AppTheme.textSecondaryDark),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: repsCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Reps',
                          labelStyle: TextStyle(color: AppTheme.textSecondaryDark),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: weightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Weight (kg)',
                          labelStyle: TextStyle(color: AppTheme.textSecondaryDark),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.outline)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryVolt,
                foregroundColor: AppTheme.onPrimary,
              ),
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;

                final setsNum = int.tryParse(setsCtrl.text) ?? 4;
                final repsNum = int.tryParse(repsCtrl.text) ?? 10;
                final weightNum = double.tryParse(weightCtrl.text) ?? 30.0;

                setState(() {
                  final newLog = ExerciseLog(
                    id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
                    exerciseId: name.toLowerCase().replaceAll(' ', '_'),
                    name: name,
                    targetMuscle: selectedMuscle,
                    sets: List.generate(
                      setsNum,
                      (i) => ExerciseSet(id: 's_${i + 1}', setNumber: i + 1, weight: weightNum, reps: repsNum, isCompleted: true),
                    ),
                  );
                  _exercises.add(newLog);
                  _checkedExerciseIds.add(newLog.id);
                  if (!_selectedMuscles.contains(selectedMuscle)) {
                    _selectedMuscles.add(selectedMuscle);
                  }
                });
                Navigator.pop(ctx);
              },
              child: const Text('Add Exercise'),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // Edit Exercise Dialog
  // -------------------------------------------------------------
  void _showEditExerciseDialog(ExerciseLog ex) {
    final setsCtrl = TextEditingController(text: ex.sets.length.toString());
    final repsCtrl = TextEditingController(text: ex.sets.isNotEmpty ? ex.sets.first.reps.toString() : '10');
    final weightCtrl = TextEditingController(text: ex.sets.isNotEmpty ? ex.sets.first.weight.toStringAsFixed(0) : '30');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Edit ${ex.name}',
          style: GoogleFonts.spaceGrotesk(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: setsCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Number of Sets',
                labelStyle: TextStyle(color: AppTheme.textSecondaryDark),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: repsCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Reps per Set',
                labelStyle: TextStyle(color: AppTheme.textSecondaryDark),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: weightCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                labelStyle: TextStyle(color: AppTheme.textSecondaryDark),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.outline)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryVolt,
              foregroundColor: AppTheme.onPrimary,
            ),
            onPressed: () {
              final setsNum = int.tryParse(setsCtrl.text) ?? ex.sets.length;
              final repsNum = int.tryParse(repsCtrl.text) ?? (ex.sets.isNotEmpty ? ex.sets.first.reps : 10);
              final weightNum = double.tryParse(weightCtrl.text) ?? (ex.sets.isNotEmpty ? ex.sets.first.weight : 30.0);

              setState(() {
                ex.sets = List.generate(
                  setsNum,
                  (i) => ExerciseSet(
                    id: 's_${i + 1}',
                    setNumber: i + 1,
                    weight: weightNum,
                    reps: repsNum,
                    isCompleted: true,
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildTopAppBar(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  if (canPop) {
                    Navigator.of(context).pop();
                  } else {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const MainNavigationScreen(initialIndex: 0)),
                    );
                  }
                },
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
              const SizedBox(width: 4),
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
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
                icon: const Icon(Icons.settings_outlined, color: AppTheme.textSecondaryDark, size: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
