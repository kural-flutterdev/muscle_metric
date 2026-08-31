import 'package:intl/intl.dart';

class Formatters {
  static final DateFormat _dateFormat = DateFormat('MMM dd, yyyy');
  static final DateFormat _shortDateFormat = DateFormat('MMM dd');
  static final DateFormat _timeFormat = DateFormat('hh:mm a');
  static final DateFormat _dayOfWeekFormat = DateFormat('EEE');

  static String formatDate(DateTime date) => _dateFormat.format(date);
  static String formatShortDate(DateTime date) => _shortDateFormat.format(date);
  static String formatTime(DateTime date) => _timeFormat.format(date);
  static String formatDayOfWeek(DateTime date) => _dayOfWeekFormat.format(date);

  static String formatWeight(double weight, String unit) {
    return '${weight.toStringAsFixed(1)} $unit';
  }

  static String formatLength(double length, String unit) {
    return '${length.toStringAsFixed(1)} $unit';
  }

  static String formatVolume(double volume, String unit) {
    if (volume >= 10000) {
      return '${(volume / 1000).toStringAsFixed(1)}k $unit';
    }
    return '${volume.toStringAsFixed(0)} $unit';
  }

  static String formatDuration(int totalSeconds) {
    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    }
    return '${seconds}s';
  }

  static double kgToLbs(double kg) => kg * 2.20462;
  static double lbsToKg(double lbs) => lbs / 2.20462;

  static double cmToInches(double cm) => cm / 2.54;
  static double inchesToCm(double inches) => inches * 2.54;

  static double calculatePercentChange(double oldValue, double newValue) {
    if (oldValue == 0) return 0.0;
    return ((newValue - oldValue) / oldValue) * 100;
  }

  static String formatDiff(double diff, String unit, {bool isWeight = false}) {
    final String sign = diff > 0 ? '+' : '';
    return '$sign${diff.toStringAsFixed(1)} $unit';
  }
}
