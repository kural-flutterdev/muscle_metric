import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/user_preferences_provider.dart';
import '../../core/theme/app_theme.dart';
import '../OCR_import/ocr_import_screen.dart';
import '../export/pdf_export_screen.dart';
import '../main_navigation.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final List<Map<String, dynamic>> _accentColors = [
    {'name': 'KINETIC VOLT', 'color': const Color(0xFFCAFD00)},
    {'name': 'ELECTRIC CYAN', 'color': const Color(0xFF00E3FD)},
    {'name': 'NEON VIOLET', 'color': const Color(0xFF7000FF)},
    {'name': 'SOLAR AMBER', 'color': const Color(0xFFFFB800)},
  ];

  @override
  Widget build(BuildContext context) {
    final prefsProvider = context.watch<UserPreferencesProvider>();
    final prefs = prefsProvider.preferences;

    final selectedAccentIdx = prefs.accentColorIndex.clamp(0, _accentColors.length - 1);
    final activeColorName = _accentColors[selectedAccentIdx]['name'] as String;

    final sleepHours = prefs.targetSleepDurationMinutes ~/ 60;
    final sleepMins = prefs.targetSleepDurationMinutes % 60;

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
                    // Page Title
                    Text(
                      'PREFERENCES & CONTROL',
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: AppTheme.primaryVolt,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'SETTINGS',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ATHLETE PROFILE & ACCOUNT
                    _buildSectionHeader('ATHLETE PROFILE'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                  color: AppTheme.primaryVolt,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.person, color: AppTheme.onPrimary, size: 24),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Name: ${prefs.name}',
                                      style: GoogleFonts.spaceGrotesk(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      'Tier: Kinetic Elite',
                                      style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.primaryVolt),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  final nameCtrl = TextEditingController(text: prefs.name);
                                  showDialog(
                                    context: context,
                                    builder: (dlgCtx) => AlertDialog(
                                      backgroundColor: AppTheme.surfaceContainerHighest,
                                      title: const Text('Change Name', style: TextStyle(color: Colors.white)),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Enter your new athlete display name:',
                                            style: TextStyle(color: AppTheme.textSecondaryDark, fontSize: 13),
                                          ),
                                          const SizedBox(height: 12),
                                          TextField(
                                            controller: nameCtrl,
                                            style: const TextStyle(color: Colors.white),
                                            decoration: const InputDecoration(
                                              hintText: 'Athlete Name',
                                              hintStyle: TextStyle(color: AppTheme.outline),
                                            ),
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(dlgCtx),
                                          child: const Text('CANCEL'),
                                        ),
                                        FilledButton(
                                          style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryVolt),
                                          onPressed: () {
                                            if (nameCtrl.text.trim().isNotEmpty) {
                                              prefsProvider.updatePreferences(name: nameCtrl.text.trim());
                                            }
                                            Navigator.pop(dlgCtx);
                                          },
                                          child: const Text('SAVE', style: TextStyle(color: AppTheme.onPrimary, fontWeight: FontWeight.bold)),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                child: const Text('Change Name', style: TextStyle(color: AppTheme.primaryVolt, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const Divider(height: 24, color: AppTheme.outlineVariant),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'GOOGLE ACCOUNT',
                                    style: GoogleFonts.manrope(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondaryDark),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Guest / Offline Mode',
                                    style: GoogleFonts.spaceGrotesk(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
                                  ),
                                ],
                              ),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: AppTheme.outline),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                ),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Offline Local Mode active.')),
                                  );
                                },
                                child: const Text('Sign In', style: TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 1: THEME & ACCENT COLOR
                    _buildSectionHeader('THEME & ACCENT COLOR'),
                    const SizedBox(height: 12),
                    Container(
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
                                'ACTIVE ACCENT',
                                style: GoogleFonts.manrope(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textSecondaryDark,
                                ),
                              ),
                              Text(
                                activeColorName,
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _accentColors[selectedAccentIdx]['color'] as Color,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // Swatches
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(_accentColors.length, (idx) {
                              final item = _accentColors[idx];
                              final isSel = idx == selectedAccentIdx;
                              final col = item['color'] as Color;
                              return GestureDetector(
                                onTap: () {
                                  prefsProvider.updatePreferences(accentColorIndex: idx);
                                },
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: col,
                                    shape: BoxShape.circle,
                                    border: isSel
                                        ? Border.all(color: Colors.white, width: 3)
                                        : null,
                                    boxShadow: isSel
                                        ? [
                                            BoxShadow(
                                              color: col.withValues(alpha: 0.5),
                                              blurRadius: 12,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: isSel
                                      ? const Icon(Icons.check_rounded, color: Colors.black, size: 22)
                                      : null,
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 16),
                          const Divider(height: 1, color: AppTheme.outlineVariant),
                          const SizedBox(height: 12),
                          // OLED Pure Black Switch
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.contrast_rounded, color: AppTheme.primaryVolt, size: 20),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'OLED Pure Black',
                                      style: GoogleFonts.spaceGrotesk(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      'True #000000 canvas for maximum contrast',
                                      style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.textSecondaryDark),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: prefs.oledPureBlack,
                                activeColor: AppTheme.primaryVolt,
                                activeTrackColor: AppTheme.primaryVolt.withValues(alpha: 0.3),
                                inactiveThumbColor: AppTheme.outline,
                                inactiveTrackColor: AppTheme.surfaceContainerHighest,
                                onChanged: (val) {
                                  prefsProvider.updatePreferences(oledPureBlack: val);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 2: DAILY TARGETS
                    _buildSectionHeader('DAILY TARGETS'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          // Water Goal
                          _buildStepperRow(
                            icon: Icons.water_drop_rounded,
                            iconColor: AppTheme.electricCyan,
                            title: 'Daily Water Goal',
                            valueString: '${prefs.dailyWaterTarget.toStringAsFixed(1)} L',
                            valueColor: AppTheme.electricCyan,
                            onMinus: () {
                              if (prefs.dailyWaterTarget > 1.0) {
                                prefsProvider.updatePreferences(
                                  dailyWaterTarget: prefs.dailyWaterTarget - 0.25,
                                );
                              }
                            },
                            onPlus: () {
                              if (prefs.dailyWaterTarget < 8.0) {
                                prefsProvider.updatePreferences(
                                  dailyWaterTarget: prefs.dailyWaterTarget + 0.25,
                                );
                              }
                            },
                          ),
                          const Divider(height: 24, color: AppTheme.outlineVariant),
                          // Session Duration
                          _buildStepperRow(
                            icon: Icons.timer_rounded,
                            iconColor: AppTheme.primaryVolt,
                            title: 'Target Session Duration',
                            valueString: '${prefs.targetSessionDuration} MIN',
                            valueColor: AppTheme.primaryVolt,
                            onMinus: () {
                              if (prefs.targetSessionDuration > 15) {
                                prefsProvider.updatePreferences(
                                  targetSessionDuration: prefs.targetSessionDuration - 15,
                                );
                              }
                            },
                            onPlus: () {
                              if (prefs.targetSessionDuration < 180) {
                                prefsProvider.updatePreferences(
                                  targetSessionDuration: prefs.targetSessionDuration + 15,
                                );
                              }
                            },
                          ),
                          const Divider(height: 24, color: AppTheme.outlineVariant),
                          // Target Sleep
                          _buildStepperRow(
                            icon: Icons.bedtime_rounded,
                            iconColor: AppTheme.electricViolet,
                            title: 'Target Sleep',
                            valueString: '${sleepHours}h ${sleepMins.toString().padLeft(2, '0')}m',
                            valueColor: AppTheme.electricViolet,
                            onMinus: () {
                              if (prefs.targetSleepDurationMinutes > 240) {
                                prefsProvider.updatePreferences(
                                  targetSleepDurationMinutes: prefs.targetSleepDurationMinutes - 30,
                                );
                              }
                            },
                            onPlus: () {
                              if (prefs.targetSleepDurationMinutes < 720) {
                                prefsProvider.updatePreferences(
                                  targetSleepDurationMinutes: prefs.targetSleepDurationMinutes + 30,
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 3: MOTIVATION & REMINDERS
                    _buildSectionHeader('MOTIVATION & REMINDERS'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          _buildSwitchRow(
                            title: 'Daily & Tomorrow Motivation',
                            desc: 'Morning hype & next-day prep brief',
                            value: prefs.dailyMotivationEnabled,
                            onChanged: (val) {
                              prefsProvider.updatePreferences(dailyMotivationEnabled: val);
                            },
                          ),
                          const Divider(height: 20, color: AppTheme.outlineVariant),
                          _buildSwitchRow(
                            title: 'Post-Gym Log Reminder (20:00)',
                            desc: 'Nudge to record sets & RPE',
                            value: prefs.workoutReminder,
                            onChanged: (val) {
                              prefsProvider.updatePreferences(workoutReminder: val);
                            },
                          ),
                          const Divider(height: 20, color: AppTheme.outlineVariant),
                          _buildSwitchRow(
                            title: 'Streak Protection Alerts',
                            desc: 'Warn before a 24h training gap',
                            value: prefs.streakAlertEnabled,
                            onChanged: (val) {
                              prefsProvider.updatePreferences(streakAlertEnabled: val);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // SECTION 4: DATA & UNITS
                    _buildSectionHeader('DATA & UNITS'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          // Unit Switcher
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Unit System',
                                style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      prefsProvider.updatePreferences(weightUnit: 'kg', lengthUnit: 'cm');
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: prefs.weightUnit == 'kg' ? AppTheme.primaryVolt : AppTheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        'Metric kg/L',
                                        style: GoogleFonts.manrope(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: prefs.weightUnit == 'kg' ? AppTheme.onPrimary : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () {
                                      prefsProvider.updatePreferences(weightUnit: 'lbs', lengthUnit: 'inches');
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: prefs.weightUnit == 'lbs' ? AppTheme.primaryVolt : AppTheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        'Imperial lbs/oz',
                                        style: GoogleFonts.manrope(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: prefs.weightUnit == 'lbs' ? AppTheme.onPrimary : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Divider(height: 24, color: AppTheme.outlineVariant),
                          _buildActionTile(
                            icon: Icons.upload_file_rounded,
                            title: 'Import Heatmap Data',
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const OCRImportScreen()),
                              );
                            },
                          ),
                          const Divider(height: 20, color: AppTheme.outlineVariant),
                          _buildActionTile(
                            icon: Icons.ios_share_rounded,
                            title: 'Export Logs & Photos',
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const PDFExportScreen()),
                              );
                            },
                          ),
                          const Divider(height: 20, color: AppTheme.outlineVariant),
                          _buildActionTile(
                            icon: Icons.restart_alt_rounded,
                            title: 'Reset Preferences',
                            iconColor: AppTheme.accentCrimson,
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: AppTheme.surfaceContainerHighest,
                                  title: const Text('Reset Preferences?', style: TextStyle(color: Colors.white)),
                                  content: const Text('This will reset your goals, targets, and onboarding status.', style: TextStyle(color: AppTheme.textSecondaryDark)),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
                                    FilledButton(
                                      style: FilledButton.styleFrom(backgroundColor: AppTheme.accentCrimson),
                                      onPressed: () {
                                        prefsProvider.updatePreferences(
                                          isOnboarded: false,
                                          dailyWaterTarget: 3.0,
                                          targetSessionDuration: 60,
                                          targetSleepDurationMinutes: 480,
                                        );
                                        Navigator.pop(ctx);
                                      },
                                      child: const Text('RESET'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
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

  Widget _buildTopAppBar(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 8),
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
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                tooltip: 'Back',
              ),
              const SizedBox(width: 4),
              Text(
                'SETTINGS',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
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
              Container(
                width: 32,
                height: 32,
                margin: const EdgeInsets.only(right: 8),
                decoration: const BoxDecoration(
                  color: AppTheme.primaryVolt,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: AppTheme.onPrimary, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.manrope(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.0,
        color: AppTheme.textSecondaryDark,
      ),
    );
  }

  Widget _buildStepperRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String valueString,
    required Color valueColor,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.spaceGrotesk(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
              onTap: onMinus,
              borderRadius: BorderRadius.circular(16),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.remove_circle_outline_rounded, color: AppTheme.outline, size: 22),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              constraints: const BoxConstraints(minWidth: 54),
              alignment: Alignment.center,
              child: Text(
                valueString,
                style: GoogleFonts.spaceGrotesk(fontSize: 13, fontWeight: FontWeight.bold, color: valueColor),
              ),
            ),
            const SizedBox(width: 4),
            InkWell(
              onTap: onPlus,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(Icons.add_circle_outline_rounded, color: valueColor, size: 22),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSwitchRow({
    required String title,
    required String desc,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.textSecondaryDark),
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
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    Color iconColor = AppTheme.primaryVolt,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ],
          ),
          const Icon(Icons.chevron_right_rounded, color: AppTheme.outline, size: 20),
        ],
      ),
    );
  }
}
