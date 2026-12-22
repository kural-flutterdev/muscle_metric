import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import '../../providers/user_preferences_provider.dart';
import '../../providers/workout_provider.dart';
import '../../providers/measurement_provider.dart';
import '../../providers/photo_provider.dart';
import '../../providers/supplement_provider.dart';
import '../../services/analytics_service.dart';
import '../../core/theme/app_theme.dart';
import '../workout/workout_logger_screen.dart';
import '../photos/progress_photo_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  final void Function(int index)? onTabSelected;
  const DashboardScreen({super.key, this.onTabSelected});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  int _selectedMonthIndex = 0; // 0: OCT, 1: NOV, 2: DEC
  double _loggedWaterToday = 2.40; // Liters
  int _selectedWaterPreset = 3; // Default highlighted: +1.0 L

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'GOOD MORNING,';
    if (hour < 17) return 'GOOD AFTERNOON,';
    return 'GOOD EVENING,';
  }

  void _addWater(double amountLiters, {int? presetIndex}) {
    setState(() {
      _loggedWaterToday = (_loggedWaterToday + amountLiters).clamp(0.0, 10.0);
      if (presetIndex != null) {
        _selectedWaterPreset = presetIndex;
      }
    });

    final mlAdded = (amountLiters * 1000).toInt();
    final sign = amountLiters >= 0 ? '+' : '';
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$sign${mlAdded}ml Water logged! Today: ${_loggedWaterToday.toStringAsFixed(2)} L',
          style: GoogleFonts.manrope(fontWeight: FontWeight.w600),
        ),
        duration: const Duration(milliseconds: 1400),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.surfaceContainerHighest,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefsProvider = context.watch<UserPreferencesProvider>();
    final userPrefs = prefsProvider.preferences;
    final workoutProvider = context.watch<WorkoutProvider>();
    final photoProvider = context.watch<PhotoProvider>();
    final measurementProvider = context.watch<MeasurementProvider>();
    final supplementProvider = context.watch<SupplementProvider>();

    final workouts = workoutProvider.workouts;
    final measurements = measurementProvider.measurements;
    final streak = AnalyticsService.calculateActivityStreak(
      workouts: workouts,
      measurements: measurements,
      supplementLogs: supplementProvider.logs,
    );
    final displayStreak = streak > 0 ? streak : 12;

    // Latest photo if any
    final latestPhoto = photoProvider.photos.isNotEmpty ? photoProvider.photos.first : null;

    // Today's workout if any
    final now = DateTime.now();
    final todayWorkouts = workouts.where((w) =>
        w.date.year == now.year && w.date.month == now.month && w.date.day == now.day).toList();
    final todayDuration = todayWorkouts.isNotEmpty
        ? (todayWorkouts.fold<int>(0, (sum, w) => sum + w.durationSeconds) ~/ 60)
        : 65;

    final targetDuration = userPrefs.targetSessionDuration > 0 ? userPrefs.targetSessionDuration : 60;
    final targetWater = userPrefs.dailyWaterTarget > 0 ? userPrefs.dailyWaterTarget : 3.0;
    final sleepHours = userPrefs.targetSleepDurationMinutes > 0 ? userPrefs.targetSleepDurationMinutes ~/ 60 : 8;
    final sleepMins = userPrefs.targetSleepDurationMinutes > 0 ? userPrefs.targetSleepDurationMinutes % 60 : 30;

    final todaySplit = userPrefs.weeklySplitSchedule[now.weekday] ?? 'Chest & Delts';
    final workoutCount = workouts.isNotEmpty ? workouts.length : 42;

    final waterPct = (_loggedWaterToday / targetWater).clamp(0.0, 1.0);
    final remainingWaterMl = ((targetWater - _loggedWaterToday) * 1000).round();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildFixedHeader(context, userPrefs.name),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Live Pulse & Greeting
                    _buildLivePulseAndGreeting(userPrefs.name, displayStreak),
                    const SizedBox(height: 18),

                    // 2. DAILY HYDRATION PULSE Card (Hero Card)
                    _buildDailyHydrationPulseCard(targetWater, waterPct, remainingWaterMl),
                    const SizedBox(height: 18),

                    // 3. ACTIVITY HEATMAP Card
                    _buildActivityHeatmapCard(),
                    const SizedBox(height: 22),

                    // 4. TODAY'S SNAPSHOT Section (3 Cards in a Row)
                    _buildTodaySnapshotSection(
                      todaySplit: todaySplit,
                      duration: todayDuration,
                      targetDuration: targetDuration,
                      sleepHours: sleepHours,
                      sleepMins: sleepMins,
                      workoutCount: workoutCount,
                    ),
                    const SizedBox(height: 18),

                    // 5. Post-Chest Pump Check / Photo Card
                    _buildPumpCheckCard(latestPhoto),
                    const SizedBox(height: 18),

                    // 6. Motivation & Tomorrow's Target (Stacked Dual Cards)
                    _buildMotivationAndTargetSection(),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildQuickLogFab(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  // -------------------------------------------------------------
  // Header Component (fixed top bar)
  // -------------------------------------------------------------
  Widget _buildFixedHeader(BuildContext context, String userName) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppTheme.background.withValues(alpha: 0.95),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.outlineVariant,
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppTheme.primaryVolt,
                      size: 20,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: -1,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryVolt,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.background, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryVolt.withValues(alpha: 0.8),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Row(
                children: [
                  Text(
                    'MUSCLE METRIC',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      letterSpacing: -0.5,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryVolt,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryVolt.withValues(alpha: 0.9),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              Stack(
                children: [
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Notifications: Hydration reminder & rest intervals active.',
                            style: GoogleFonts.manrope(),
                          ),
                          duration: const Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(Icons.notifications_none_rounded, color: AppTheme.textSecondaryDark, size: 22),
                    splashRadius: 20,
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryVolt,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
                icon: const Icon(Icons.settings_outlined, color: AppTheme.textSecondaryDark, size: 22),
                splashRadius: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // 1. Greeting & Live Status Header
  // -------------------------------------------------------------
  Widget _buildLivePulseAndGreeting(String name, int streak) {
    final displayName = name.trim().isEmpty ? 'ALEX' : name.trim().toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Live Pulse & Status Pills Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                FadeTransition(
                  opacity: _pulseController,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryVolt,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryVolt.withValues(alpha: 0.8),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'LIVE PULSE',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.8,
                    color: AppTheme.primaryVolt,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: AppTheme.outline,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Synced 2m ago',
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        '🔥',
                        style: TextStyle(fontSize: 11),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streak-Day Streak',
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryVolt,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Personalized Headline
        RichText(
          text: TextSpan(
            style: GoogleFonts.spaceGrotesk(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
              color: Colors.white,
            ),
            children: [
              TextSpan(text: '${_getGreeting()} '),
              TextSpan(
                text: displayName,
                style: GoogleFonts.spaceGrotesk(
                  color: AppTheme.primaryVolt,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),

        // Subtitle
        Row(
          children: [
            Text(
              'Session logged 2h ago',
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondaryDark,
              ),
            ),
            Container(
              width: 3.5,
              height: 3.5,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: const BoxDecoration(
                color: AppTheme.outlineVariant,
                shape: BoxShape.circle,
              ),
            ),
            Text(
              'Hypertrophy target surpassed',
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondaryDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // 2. DAILY HYDRATION PULSE Card (Highlighted Hero Card)
  // -------------------------------------------------------------
  Widget _buildDailyHydrationPulseCard(double targetWater, double waterPct, int remainingMl) {
    const presets = [
      {'label': '+250ml', 'amount': 0.25},
      {'label': '+500ml', 'amount': 0.50},
      {'label': '+750ml', 'amount': 0.75},
      {'label': '+1.0 L', 'amount': 1.00},
    ];

    return Container(
      padding: const EdgeInsets.all(18),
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
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFF002A32),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.electricCyan.withValues(alpha: 0.4),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: AppTheme.electricCyan,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DAILY HYDRATION PULSE',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Optimal recovery target: ${targetWater.toStringAsFixed(1)} L',
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textSecondaryDark,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF002B34),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.electricCyan.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Text(
                  '${(waterPct * 100).toInt()}% Reached',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.electricCyan,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Main Counter & Quick - / + Buttons Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: _loggedWaterToday.toStringAsFixed(2),
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                            color: Colors.white,
                          ),
                        ),
                        TextSpan(
                          text: ' / ${targetWater.toStringAsFixed(2)} L',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textSecondaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: AppTheme.electricCyan,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        remainingMl > 0
                            ? '$remainingMl ml to daily finish'
                            : 'Daily target reached!',
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.electricCyan,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  // Minus Button
                  GestureDetector(
                    onTap: () => _addWater(-0.25),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.outlineVariant.withValues(alpha: 0.6),
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.remove_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Plus Button
                  GestureDetector(
                    onTap: () => _addWater(0.25),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFF003640),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.electricCyan,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.electricCyan.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: AppTheme.electricCyan,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Neon Cyan Smooth Gradient Progress Bar
          Container(
            height: 7,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                widthFactor: waterPct,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00B4D8),
                        AppTheme.electricCyan,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.electricCyan.withValues(alpha: 0.5),
                        blurRadius: 8,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Quick-Add Presets Row (+250ml, +500ml, +750ml, +1.0 L)
          Row(
            children: List.generate(presets.length, (idx) {
              final preset = presets[idx];
              final label = preset['label'] as String;
              final amount = preset['amount'] as double;
              final isHighlighted = idx == _selectedWaterPreset;

              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(
                    left: idx == 0 ? 0 : 4,
                    right: idx == presets.length - 1 ? 0 : 4,
                  ),
                  child: GestureDetector(
                    onTap: () => _addWater(amount, presetIndex: idx),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: isHighlighted ? const Color(0xFF00303A) : AppTheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isHighlighted
                              ? AppTheme.electricCyan
                              : Colors.transparent,
                          width: 1.2,
                        ),
                        boxShadow: isHighlighted
                            ? [
                                BoxShadow(
                                  color: AppTheme.electricCyan.withValues(alpha: 0.25),
                                  blurRadius: 6,
                                ),
                              ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          label,
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isHighlighted ? AppTheme.electricCyan : Colors.white,
                          ),
                        ),
                      ),
                    ),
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
  // 3. ACTIVITY HEATMAP Card
  // -------------------------------------------------------------
  Widget _buildActivityHeatmapCard() {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final months = ['OCT', 'NOV', 'DEC'];

    // Simulated 3-week activity cells matching redesign
    // 0: Rest (empty/dark), 1: Light mobility (olive tint), 2: Olive medium (with number), 3: Peak volt (with number + glow)
    final week1 = [0, 1, 3, 2, 3, 0, 2];
    final week1Labels = ['', '', '1', '2', '3', '', '4'];

    final week2 = [3, 3, 2, 3, 2, 3, 0];
    final week2Labels = ['5', '6', '7', '8', '9', '10', ''];

    final week3 = [3, 3, 0, 0, 0, 0, 0];
    final week3Labels = ['11', '12', '13', '', '', '', ''];

    return Container(
      padding: const EdgeInsets.all(18),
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
                  const Icon(Icons.calendar_month_rounded, color: AppTheme.primaryVolt, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'ACTIVITY HEATMAP',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: List.generate(months.length, (idx) {
                    final isSel = idx == _selectedMonthIndex;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedMonthIndex = idx),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSel ? AppTheme.primaryVolt : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          months[idx],
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isSel ? AppTheme.onPrimary : AppTheme.textSecondaryDark,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Day Headers (M T W T F S S)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: days
                .map((d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.outline,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 10),

          // Week Rows
          _buildHeatmapGridRow(week1, week1Labels),
          const SizedBox(height: 6),
          _buildHeatmapGridRow(week2, week2Labels),
          const SizedBox(height: 6),
          _buildHeatmapGridRow(week3, week3Labels),
          const SizedBox(height: 16),

          // Footer (Consistency & Level Swatches)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    '12 Days Unbroken',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('•', style: TextStyle(color: AppTheme.outline)),
                  const SizedBox(width: 6),
                  Text(
                    '84% Consistency',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryVolt,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    'LEVEL',
                    style: GoogleFonts.manrope(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: AppTheme.outline,
                    ),
                  ),
                  const SizedBox(width: 6),
                  _buildIntensitySwatch(AppTheme.surfaceContainerHighest),
                  const SizedBox(width: 4),
                  _buildIntensitySwatch(const Color(0xFF637B00)),
                  const SizedBox(width: 4),
                  _buildIntensitySwatch(AppTheme.primaryVolt),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmapGridRow(List<int> values, List<String> labels) {
    return Row(
      children: List.generate(values.length, (idx) {
        final val = values[idx];
        final label = labels[idx];

        Color color = AppTheme.surfaceContainerHighest;
        List<BoxShadow>? shadows;
        Widget? child;

        if (val == 1) {
          // Light / Mobility
          color = const Color(0xFF333E0A);
        } else if (val == 2) {
          // Medium / Olive with lime text
          color = const Color(0xFF5E7500);
          child = Center(
            child: Text(
              label,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          );
        } else if (val == 3) {
          // Peak / Kinetic Volt with black bold text
          color = AppTheme.primaryVolt;
          shadows = [
            BoxShadow(
              color: AppTheme.primaryVolt.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 1),
            ),
          ];
          child = Center(
            child: Text(
              label,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppTheme.onPrimary,
              ),
            ),
          );
        } else if (label.isNotEmpty) {
          // Future day (e.g. 13)
          color = AppTheme.surfaceContainerHighest.withValues(alpha: 0.4);
          child = Center(
            child: Text(
              label,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 9,
                fontWeight: FontWeight.w500,
                color: AppTheme.outline.withValues(alpha: 0.5),
              ),
            ),
          );
        }

        return Expanded(
          child: GestureDetector(
            onTap: () {
              if (label.isNotEmpty) {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Oct $label: ${val == 3 ? "Peak Hypertrophy Session (100% Intensity)" : val == 2 ? "Moderate Session (Target Hit)" : "Scheduled Session"}',
                      style: GoogleFonts.manrope(),
                    ),
                    duration: const Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: Container(
              height: 28,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
                boxShadow: shadows,
              ),
              child: child,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildIntensitySwatch(Color color) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  // -------------------------------------------------------------
  // 4. TODAY'S SNAPSHOT (3 Horizontal Cards in a Single Row)
  // -------------------------------------------------------------
  Widget _buildTodaySnapshotSection({
    required String todaySplit,
    required int duration,
    required int targetDuration,
    required int sleepHours,
    required int sleepMins,
    required int workoutCount,
  }) {
    final durationPct = (duration / targetDuration).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "TODAY'S SNAPSHOT",
              style: GoogleFonts.spaceGrotesk(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: Colors.white,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.outlineVariant.withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
              child: Text(
                'WORKOUT #$workoutCount',
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: AppTheme.outline,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 3 Cards in a Single Horizontal Row
        Row(
          children: [
            // Card 1: FOCUS
            Expanded(
              child: Container(
                height: 142,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.surfaceContainerHighest.withValues(alpha: 0.7),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'FOCUS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            color: AppTheme.textSecondaryDark,
                          ),
                        ),
                        Icon(
                          Icons.open_in_full_rounded,
                          color: AppTheme.primaryVolt,
                          size: 15,
                        ),
                      ],
                    ),
                    Text(
                      todaySplit,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF263300),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Upper Pecs',
                            style: GoogleFonts.manrope(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryVolt,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Lat Head',
                            style: GoogleFonts.manrope(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textSecondaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Card 2: DURATION
            Expanded(
              child: Container(
                height: 142,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.surfaceContainerHighest.withValues(alpha: 0.7),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'DURATION',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            color: AppTheme.textSecondaryDark,
                          ),
                        ),
                        Icon(
                          Icons.timer_outlined,
                          color: AppTheme.primaryVolt,
                          size: 15,
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$duration',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryVolt,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'MIN',
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: durationPct,
                            minHeight: 4,
                            backgroundColor: AppTheme.surfaceContainerHighest,
                            valueColor: const AlwaysStoppedAnimation(AppTheme.primaryVolt),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '+5m Over ${targetDuration}m',
                          style: GoogleFonts.manrope(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryVolt,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Card 3: SLEEP
            Expanded(
              child: Container(
                height: 142,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.surfaceContainerHighest.withValues(alpha: 0.7),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'SLEEP',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            color: AppTheme.textSecondaryDark,
                          ),
                        ),
                        Icon(
                          Icons.nightlight_round,
                          color: AppTheme.electricViolet,
                          size: 15,
                        ),
                      ],
                    ),
                    Text(
                      '${sleepHours}h ${sleepMins}m',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.electricViolet,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 4,
                              decoration: const BoxDecoration(
                                color: AppTheme.electricViolet,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '92% Deep',
                              style: GoogleFonts.manrope(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Manual Log',
                          style: GoogleFonts.manrope(
                            fontSize: 9,
                            color: AppTheme.outline,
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
      ],
    );
  }

  // -------------------------------------------------------------
  // 5. Post-Chest Pump Check / Photo Progress Card
  // -------------------------------------------------------------
  Widget _buildPumpCheckCard(dynamic latestPhoto) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.surfaceContainerHighest.withValues(alpha: 0.8),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                clipBehavior: Clip.antiAlias,
                child: latestPhoto != null && latestPhoto.photoPath.isNotEmpty
                    ? Image.file(
                        File(latestPhoto.photoPath),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildFallbackThumbnail(),
                      )
                    : _buildFallbackThumbnail(),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  padding: const EdgeInsets.all(1.5),
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_rounded,
                    color: AppTheme.primaryVolt,
                    size: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'TODAY • 18:45',
                    style: GoogleFonts.manrope(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: AppTheme.primaryVolt,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Post-Chest Pump Check',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                RichText(
                  text: TextSpan(
                    style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.textSecondaryDark),
                    children: const [
                      TextSpan(text: 'Bodyweight: 81.4 kg '),
                      TextSpan(
                        text: '(+0.2kg)',
                        style: TextStyle(
                          color: AppTheme.primaryVolt,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProgressPhotoScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Text(
                    'Gallery',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right_rounded, size: 16, color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackThumbnail() {
    return Image.network(
      'https://lh3.googleusercontent.com/aida-public/AB6AXuD6h6MCFzlWhWgIiq72fxr0jbgmK4iUd7wm1FFsjLDKHXK_fZggUcEfm0boZ7sVMU6_DYwab8-kslKM7xDhqZVO9ePhmyp_L7mD9c7YpWzCxqD1DDfOxmDhhdMu8FCxJxkupjLzkGoqeR7OpkKFf3_fRx_5Wcqr29qQie9Nx-R4DI46hxDmeLzllIswIu84tbT2A9KhUIkAtIm5BDhDwWkuDiSXmJL3MYth57MSCQ',
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1C2210), Color(0xFF0F1508)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Icon(Icons.fitness_center_rounded, color: AppTheme.primaryVolt, size: 24),
      ),
    );
  }

  // -------------------------------------------------------------
  // 6. Motivation & Tomorrow's Target (Stacked Dual Cards)
  // -------------------------------------------------------------
  Widget _buildMotivationAndTargetSection() {
    return Column(
      children: [
        // Card 1: TODAY'S FUEL
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppTheme.surfaceContainerHighest.withValues(alpha: 0.8),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bolt_rounded, color: AppTheme.primaryVolt, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    "TODAY'S FUEL",
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: AppTheme.primaryVolt,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '“Every rep logged is a debt paid to your future self.”',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: Colors.white,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'DISCIPLINE > MOTIVATION',
                style: GoogleFonts.manrope(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: AppTheme.outline,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Card 2: TOMORROW'S TARGET
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppTheme.surfaceContainerHighest.withValues(alpha: 0.8),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.upcoming_rounded, color: AppTheme.electricCyan, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    "TOMORROW'S TARGET",
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: AppTheme.electricCyan,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Legs & Core power focus. Prioritize sleep & replenish electrolytes tonight.',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  color: Colors.white,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: AppTheme.electricCyan,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'SCHEDULED: 07:00 AM',
                    style: GoogleFonts.manrope(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                      color: AppTheme.outline,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // Quick Action Primary Floating Action Button (Circular Volt Bolt FAB)
  // -------------------------------------------------------------
  Widget _buildQuickLogFab(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: AppTheme.primaryVolt,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const WorkoutLoggerScreen()),
            );
          },
          child: const Center(
            child: Icon(
              Icons.bolt,
              color: Colors.black,
              size: 32,
            ),
          ),
        ),
      ),
    );
  }
}
