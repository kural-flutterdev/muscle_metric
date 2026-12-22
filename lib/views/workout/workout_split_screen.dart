import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/user_preferences_provider.dart';
import '../../models/workout_split.dart';
import '../../core/theme/app_theme.dart';

class WorkoutSplitScreen extends StatefulWidget {
  const WorkoutSplitScreen({super.key});

  @override
  State<WorkoutSplitScreen> createState() => _WorkoutSplitScreenState();
}

class _WorkoutSplitScreenState extends State<WorkoutSplitScreen> {
  // Local list of 7 day splits (Index 0 = Mon ... Index 6 = Sun)
  late List<String> _currentSplits;

  @override
  void initState() {
    super.initState();
    final prefs = context.read<UserPreferencesProvider>().preferences;
    _syncSplitsFromPrefs(prefs.weeklySplitSchedule);
  }

  void _syncSplitsFromPrefs(Map<int, String> schedule) {
    _currentSplits = List.generate(7, (index) {
      final weekday = index + 1;
      return schedule[weekday] ?? 'Rest & Recovery';
    });
  }

  void _onReorder(
    int oldIndex,
    int newIndex,
    UserPreferencesProvider prefsProvider,
  ) {
    HapticFeedback.mediumImpact();
    setState(() {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = _currentSplits.removeAt(oldIndex);
      _currentSplits.insert(newIndex, item);
    });

    // Persist new reordered schedule
    final newSchedule = <int, String>{};
    for (int i = 0; i < 7; i++) {
      newSchedule[i + 1] = _currentSplits[i];
    }
    prefsProvider.updateEntireSchedule(WorkoutSplitPresets.custom, newSchedule);
  }

  void _assignSplitToDay(
    int weekday,
    String splitName,
    UserPreferencesProvider prefsProvider,
  ) {
    HapticFeedback.lightImpact();
    setState(() {
      _currentSplits[weekday - 1] = splitName;
    });
    prefsProvider.updateDaySplit(weekday, splitName);
  }

  @override
  Widget build(BuildContext context) {
    final prefsProvider = context.watch<UserPreferencesProvider>();
    final prefs = prefsProvider.preferences;
    final currentPreset = prefs.workoutSplitPreset;

    final activeDaysCount = _currentSplits
        .where((s) => !s.toLowerCase().contains('rest'))
        .length;
    final restDaysCount = 7 - activeDaysCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Workout Split & Routine",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // Routine Overview Hero Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF16222F), Color(0xFF0F1722)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.primaryNeon.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryNeon.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.tune_rounded,
                            color: AppTheme.primaryNeon,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "WEEKLY SPLIT PROGRAM",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryNeon,
                                letterSpacing: 1.0,
                              ),
                            ),
                            Text(
                              "$activeDaysCount Days Workout • $restDaysCount Days Rest",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "${(activeDaysCount / 7 * 100).toInt()}% LOAD",
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  "Tap any day to choose a split, or use the drag handle (☰) to rearrange your weekly sequence.",
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondaryDark,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Split Frequency Presets
          const Text(
            "SELECT SPLIT PRESET",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: AppTheme.textSecondaryDark,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildPresetChip(
                context,
                title: "3-Day Split",
                presetKey: WorkoutSplitPresets.threeDay,
                currentPreset: currentPreset,
                onSelected: () {
                  prefsProvider.updateWorkoutSplitPreset(
                    WorkoutSplitPresets.threeDay,
                  );
                  setState(() {
                    _syncSplitsFromPrefs(
                      prefsProvider.preferences.weeklySplitSchedule,
                    );
                  });
                },
              ),
              _buildPresetChip(
                context,
                title: "4-Day Split",
                presetKey: WorkoutSplitPresets.fourDay,
                currentPreset: currentPreset,
                onSelected: () {
                  prefsProvider.updateWorkoutSplitPreset(
                    WorkoutSplitPresets.fourDay,
                  );
                  setState(() {
                    _syncSplitsFromPrefs(
                      prefsProvider.preferences.weeklySplitSchedule,
                    );
                  });
                },
              ),
              _buildPresetChip(
                context,
                title: "5-Day Split",
                presetKey: WorkoutSplitPresets.fiveDay,
                currentPreset: currentPreset,
                onSelected: () {
                  prefsProvider.updateWorkoutSplitPreset(
                    WorkoutSplitPresets.fiveDay,
                  );
                  setState(() {
                    _syncSplitsFromPrefs(
                      prefsProvider.preferences.weeklySplitSchedule,
                    );
                  });
                },
              ),
              _buildPresetChip(
                context,
                title: "6-Day Split (PPL)",
                presetKey: WorkoutSplitPresets.sixDay,
                currentPreset: currentPreset,
                onSelected: () {
                  prefsProvider.updateWorkoutSplitPreset(
                    WorkoutSplitPresets.sixDay,
                  );
                  setState(() {
                    _syncSplitsFromPrefs(
                      prefsProvider.preferences.weeklySplitSchedule,
                    );
                  });
                },
              ),
              _buildPresetChip(
                context,
                title: "7-Day Split",
                presetKey: WorkoutSplitPresets.sevenDay,
                currentPreset: currentPreset,
                onSelected: () {
                  prefsProvider.updateWorkoutSplitPreset(
                    WorkoutSplitPresets.sevenDay,
                  );
                  setState(() {
                    _syncSplitsFromPrefs(
                      prefsProvider.preferences.weeklySplitSchedule,
                    );
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Schedule Header with Drag Hint
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "SCHEDULE (MON - SUN)",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: AppTheme.textSecondaryDark,
                  letterSpacing: 1.0,
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.drag_indicator_rounded,
                    size: 14,
                    color: AppTheme.textSecondaryDark,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    "Hold ☰ to reorder",
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.primaryNeon.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Reorderable Day-By-Day List
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: 7,
            onReorder: (oldIdx, newIdx) =>
                _onReorder(oldIdx, newIdx, prefsProvider),
            itemBuilder: (context, index) {
              final weekday = index + 1; // 1 = Mon ... 7 = Sun
              final splitName = _currentSplits[index];
              final splitInfo = WorkoutSplitPresets.getInfo(splitName);
              final dayName = WorkoutSplitPresets.getDayName(weekday);
              final dayShort = WorkoutSplitPresets.getDayShort(weekday);
              final isToday = DateTime.now().weekday == weekday;

              return Container(
                key: ValueKey('day_card_$index'),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isToday
                        ? AppTheme.primaryNeon
                        : (splitInfo.isRestDay
                              ? AppTheme.darkBorder
                              : splitInfo.accentColor.withValues(alpha: 0.35)),
                    width: isToday ? 1.5 : 1.0,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _showSplitPicker(
                    context,
                    weekday,
                    dayName,
                    splitName,
                    prefsProvider,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isToday
                                    ? AppTheme.primaryNeon.withValues(
                                        alpha: 0.2,
                                      )
                                    : Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                dayShort,
                                style: TextStyle(
                                  color: isToday
                                      ? AppTheme.primaryNeon
                                      : Colors.white70,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        dayName,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: isToday
                                              ? AppTheme.primaryNeon
                                              : Colors.white,
                                        ),
                                      ),
                                      if (isToday) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.primaryNeon,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: const Text(
                                            "TODAY",
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 9,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    splitInfo.name,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: splitInfo.accentColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              splitInfo.icon,
                              color: splitInfo.accentColor,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              icon: const Icon(
                                Icons.edit_rounded,
                                color: AppTheme.textSecondaryDark,
                                size: 18,
                              ),
                              tooltip: "Change Split",
                              onPressed: () => _showSplitPicker(
                                context,
                                weekday,
                                dayName,
                                splitName,
                                prefsProvider,
                              ),
                            ),
                            const SizedBox(width: 4),
                            // Reorder Drag Handle
                            ReorderableDragStartListener(
                              index: index,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.drag_indicator_rounded,
                                  color: AppTheme.primaryNeon,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (!splitInfo.isRestDay) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: splitInfo.primaryMuscles.map((muscle) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: splitInfo.accentColor.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: splitInfo.accentColor.withValues(
                                      alpha: 0.25,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  muscle,
                                  style: TextStyle(
                                    color: splitInfo.accentColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ] else ...[
                          const SizedBox(height: 8),
                          Text(
                            splitInfo.subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondaryDark,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.darkCard,
            border: const Border(
              top: BorderSide(color: AppTheme.darkBorder, width: 1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryNeon,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 4,
              ),
              icon: const Icon(
                Icons.check_circle_rounded,
                color: Colors.black,
                size: 22,
              ),
              label: Text(
                "CONFIRM WORKOUT SPLIT",
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: Colors.black,
                ),
              ),
              onPressed: () => _confirmAndPop(context, currentPreset),
            ),
          ),
        ),
      ),
    );
  }

  void _confirmAndPop(BuildContext context, String presetName) {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.darkCard,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppTheme.primaryNeon, width: 1.2),
        ),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AppTheme.primaryNeon,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Workout split routine confirmed ($presetName)",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
    Navigator.pop(context);
  }

  Widget _buildPresetChip(
    BuildContext context, {
    required String title,
    required String presetKey,
    required String currentPreset,
    required VoidCallback onSelected,
  }) {
    final isSelected = currentPreset == presetKey;

    return ChoiceChip(
      label: Text(title),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: AppTheme.primaryNeon,
      backgroundColor: AppTheme.darkCard,
      labelStyle: TextStyle(
        color: isSelected ? Colors.black : Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
      side: BorderSide(
        color: isSelected ? AppTheme.primaryNeon : AppTheme.darkBorder,
      ),
    );
  }

  void _showSplitPicker(
    BuildContext context,
    int weekday,
    String dayName,
    String currentSplit,
    UserPreferencesProvider prefsProvider,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomCtx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Assign Split for $dayName",
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          "Select muscle target or recovery day",
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondaryDark,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70),
                      onPressed: () => Navigator.pop(bottomCtx),
                    ),
                  ],
                ),
              ),
              const Divider(color: AppTheme.darkBorder),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  children: WorkoutSplitPresets.availableSplits.map((split) {
                    final info = WorkoutSplitPresets.getInfo(split);
                    final isSelected =
                        currentSplit.toLowerCase() == split.toLowerCase();

                    return ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: info.accentColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          info.icon,
                          color: info.accentColor,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        info.name,
                        style: TextStyle(
                          color: isSelected ? info.accentColor : Colors.white,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        info.subtitle,
                        style: const TextStyle(
                          color: AppTheme.textSecondaryDark,
                          fontSize: 12,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(
                              Icons.check_circle_rounded,
                              color: info.accentColor,
                            )
                          : null,
                      onTap: () {
                        _assignSplitToDay(weekday, split, prefsProvider);
                        Navigator.pop(bottomCtx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("$dayName set to ${info.name}"),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
