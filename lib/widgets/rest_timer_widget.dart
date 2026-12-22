import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';

class RestTimerWidget extends StatefulWidget {
  final int initialSeconds;
  final VoidCallback onDismiss;
  final ValueChanged<int>? onTimerFinished;

  const RestTimerWidget({
    super.key,
    this.initialSeconds = 90,
    required this.onDismiss,
    this.onTimerFinished,
  });

  @override
  State<RestTimerWidget> createState() => _RestTimerWidgetState();
}

class _RestTimerWidgetState extends State<RestTimerWidget> {
  late int _totalDuration;
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = false;
  bool _isMinimized = false;
  bool _isComplete = false;

  final List<int> _presets = [30, 60, 90, 120, 180];

  @override
  void initState() {
    super.initState();
    _totalDuration = widget.initialSeconds;
    _remainingSeconds = widget.initialSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = true;
      _isComplete = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 1) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
          _isComplete = true;
        });
        _onFinished();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
    HapticFeedback.lightImpact();
  }

  void _resumeTimer() {
    if (_remainingSeconds <= 0) {
      _resetTimer(_totalDuration);
    } else {
      _startTimer();
    }
    HapticFeedback.lightImpact();
  }

  void _adjustTime(int seconds) {
    HapticFeedback.selectionClick();
    setState(() {
      _remainingSeconds = (_remainingSeconds + seconds).clamp(0, 600);
      if (_remainingSeconds > _totalDuration) {
        _totalDuration = _remainingSeconds;
      }
      if (_remainingSeconds > 0) {
        _isComplete = false;
      }
    });
  }

  void _resetTimer(int seconds) {
    HapticFeedback.mediumImpact();
    setState(() {
      _totalDuration = seconds;
      _remainingSeconds = seconds;
      _isComplete = false;
    });
    _startTimer();
  }

  void _onFinished() async {
    widget.onTimerFinished?.call(_totalDuration);
    // Haptic buzz pattern to notify lifter
    HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 250));
    HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 250));
    HapticFeedback.vibrate();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = _totalDuration > 0 ? (_remainingSeconds / _totalDuration).clamp(0.0, 1.0) : 0.0;
    final timerColor = _isComplete
        ? AppTheme.accentAmber
        : (_remainingSeconds <= 10 ? AppTheme.accentCrimson : AppTheme.primaryNeon);

    if (_isMinimized) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF141C16) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: timerColor.withValues(alpha: 0.5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: timerColor.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isComplete ? Icons.alarm_on_rounded : Icons.timer_outlined,
              size: 18,
              color: timerColor,
            ),
            const SizedBox(width: 8),
            Text(
              _isComplete ? "TIME'S UP!" : _formatTime(_remainingSeconds),
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: timerColor,
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              iconSize: 18,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(_isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded, color: timerColor),
              onPressed: _isRunning ? _pauseTimer : _resumeTimer,
            ),
            const SizedBox(width: 8),
            IconButton(
              iconSize: 18,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.open_in_full_rounded, size: 16),
              onPressed: () => setState(() => _isMinimized = false),
            ),
            const SizedBox(width: 4),
            IconButton(
              iconSize: 18,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.close_rounded, size: 16),
              onPressed: () {
                _timer?.cancel();
                widget.onDismiss();
              },
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF121B14) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: timerColor.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: timerColor.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top Bar with Minimize & Close
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 10, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: timerColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isComplete ? Icons.notifications_active_rounded : Icons.timer_rounded,
                        size: 15,
                        color: timerColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isComplete ? "REST COMPLETE! READY FOR NEXT SET" : "REST TIMER",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: timerColor,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      iconSize: 18,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      icon: const Icon(Icons.close_fullscreen_rounded, size: 16),
                      tooltip: "Minimize",
                      onPressed: () => setState(() => _isMinimized = true),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      iconSize: 18,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      tooltip: "Dismiss Timer",
                      onPressed: () {
                        _timer?.cancel();
                        widget.onDismiss();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Central Counter & Circular Progress
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Digital Time Display
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatTime(_remainingSeconds),
                      style: GoogleFonts.outfit(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        color: timerColor,
                      ),
                    ),
                    Text(
                      _isComplete
                          ? "Great work! Log your next reps"
                          : (_isRunning ? "Resting between sets..." : "Timer paused"),
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),

                // Controls: -15s, Play/Pause, +30s
                Row(
                  children: [
                    _buildAdjustButton("-15s", () => _adjustTime(-15)),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _isRunning ? _pauseTimer : _resumeTimer,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: timerColor,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: timerColor.withValues(alpha: 0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: Colors.black,
                          size: 26,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildAdjustButton("+30s", () => _adjustTime(30)),
                  ],
                ),
              ],
            ),
          ),

          // Progress bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: timerColor.withValues(alpha: 0.15),
                color: timerColor,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Presets selector chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: _presets.map((preset) {
                final isCurrentPreset = _totalDuration == preset;
                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: InkWell(
                    onTap: () => _resetTimer(preset),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isCurrentPreset
                            ? timerColor.withValues(alpha: 0.2)
                            : (isDark ? const Color(0xFF1B261E) : const Color(0xFFF0F4F1)),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isCurrentPreset ? timerColor : Colors.transparent,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        "${preset}s",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isCurrentPreset ? FontWeight.bold : FontWeight.w500,
                          color: isCurrentPreset
                              ? timerColor
                              : (isDark ? Colors.white70 : Colors.black87),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdjustButton(String label, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1B261E) : const Color(0xFFE8EFEA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isDark ? const Color(0xFF2B3D30) : const Color(0xFFCFDDCF)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white70 : Colors.black87,
          ),
        ),
      ),
    );
  }
}
