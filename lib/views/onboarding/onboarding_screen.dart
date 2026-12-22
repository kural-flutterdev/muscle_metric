import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/user_preferences_provider.dart';
import '../../models/workout_split.dart';
import '../../core/theme/app_theme.dart';
import '../main_navigation.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Step 1: Profile & Goals
  final TextEditingController _nameController = TextEditingController(text: 'Alex Mercer');
  String _selectedGoal = 'Build Muscle'; // 'Build Muscle', 'Get Stronger', 'Stay Fit & Lean'
  String _selectedExperience = 'Intermediate'; // 'Beginner', 'Intermediate', 'Experienced'

  // Step 2: Muscles & Split
  final Set<String> _selectedMuscles = {'Chest', 'Back', 'Shoulders', 'Legs'};
  String _selectedSplit = 'Push / Pull / Legs'; // 'Full Body', 'Upper / Lower', 'Push / Pull / Legs'
  int _workoutDuration = 60; // minutes

  // Step 3: Daily Targets
  String _unitSystem = 'metric'; // 'metric' (kg/L) or 'imperial' (lbs/oz)
  double _waterTarget = 3.0; // Liters
  int _sleepHours = 8;
  final int _sleepMinutes = 0;

  // Step 4: Consistency & Protocol
  bool _dailyMotivation = true;
  bool _workoutReminder = true;
  bool _photoReminder = true;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.animateToPage(
        _currentPage - 1,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      );
    }
  }

  void _finishOnboarding() async {
    final prefsProvider = context.read<UserPreferencesProvider>();
    final name = _nameController.text.trim().isEmpty ? 'Athlete' : _nameController.text.trim();

    String splitPreset = WorkoutSplitPresets.fiveDay;
    if (_selectedSplit == 'Full Body') {
      splitPreset = WorkoutSplitPresets.threeDay;
    } else if (_selectedSplit == 'Upper / Lower') {
      splitPreset = WorkoutSplitPresets.fourDay;
    }

    await prefsProvider.updatePreferences(
      name: name,
      mainGoal: _selectedGoal,
      experienceLevel: _selectedExperience,
      focusMuscles: _selectedMuscles.toList(),
      workoutSplitPreset: splitPreset,
      targetSessionDuration: _workoutDuration,
      weightUnit: _unitSystem == 'metric' ? 'kg' : 'lbs',
      lengthUnit: _unitSystem == 'metric' ? 'cm' : 'inches',
      dailyWaterTarget: _waterTarget,
      targetSleepDurationMinutes: _sleepHours * 60 + _sleepMinutes,
      dailyMotivationEnabled: _dailyMotivation,
      workoutReminder: _workoutReminder,
      photoReminderEnabled: _photoReminder,
      isOnboarded: true,
    );

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (page) => setState(() => _currentPage = page),
                children: [
                  _buildStep1Profile(),
                  _buildStep2MusclesAndSplit(),
                  _buildStep3DailyTargets(),
                  _buildStep4Protocol(),
                ],
              ),
            ),
            _buildBottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    final progressPercentages = ['25%', '50%', '75%', '100%'];
    final stepLabels = [
      'Step 01 / Initialize',
      'STEP 02 / ANATOMY',
      'STEP 03 / BENCHMARKS',
      'Step 04 / Final Protocol'
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                      letterSpacing: -0.5,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              if (_currentPage < 3)
                TextButton(
                  onPressed: _finishOnboarding,
                  child: Text(
                    'SKIP',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondaryDark,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                stepLabels[_currentPage],
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: AppTheme.primaryVolt,
                ),
              ),
              Text(
                '${progressPercentages[_currentPage]} COMPLETE',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: AppTheme.textSecondaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // 4-stage segmented bar
          Row(
            children: List.generate(4, (index) {
              final isFilled = index <= _currentPage;
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: index == 3 ? 0 : 6),
                  decoration: BoxDecoration(
                    color: isFilled ? AppTheme.primaryVolt : AppTheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: isFilled
                        ? [
                            BoxShadow(
                              color: AppTheme.primaryVolt.withValues(alpha: 0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // STEP 1: Athlete Profile & Objective
  // -------------------------------------------------------------
  Widget _buildStep1Profile() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome to\nMuscle Metric.',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              height: 1.15,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Let's set up your profile in just a couple minutes.",
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: AppTheme.textSecondaryDark,
            ),
          ),
          const SizedBox(height: 24),

          // Name Input
          Text(
            "What's your name?",
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _nameController,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Enter your name or alias',
                hintStyle: TextStyle(color: AppTheme.outline),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Primary Focus Objective
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Primary Focus Objective',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Select one',
                  style: GoogleFonts.manrope(fontSize: 10, color: AppTheme.outline),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildGoalCard(
            title: 'Build Muscle',
            desc: 'Grow lean muscle and tone your physique',
            icon: Icons.fitness_center_rounded,
            isSelected: _selectedGoal == 'Build Muscle',
            onTap: () => setState(() => _selectedGoal = 'Build Muscle'),
          ),
          const SizedBox(height: 10),
          _buildGoalCard(
            title: 'Get Stronger',
            desc: 'Lift heavier and build functional power',
            icon: Icons.bolt_rounded,
            isSelected: _selectedGoal == 'Get Stronger',
            onTap: () => setState(() => _selectedGoal = 'Get Stronger'),
          ),
          const SizedBox(height: 10),
          _buildGoalCard(
            title: 'Stay Fit & Lean',
            desc: 'Boost stamina, burn fat & improve overall health',
            icon: Icons.speed_rounded,
            isSelected: _selectedGoal == 'Stay Fit & Lean',
            onTap: () => setState(() => _selectedGoal = 'Stay Fit & Lean'),
          ),
          const SizedBox(height: 24),

          // Gym Experience
          Text(
            'Your Gym Experience',
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildExpChip('Beginner', 'New to gym'),
              const SizedBox(width: 8),
              _buildExpChip('Intermediate', '1–2 Yrs'),
              const SizedBox(width: 8),
              _buildExpChip('Experienced', '3+ Yrs'),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildGoalCard({
    required String title,
    required String desc,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.surfaceContainerHighest : AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: AppTheme.primaryVolt, width: 1.5)
              : Border.all(color: Colors.transparent),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primaryVolt.withValues(alpha: 0.15)
                    : AppTheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isSelected ? AppTheme.primaryVolt : AppTheme.textSecondaryDark,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      color: AppTheme.textSecondaryDark,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.primaryVolt,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Selected',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.onPrimary,
                  ),
                ),
              )
            else
              const Icon(Icons.chevron_right_rounded, color: AppTheme.outline, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildExpChip(String level, String sub) {
    final isSelected = _selectedExperience == level;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedExperience = level),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryVolt : AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                level,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? AppTheme.onPrimary : Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sub,
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppTheme.onPrimaryDark : AppTheme.textSecondaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // STEP 2: Target Muscle Focus & Split
  // -------------------------------------------------------------
  Widget _buildStep2MusclesAndSplit() {
    final allMuscles = ['Chest', 'Back', 'Shoulders', 'Arms', 'Legs', 'Core'];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What do you\nwant to train?',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              height: 1.15,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pick the areas you want to focus on most.',
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: AppTheme.textSecondaryDark,
            ),
          ),
          const SizedBox(height: 24),

          // Focus Groups
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Focus Groups',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                '${_selectedMuscles.length} SELECTED',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryVolt,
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
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedMuscles.remove(muscle);
                    } else {
                      _selectedMuscles.add(muscle);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primaryVolt : AppTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: isSelected ? AppTheme.voltGlow : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        muscle,
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? AppTheme.onPrimary : Colors.white,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        isSelected ? Icons.check_rounded : Icons.add_rounded,
                        size: 16,
                        color: isSelected ? AppTheme.onPrimary : AppTheme.outline,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 28),

          // Training Routine Archetype
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Training Routine Archetype',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Adaptive Load',
                  style: GoogleFonts.manrope(fontSize: 10, color: AppTheme.outline),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildSplitCard(
            title: 'Full Body',
            tag: 'Recommended',
            desc: 'Best for beginners • 3 days a week',
            isSelected: _selectedSplit == 'Full Body',
            onTap: () => setState(() => _selectedSplit = 'Full Body'),
          ),
          const SizedBox(height: 10),
          _buildSplitCard(
            title: 'Upper / Lower',
            tag: 'U/L',
            desc: 'Balanced strength • 4 days a week',
            isSelected: _selectedSplit == 'Upper / Lower',
            onTap: () => setState(() => _selectedSplit = 'Upper / Lower'),
          ),
          const SizedBox(height: 10),
          _buildSplitCard(
            title: 'Push / Pull / Legs',
            tag: 'PPL',
            desc: 'Targeted split • 5-6 days a week',
            isSelected: _selectedSplit == 'Push / Pull / Legs',
            onTap: () => setState(() => _selectedSplit = 'Push / Pull / Legs'),
          ),
          const SizedBox(height: 24),

          // Workout Duration
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Workout Duration',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Target 45 – 90 min per session',
                        style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.textSecondaryDark),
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
                        if (_workoutDuration > 30) {
                          setState(() => _workoutDuration -= 15);
                        }
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.remove_circle_outline_rounded, color: AppTheme.outline, size: 22),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      constraints: const BoxConstraints(minWidth: 48),
                      alignment: Alignment.center,
                      child: Text(
                        '$_workoutDuration m',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryVolt,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () {
                        if (_workoutDuration < 120) {
                          setState(() => _workoutDuration += 15);
                        }
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.add_circle_outline_rounded, color: AppTheme.primaryVolt, size: 22),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSplitCard({
    required String title,
    required String tag,
    required String desc,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.surfaceContainerHighest : AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: AppTheme.primaryVolt, width: 1.5)
              : Border.all(color: Colors.transparent),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryVolt : AppTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                tag,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? AppTheme.onPrimary : Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    desc,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      color: AppTheme.textSecondaryDark,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? AppTheme.primaryVolt : AppTheme.outline,
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // STEP 3: Daily Targets (Water & Sleep)
  // -------------------------------------------------------------
  Widget _buildStep3DailyTargets() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Habits',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hydration and sleep help your muscles recover and grow.',
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: AppTheme.textSecondaryDark,
            ),
          ),
          const SizedBox(height: 24),

          // Unit Switcher Segmented Control
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _unitSystem = 'metric'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _unitSystem == 'metric'
                            ? AppTheme.surfaceContainerHighest
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'METRIC (KG / L)',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _unitSystem == 'metric' ? AppTheme.primaryVolt : AppTheme.outline,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _unitSystem = 'imperial'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _unitSystem == 'imperial'
                            ? AppTheme.surfaceContainerHighest
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'IMPERIAL (LBS / OZ)',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _unitSystem == 'imperial' ? AppTheme.primaryVolt : AppTheme.outline,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Water Target Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppTheme.electricCyan.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.water_drop_rounded, color: AppTheme.electricCyan, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Water Target',
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Daily Water',
                                  style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.textSecondaryDark),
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
                            if (_waterTarget > 1.0) {
                              setState(() => _waterTarget = (_waterTarget - 0.25).clamp(1.0, 10.0));
                            }
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.remove_circle_outline_rounded, color: AppTheme.outline, size: 22),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          constraints: const BoxConstraints(minWidth: 50),
                          alignment: Alignment.center,
                          child: Text(
                            '${_waterTarget.toStringAsFixed(1)} L',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.electricCyan,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: () {
                            if (_waterTarget < 8.0) {
                              setState(() => _waterTarget = (_waterTarget + 0.25).clamp(1.0, 10.0));
                            }
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.add_circle_outline_rounded, color: AppTheme.electricCyan, size: 22),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Recommended: 2.5L - 3.5L a day for intense training.',
                  style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.textSecondaryDark),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Sleep Target Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppTheme.electricViolet.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.bedtime_rounded, color: AppTheme.electricViolet, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sleep Target',
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Nightly Rest',
                                  style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.textSecondaryDark),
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
                            child: Icon(Icons.remove_circle_outline_rounded, color: AppTheme.outline, size: 22),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          constraints: const BoxConstraints(minWidth: 64),
                          alignment: Alignment.center,
                          child: Text(
                            '${_sleepHours.toString().padLeft(2, '0')}h ${_sleepMinutes.toString().padLeft(2, '0')}m',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.electricViolet,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: () {
                            if (_sleepHours < 12) {
                              setState(() => _sleepHours++);
                            }
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.add_circle_outline_rounded, color: AppTheme.electricViolet, size: 22),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '7-9 hours optimal for neuromuscular recovery and growth.',
                  style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.textSecondaryDark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // STEP 4: Consistency & Protocol Setup
  // -------------------------------------------------------------
  Widget _buildStep4Protocol() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppTheme.primaryVolt, size: 20),
              const SizedBox(width: 8),
              Text(
                'FINAL CALIBRATION',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: AppTheme.primaryVolt,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "You're All Set!",
            style: GoogleFonts.spaceGrotesk(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Choose what reminders and daily motivation you'd like to receive.",
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: AppTheme.textSecondaryDark,
            ),
          ),
          const SizedBox(height: 24),

          // Reminders & Alerts Stack
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                _buildToggleRow(
                  title: 'Daily Motivation',
                  desc: 'A quick boost of gym motivation every morning.',
                  icon: Icons.bolt_rounded,
                  value: _dailyMotivation,
                  onChanged: (val) => setState(() => _dailyMotivation = val),
                ),
                const Divider(height: 1, color: AppTheme.outlineVariant),
                _buildToggleRow(
                  title: 'Workout Log Reminder',
                  desc: 'Gentle reminder at 8:00 PM to log your workout.',
                  icon: Icons.schedule_rounded,
                  value: _workoutReminder,
                  onChanged: (val) => setState(() => _workoutReminder = val),
                ),
                const Divider(height: 1, color: AppTheme.outlineVariant),
                _buildToggleRow(
                  title: 'Progress Photo Reminder',
                  desc: 'Optional reminder to snap your post-workout progress.',
                  icon: Icons.photo_camera_rounded,
                  value: _photoReminder,
                  onChanged: (val) => setState(() => _photoReminder = val),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Plan Summary Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primaryVolt.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Your Plan Summary',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryVolt,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Ready',
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildSummaryLine('Name', _nameController.text.trim().isEmpty ? 'Athlete' : _nameController.text.trim()),
                const SizedBox(height: 8),
                _buildSummaryLine('Goal', _selectedGoal),
                const SizedBox(height: 8),
                _buildSummaryLine('Workout Focus', _selectedSplit),
                const SizedBox(height: 8),
                _buildSummaryLine('Daily Water', '${_waterTarget.toStringAsFixed(1)} Liters'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'You can adjust your notifications and preferences anytime in Settings.',
            style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.outline),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow({
    required String title,
    required String desc,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.primaryVolt, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    color: AppTheme.textSecondaryDark,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: AppTheme.primaryVolt,
            activeTrackColor: AppTheme.primaryVolt.withValues(alpha: 0.3),
            inactiveThumbColor: AppTheme.outline,
            inactiveTrackColor: AppTheme.surfaceContainerHighest,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryLine(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.textSecondaryDark)),
        Text(
          value,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          if (_currentPage > 0) ...[
            GestureDetector(
              onTap: _prevPage,
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(24),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Back',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: GestureDetector(
              onTap: _nextPage,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: AppTheme.voltGlow,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _currentPage == 3 ? 'Start Tracking' : 'Continue',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 14,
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
          ),
        ],
      ),
    );
  }
}
