class Supplement {
  String id;
  String name;
  String category;
  String brand;
  double servingAmount;
  String servingUnit;
  String scoopLevel; // e.g., '1 Level Scoop', '0.5 Scoop (Half)', '1 Tablet', '1 Softgel Tablet'
  double dosageMg; // Strength / dosage in milligrams (mg), e.g. 30000 for 30g, 5000 for 5g, 1000 for 1000mg
  String frequency; // 'daily', 'workout_days', 'custom'
  String preferredTime; // 'Morning', 'Pre-Workout', 'Post-Workout', 'With Meal', 'Evening', etc.
  String notes;
  DateTime startDate;
  DateTime? endDate;
  String photoPath;

  Supplement({
    required this.id,
    required this.name,
    this.category = 'General Health',
    this.brand = '',
    required this.servingAmount,
    required this.servingUnit,
    this.scoopLevel = '',
    this.dosageMg = 1000.0,
    this.frequency = 'daily',
    this.preferredTime = 'Morning',
    this.notes = '',
    required this.startDate,
    this.endDate,
    this.photoPath = '',
  });

  String get formattedScoopLevel {
    if (scoopLevel.trim().isNotEmpty) return scoopLevel.trim();
    final amtStr = servingAmount % 1 == 0
        ? servingAmount.toInt().toString()
        : servingAmount.toStringAsFixed(1);
    final unitLower = servingUnit.toLowerCase();
    if (unitLower.contains('scoop')) {
      return '$amtStr Level Scoop${servingAmount > 1 ? 's' : ''}';
    } else if (unitLower.contains('tablet')) {
      return '$amtStr Tablet${servingAmount > 1 ? 's' : ''}';
    } else if (unitLower.contains('softgel')) {
      return '$amtStr Softgel Tablet${servingAmount > 1 ? 's' : ''}';
    } else if (unitLower.contains('capsule')) {
      return '$amtStr Capsule${servingAmount > 1 ? 's' : ''}';
    }
    return '$amtStr $servingUnit';
  }

  String get formattedMgLevel {
    final mgInt = dosageMg.round();
    final formattedMg = _formatNumberWithCommas(mgInt);
    if (dosageMg >= 1000) {
      final grams = dosageMg / 1000.0;
      final gramStr = grams % 1 == 0 ? grams.toInt().toString() : grams.toStringAsFixed(1);
      return '$formattedMg mg (${gramStr}g)';
    }
    return '$formattedMg mg';
  }

  static String _formatNumberWithCommas(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'brand': brand,
      'servingAmount': servingAmount,
      'servingUnit': servingUnit,
      'scoopLevel': scoopLevel,
      'dosageMg': dosageMg,
      'frequency': frequency,
      'preferredTime': preferredTime,
      'notes': notes,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'photoPath': photoPath,
    };
  }

  factory Supplement.fromMap(Map<dynamic, dynamic> map) {
    final name = (map['name'] ?? '').toString();
    final servingAmount = (map['servingAmount'] as num?)?.toDouble() ?? 1.0;
    final servingUnit = (map['servingUnit'] ?? 'scoop').toString();
    final rawScoopLevel = (map['scoopLevel'] ?? '').toString();
    final rawDosageMg = (map['dosageMg'] as num?)?.toDouble();

    return Supplement(
      id: map['id'] ?? '',
      name: name,
      category: map['category'] ?? inferCategory(name),
      brand: map['brand'] ?? '',
      servingAmount: servingAmount,
      servingUnit: servingUnit,
      scoopLevel: rawScoopLevel.isNotEmpty
          ? rawScoopLevel
          : _inferScoopLevel(name, servingAmount, servingUnit),
      dosageMg: rawDosageMg ?? _inferDosageMg(name, servingAmount, servingUnit),
      frequency: map['frequency'] ?? 'daily',
      preferredTime: map['preferredTime'] ?? 'Morning',
      notes: map['notes'] ?? '',
      startDate: DateTime.tryParse(map['startDate'] ?? '') ?? DateTime.now(),
      endDate: map['endDate'] != null ? DateTime.tryParse(map['endDate']) : null,
      photoPath: map['photoPath'] ?? '',
    );
  }

  static String inferCategory(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('whey') || lower.contains('protein') || lower.contains('casein') || lower.contains('gainer')) {
      return 'Protein';
    } else if (lower.contains('creatine')) {
      return 'Creatine & Strength';
    } else if (lower.contains('omega') || lower.contains('fish oil')) {
      return 'Omega & Healthy Fats';
    } else if (lower.contains('vitamin') || lower.contains('zma') || lower.contains('zinc') || lower.contains('calcium') || lower.contains('iron')) {
      return 'Vitamins & Minerals';
    } else if (lower.contains('bcaa') || lower.contains('eaa') || lower.contains('amino')) {
      return 'Amino Acids';
    } else if (lower.contains('pre-workout') || lower.contains('pre workout') || lower.contains('caffeine') || lower.contains('carnitine')) {
      return 'Pre-Workout';
    } else if (lower.contains('glucosamine') || lower.contains('collagen') || lower.contains('joint')) {
      return 'Joint Support';
    } else if (lower.contains('glutamine') || lower.contains('electrolyte')) {
      return 'Recovery';
    }
    return 'General Health';
  }

  static String _inferScoopLevel(String name, double amount, String unit) {
    final lowerUnit = unit.toLowerCase();
    final amtStr = amount % 1 == 0 ? amount.toInt().toString() : amount.toStringAsFixed(1);
    if (lowerUnit == 'g' || lowerUnit == 'gram') {
      return '1 Level Scoop (${amtStr}g)';
    } else if (lowerUnit.contains('scoop')) {
      return '$amtStr Level Scoop${amount > 1 ? 's' : ''}';
    } else if (lowerUnit.contains('softgel')) {
      return '$amtStr Softgel Tablet${amount > 1 ? 's' : ''}';
    } else if (lowerUnit.contains('tablet')) {
      return '$amtStr Tablet${amount > 1 ? 's' : ''}';
    } else if (lowerUnit.contains('capsule')) {
      return '$amtStr Tablet / Capsule${amount > 1 ? 's' : ''}';
    }
    return '$amtStr $unit';
  }

  static double _inferDosageMg(String name, double amount, String unit) {
    final lower = name.toLowerCase();
    final lowerUnit = unit.toLowerCase();
    if (lowerUnit == 'mg') return amount;
    if (lowerUnit == 'g' || lowerUnit == 'gram') return amount * 1000.0;
    if (lower.contains('whey') || lower.contains('protein') || lower.contains('casein')) return 30000.0 * amount;
    if (lower.contains('creatine')) return 5000.0 * amount;
    if (lower.contains('bcaa')) return 7000.0 * amount;
    if (lower.contains('eaa')) return 9000.0 * amount;
    if (lower.contains('pre-workout') || lower.contains('pre workout')) return 6500.0 * amount;
    if (lower.contains('glutamine')) return 5000.0 * amount;
    if (lower.contains('omega')) return 1000.0 * amount;
    if (lower.contains('multivitamin')) return 1000.0 * amount;
    if (lower.contains('vitamin c')) return 500.0 * amount;
    if (lower.contains('vitamin d')) return 125.0 * amount;
    if (lower.contains('vitamin e')) return 400.0 * amount;
    if (lower.contains('vitamin b')) return 500.0 * amount;
    return 1000.0 * amount;
  }
}
