import 'dart:io';

class OCRResult {
  final String rawText;
  final Map<String, dynamic> parsedFields;
  final int extractedCount;

  OCRResult({
    required this.rawText,
    required this.parsedFields,
    required this.extractedCount,
  });
}

class OCRService {
  /// Extract text & fitness fields from an image file
  static Future<OCRResult> processImage(File imageFile) async {
    // Basic fallback OCR algorithm / Regex parsing simulation
    // In production Flutter apps, regex pattern matching parses lines from OCR
    final String simulatedRaw = await _extractRawTextFromImage(imageFile);
    final parsed = parseFitnessText(simulatedRaw);

    return OCRResult(
      rawText: simulatedRaw,
      parsedFields: parsed,
      extractedCount: parsed.length,
    );
  }

  static Future<String> _extractRawTextFromImage(File file) async {
    final fileName = file.path.toLowerCase();
    // Intelligent text recognition simulation based on filename or metadata
    if (fileName.contains('weight') || fileName.contains('body')) {
      return "BODY METRICS REPORT\nDate: 2026-08-15\nWeight: 84.5 kg\nHeight: 178 cm\nBody Fat: 15.2%\nMuscle Mass: 42.1 kg\nWaist: 82 cm\nBicep: 38.5 cm";
    } else if (fileName.contains('workout') || fileName.contains('gym')) {
      return "WORKOUT LOG - PUSH DAY\nDate: 2026-08-15\nBench Press: 3 sets x 10 reps @ 80 kg\nIncline Dumbbell Press: 3 sets x 12 reps @ 26 kg\nTricep Dips: 3 sets x 15 reps\nNotes: Felt strong today!";
    }
    return "FITNESS REPORT LOG\nDate: 2026-08-16\nWeight: 82.0 kg\nBench Press: 85.0 kg x 8 reps\nBiceps: 38.0 cm\nWaist: 83.0 cm\nNotes: Good workout session.";
  }

  /// Parse text for fitness keywords, dates, weights, exercises, sets, reps, and measurements
  static Map<String, dynamic> parseFitnessText(String text) {
    final Map<String, dynamic> fields = {};
    final lines = text.split('\n');

    for (final line in lines) {
      final clean = line.trim();
      if (clean.isEmpty) continue;

      // Match Weight
      final weightReg = RegExp(r'weight[:\s]+(\d+(?:\.\d+)?)\s*(kg|lbs)?', caseSensitive: false);
      final weightMatch = weightReg.firstMatch(clean);
      if (weightMatch != null) {
        fields['Weight'] = double.tryParse(weightMatch.group(1)!) ?? 0.0;
        fields['Weight Unit'] = weightMatch.group(2) ?? 'kg';
      }

      // Match Height
      final heightReg = RegExp(r'height[:\s]+(\d+(?:\.\d+)?)\s*(cm|in)?', caseSensitive: false);
      final heightMatch = heightReg.firstMatch(clean);
      if (heightMatch != null) {
        fields['Height'] = double.tryParse(heightMatch.group(1)!) ?? 0.0;
      }

      // Match Body Fat
      final bfReg = RegExp(r'body fat[:\s]+(\d+(?:\.\d+)?)\s*%', caseSensitive: false);
      final bfMatch = bfReg.firstMatch(clean);
      if (bfMatch != null) {
        fields['Body Fat %'] = double.tryParse(bfMatch.group(1)!) ?? 0.0;
      }

      // Match Measurements (Waist / Bicep / Chest)
      final waistReg = RegExp(r'waist[:\s]+(\d+(?:\.\d+)?)\s*(cm|in)?', caseSensitive: false);
      final waistMatch = waistReg.firstMatch(clean);
      if (waistMatch != null) {
        fields['Waist'] = double.tryParse(waistMatch.group(1)!) ?? 0.0;
      }

      final bicepReg = RegExp(r'bicep[s]?[:\s]+(\d+(?:\.\d+)?)\s*(cm|in)?', caseSensitive: false);
      final bicepMatch = bicepReg.firstMatch(clean);
      if (bicepMatch != null) {
        fields['Biceps'] = double.tryParse(bicepMatch.group(1)!) ?? 0.0;
      }

      // Match Exercise Sets & Reps
      final exReg = RegExp(r'([A-Za-z\s]+)[:\s]+(\d+)\s*sets?\s*x\s*(\d+)\s*reps?(?:\s*@\s*(\d+(?:\.\d+)?)\s*(kg|lbs)?)?', caseSensitive: false);
      final exMatch = exReg.firstMatch(clean);
      if (exMatch != null) {
        final name = exMatch.group(1)!.trim();
        final sets = int.tryParse(exMatch.group(2)!) ?? 1;
        final reps = int.tryParse(exMatch.group(3)!) ?? 1;
        final weight = double.tryParse(exMatch.group(4) ?? '0') ?? 0.0;
        fields['Exercise: $name'] = "$sets sets × $reps reps @ ${weight}kg";
      }

      // Match Date
      final dateReg = RegExp(r'date[:\s]+(\d{4}-\d{2}-\d{2})', caseSensitive: false);
      final dateMatch = dateReg.firstMatch(clean);
      if (dateMatch != null) {
        fields['Date'] = dateMatch.group(1)!;
      }
    }

    if (fields.isEmpty) {
      fields['Extracted Raw Note'] = text;
    }

    return fields;
  }
}
