import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';

class PlateCalculatorDialog extends StatefulWidget {
  final double initialWeight;
  final String unit; // 'kg' or 'lbs'
  final ValueChanged<double>? onApplyWeight;

  const PlateCalculatorDialog({
    super.key,
    this.initialWeight = 60.0,
    this.unit = 'kg',
    this.onApplyWeight,
  });

  @override
  State<PlateCalculatorDialog> createState() => _PlateCalculatorDialogState();
}

class _PlateCalculatorDialogState extends State<PlateCalculatorDialog> {
  late double _targetWeight;
  late double _barWeight;
  late String _unit;

  // Available Olympic plates (weight -> color & height scale)
  final List<double> _kgPlates = [25.0, 20.0, 15.0, 10.0, 5.0, 2.5, 1.25];
  final List<double> _lbsPlates = [45.0, 35.0, 25.0, 10.0, 5.0, 2.5];

  @override
  void initState() {
    super.initState();
    _unit = widget.unit.toLowerCase();
    _targetWeight = widget.initialWeight > 0 ? widget.initialWeight : (_unit == 'lbs' ? 135.0 : 60.0);
    _barWeight = _unit == 'lbs' ? 45.0 : 20.0;
  }

  Color _getPlateColor(double weight, String unit) {
    if (unit == 'kg') {
      if (weight >= 25) return const Color(0xFFEF4444); // Red
      if (weight >= 20) return const Color(0xFF3B82F6); // Blue
      if (weight >= 15) return const Color(0xFFEAB308); // Yellow
      if (weight >= 10) return const Color(0xFF22C55E); // Green
      if (weight >= 5) return const Color(0xFFF3F4F6); // White
      if (weight >= 2.5) return const Color(0xFF374151); // Dark Gray
      return const Color(0xFF9CA3AF); // Silver
    } else {
      if (weight >= 45) return const Color(0xFF3B82F6); // Blue
      if (weight >= 35) return const Color(0xFFEAB308); // Yellow
      if (weight >= 25) return const Color(0xFF22C55E); // Green
      if (weight >= 10) return const Color(0xFFF3F4F6); // White
      if (weight >= 5) return const Color(0xFFEF4444); // Red
      return const Color(0xFF374151); // Dark Gray
    }
  }

  double _getPlateHeight(double weight, String unit) {
    if (unit == 'kg') {
      if (weight >= 20) return 68.0;
      if (weight >= 15) return 60.0;
      if (weight >= 10) return 52.0;
      if (weight >= 5) return 44.0;
      if (weight >= 2.5) return 38.0;
      return 32.0;
    } else {
      if (weight >= 45) return 68.0;
      if (weight >= 35) return 60.0;
      if (weight >= 25) return 52.0;
      if (weight >= 10) return 44.0;
      if (weight >= 5) return 38.0;
      return 32.0;
    }
  }

  Map<double, int> _calculatePlatesPerSide() {
    double neededWeightPerSide = (_targetWeight - _barWeight) / 2.0;
    if (neededWeightPerSide <= 0) return {};

    final availablePlates = _unit == 'lbs' ? _lbsPlates : _kgPlates;
    final Map<double, int> plateCounts = {};

    for (final plate in availablePlates) {
      if (neededWeightPerSide >= plate) {
        int count = (neededWeightPerSide / plate).floor();
        plateCounts[plate] = count;
        neededWeightPerSide -= count * plate;
      }
    }

    return plateCounts;
  }

  void _adjustWeight(double amount) {
    HapticFeedback.selectionClick();
    setState(() {
      _targetWeight = (_targetWeight + amount).clamp(_barWeight, 500.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final platesPerSide = _calculatePlatesPerSide();
    final weightPerSide = (_targetWeight - _barWeight) / 2.0;

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF131C15) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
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
                        child: const Icon(Icons.calculate_rounded, color: AppTheme.primaryNeon, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "Barbell Plate Calculator",
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Bar & Target Weight Selector Bar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF17241A) : const Color(0xFFF1F6F2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryNeon.withValues(alpha: 0.2)),
                ),
                child: Column(
                  children: [
                    Text(
                      "${_targetWeight % 1 == 0 ? _targetWeight.toInt() : _targetWeight.toStringAsFixed(1)} $_unit",
                      style: GoogleFonts.outfit(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primaryNeon,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      "Target Barbell Weight (${weightPerSide > 0 ? '${weightPerSide.toStringAsFixed(1)} $_unit per side' : 'Bar only'})",
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondaryDark),
                    ),
                    const SizedBox(height: 12),

                    // Quick adjustment steppers
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _stepperBtn("-10", () => _adjustWeight(-10)),
                        const SizedBox(width: 6),
                        _stepperBtn("-2.5", () => _adjustWeight(-2.5)),
                        const SizedBox(width: 6),
                        _stepperBtn("+2.5", () => _adjustWeight(2.5)),
                        const SizedBox(width: 6),
                        _stepperBtn("+10", () => _adjustWeight(10)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Barbell Options (Bar Weight Selection)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "BAR WEIGHT:",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8, color: AppTheme.textSecondaryDark),
                  ),
                  Wrap(
                    spacing: 6,
                    children: (_unit == 'lbs' ? [45.0, 35.0, 15.0] : [20.0, 15.0, 10.0]).map((bWeight) {
                      final isSelected = _barWeight == bWeight;
                      return ChoiceChip(
                        label: Text("${bWeight.toInt()} $_unit"),
                        selected: isSelected,
                        onSelected: (val) {
                          if (val) {
                            setState(() {
                              _barWeight = bWeight;
                              if (_targetWeight < _barWeight) {
                                _targetWeight = _barWeight;
                              }
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Barbell Sleeve Graphic Preview
              Container(
                height: 100,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0C120D) : const Color(0xFFE8EFEA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                ),
                child: Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Collar / Inner Bar
                        Container(
                          width: 16,
                          height: 76,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4B5563),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        // Bar Sleeve Axis
                        Container(
                          width: 14,
                          height: 28,
                          color: const Color(0xFF9CA3AF),
                        ),

                        // Render plates on sleeve
                        if (platesPerSide.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              "No plates needed (Empty bar)",
                              style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryDark),
                            ),
                          )
                        else
                          ...platesPerSide.entries.expand((entry) {
                            final plateWeight = entry.key;
                            final count = entry.value;
                            final color = _getPlateColor(plateWeight, _unit);
                            final height = _getPlateHeight(plateWeight, _unit);

                            return List.generate(count, (idx) {
                              return Container(
                                margin: const EdgeInsets.only(right: 3),
                                width: 14,
                                height: height,
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(3),
                                  border: Border.all(color: Colors.black45, width: 1),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.2),
                                      blurRadius: 2,
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: RotatedBox(
                                  quarterTurns: 3,
                                  child: Text(
                                    "${plateWeight % 1 == 0 ? plateWeight.toInt() : plateWeight}",
                                    style: TextStyle(
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                      color: color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white,
                                    ),
                                  ),
                                ),
                              );
                            });
                          }),

                        // Bar End Sleeve
                        Container(
                          width: 20,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: Color(0xFF6B7280),
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(4),
                              bottomRight: Radius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Plate Breakdown Breakdown List
              if (platesPerSide.isNotEmpty) ...[
                const Text(
                  "EACH SIDE NEEDS:",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8, color: AppTheme.textSecondaryDark),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: platesPerSide.entries.map((e) {
                    final color = _getPlateColor(e.key, _unit);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: color.withValues(alpha: 0.6)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "${e.value} × ${e.key % 1 == 0 ? e.key.toInt() : e.key} $_unit",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text("CLOSE"),
                    ),
                  ),
                  if (widget.onApplyWeight != null) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryNeon,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          widget.onApplyWeight!(_targetWeight);
                          Navigator.pop(context);
                        },
                        child: const Text("APPLY TO SET", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepperBtn(String label, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF223527) : const Color(0xFFD6E4D9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.primaryNeon : const Color(0xFF16A34A),
          ),
        ),
      ),
    );
  }
}
