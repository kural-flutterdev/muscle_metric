import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:provider/provider.dart';
import '../../providers/workout_provider.dart';
import '../../providers/measurement_provider.dart';
import '../../providers/supplement_provider.dart';
import '../../services/analytics_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/timeline_tile.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    final workouts = context.watch<WorkoutProvider>().workouts;
    final measurements = context.watch<MeasurementProvider>().measurements;
    final supplementLogs = context.watch<SupplementProvider>().logs;

    final streak = AnalyticsService.calculateActivityStreak(
      workouts: workouts,
      measurements: measurements,
      supplementLogs: supplementLogs,
    );

    final selectedDateStr = "${_selectedDay?.year}-${_selectedDay?.month.toString().padLeft(2, '0')}-${_selectedDay?.day.toString().padLeft(2, '0')}";

    final dayWorkouts = workouts.where((w) => "${w.date.year}-${w.date.month.toString().padLeft(2, '0')}-${w.date.day.toString().padLeft(2, '0')}" == selectedDateStr).toList();
    final dayMeasurements = measurements.where((m) => "${m.date.year}-${m.date.month.toString().padLeft(2, '0')}-${m.date.day.toString().padLeft(2, '0')}" == selectedDateStr).toList();
    final daySupplements = supplementLogs.where((s) => "${s.date.year}-${s.date.month.toString().padLeft(2, '0')}-${s.date.day.toString().padLeft(2, '0')}" == selectedDateStr).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Fitness Calendar & Timeline", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Streak Banner Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF16231A), Color(0xFF0B120D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.accentAmber.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentAmber.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.local_fire_department, color: AppTheme.accentAmber, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$streak DAY STREAK",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.accentAmber,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          "Consecutive active days logged",
                          style: TextStyle(color: AppTheme.textSecondaryDark, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryNeon.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.primaryNeon.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    "${workouts.length} TOTAL",
                    style: const TextStyle(
                      color: AppTheme.primaryNeon,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Calendar View Box
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: TableCalendar(
                firstDay: DateTime.utc(2024, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                calendarStyle: const CalendarStyle(
                  selectedDecoration: BoxDecoration(color: AppTheme.primaryNeon, shape: BoxShape.circle),
                  todayDecoration: BoxDecoration(color: AppTheme.darkBorder, shape: BoxShape.circle),
                  selectedTextStyle: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
                headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Daily Fitness Timeline Header
          Text(
            "DAILY TIMELINE - ${Formatters.formatDate(_selectedDay ?? DateTime.now())}",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.0, color: AppTheme.textSecondaryDark),
          ),
          const SizedBox(height: 16),

          if (dayWorkouts.isEmpty && dayMeasurements.isEmpty && daySupplements.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(
                child: Text("No logged activity for this date.", style: TextStyle(color: AppTheme.textSecondaryDark)),
              ),
            )
          else ...[
            ...dayWorkouts.map((w) => TimelineTileWidget(
                  time: Formatters.formatTime(w.startTime),
                  title: "Workout: ${w.name}",
                  subtitle: "${w.category} • ${Formatters.formatDuration(w.durationSeconds)} • ${Formatters.formatVolume(w.totalVolume, 'kg')}",
                  icon: Icons.fitness_center,
                  color: AppTheme.primaryNeon,
                )),
            ...dayMeasurements.map((m) => TimelineTileWidget(
                  time: Formatters.formatTime(m.date),
                  title: "Body Measurement Logged",
                  subtitle: "Weight: ${m.weight ?? '-'} kg • Waist: ${m.waist ?? '-'} cm",
                  icon: Icons.straighten,
                  color: AppTheme.secondaryNeon,
                )),
            ...daySupplements.map((s) => TimelineTileWidget(
                  time: Formatters.formatTime(s.date),
                  title: "Supplement: ${s.supplementName}",
                  subtitle: "Status: ${s.status.toUpperCase()}",
                  icon: Icons.medication,
                  color: AppTheme.accentAmber,
                )),
          ],
        ],
      ),
    );
  }
}
