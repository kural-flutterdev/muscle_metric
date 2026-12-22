import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:muscle_metric/models/supplement.dart';
import 'package:muscle_metric/models/supplement_log.dart';
import 'package:muscle_metric/providers/supplement_provider.dart';
import 'package:muscle_metric/services/hive_service.dart';
import 'package:muscle_metric/views/supplements/supplement_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_supp_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall methodCall) async {
        return tempDir.path;
      },
    );
    await HiveService().init();
  });

  setUp(() async {
    await HiveService().clearSupplements();
    await HiveService().preferencesBox.clear();
  });

  group('Supplement Model Tests', () {
    test('inferCategory correctly categorizes names', () {
      expect(Supplement.inferCategory('Gold Standard Whey Protein'), equals('Protein'));
      expect(Supplement.inferCategory('Creatine Monohydrate'), equals('Creatine & Strength'));
      expect(Supplement.inferCategory('Daily Multivitamin Tablet'), equals('Vitamins & Minerals'));
      expect(Supplement.inferCategory('Omega-3 Fish Oil'), equals('Omega & Healthy Fats'));
      expect(Supplement.inferCategory('Pre-Workout Extreme'), equals('Pre-Workout'));
      expect(Supplement.inferCategory('BCAA Energy'), equals('Amino Acids'));
      expect(Supplement.inferCategory('Collagen Peptides'), equals('Joint Support'));
      expect(Supplement.inferCategory('Ashwagandha Root Extract'), equals('General Health'));
    });

    test('formattedScoopLevel and formattedMgLevel produce clean labels', () {
      final supp = Supplement(
        id: 'test_1',
        name: 'Whey Protein',
        servingAmount: 1.0,
        servingUnit: 'scoop',
        scoopLevel: '1 Scoop',
        dosageMg: 30000.0,
        preferredTime: 'Post-Workout',
        startDate: DateTime.now(),
      );

      expect(supp.formattedScoopLevel, equals('1 Scoop'));
      expect(supp.formattedMgLevel, equals('30,000 mg (30g)'));
    });
  });

  group('SupplementProvider & User Choice Tests', () {
    test('Does not auto-seed unpicked supplements into daily stack on startup', () {
      final provider = SupplementProvider();
      expect(provider.supplements, isEmpty);
      expect(provider.catalogPresets, isNotEmpty);
    });

    test('User can choose a preset supplement and toggle it on and off', () async {
      final provider = SupplementProvider();
      final wheyPreset = provider.catalogPresets.firstWhere((p) => p.name.contains('Whey'));

      expect(provider.isSupplementChosen(wheyPreset), isFalse);

      // Choose Whey Protein
      await provider.toggleCatalogSupplement(wheyPreset);
      expect(provider.supplements.length, equals(1));
      expect(provider.supplements.first.name, equals(wheyPreset.name));
      expect(provider.isSupplementChosen(wheyPreset), isTrue);

      // Unpick Whey Protein
      await provider.toggleCatalogSupplement(wheyPreset);
      expect(provider.supplements, isEmpty);
      expect(provider.isSupplementChosen(wheyPreset), isFalse);
    });

    test('User can add and delete a custom supplement', () async {
      final provider = SupplementProvider();
      final custom = Supplement(
        id: 'custom_zinc_123',
        name: 'Zinc Glycinate',
        category: 'Vitamins & Minerals',
        servingAmount: 1.0,
        servingUnit: 'tablet',
        scoopLevel: '1 Tablet',
        dosageMg: 50.0,
        preferredTime: 'Night',
        startDate: DateTime.now(),
      );

      await provider.saveSupplement(custom);
      expect(provider.supplements.length, equals(1));
      expect(provider.supplements.first.name, equals('Zinc Glycinate'));

      await provider.deleteSupplement(custom.id);
      expect(provider.supplements, isEmpty);
    });

    test('Adherence percentage only calculates based on user-chosen supplements', () async {
      final provider = SupplementProvider();
      final today = DateTime.now();

      // No supplements chosen -> 0%
      expect(provider.getTodayCompletionPercentage(), equals(0.0));

      final whey = provider.catalogPresets.firstWhere((p) => p.name.contains('Whey'));
      final creatine = provider.catalogPresets.firstWhere((p) => p.name.contains('Creatine'));

      await provider.toggleCatalogSupplement(whey);
      await provider.toggleCatalogSupplement(creatine);
      expect(provider.supplements.length, equals(2));

      // 0 taken -> 0%
      expect(provider.getTodayCompletionPercentage(), equals(0.0));

      // Mark Whey as taken
      await provider.toggleLogStatus(whey.id, today, 'pending');
      expect(provider.getTodayCompletionPercentage(), equals(50.0));

      // Mark Creatine as taken
      await provider.toggleLogStatus(creatine.id, today, 'pending');
      expect(provider.getTodayCompletionPercentage(), equals(100.0));
    });
  });

  group('SupplementScreen Widget Tests', () {
    testWidgets('Shows empty state when no supplements are chosen, no unpicked items in daily stack', (tester) async {
      final provider = FakeSupplementProvider(supplements: []);

      await tester.pumpWidget(
        ChangeNotifierProvider<SupplementProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: SupplementScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Supplements in Daily Stack'), findsOneWidget);
      expect(find.text('CHOOSE MY SUPPLEMENTS'), findsOneWidget);
      expect(find.text('+ ADD CUSTOM SUPPLEMENT'), findsOneWidget);
      // Unpicked presets should NOT be present in daily stack list
      expect(find.text('DAILY STACK'), findsNothing);
    });

    testWidgets('Shows only chosen supplement in daily stack', (tester) async {
      final chosenSupplement = Supplement(
        id: 'catalog_whey_protein',
        name: 'Whey Protein',
        category: 'Protein',
        servingAmount: 1.0,
        servingUnit: 'scoop',
        scoopLevel: '1 Scoop',
        dosageMg: 30000.0,
        preferredTime: 'Post-Workout',
        startDate: DateTime(2026, 1, 1),
      );

      final provider = FakeSupplementProvider(supplements: [chosenSupplement]);

      await tester.pumpWidget(
        ChangeNotifierProvider<SupplementProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: SupplementScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DAILY STACK'), findsOneWidget);
      expect(find.text('Manage Stack'), findsOneWidget);
      expect(find.text('Whey Protein'), findsOneWidget);
      // Unchosen presets must NOT be in the main stack list
      expect(find.text('Creatine'), findsNothing);
      expect(find.text('Pre-Workout'), findsNothing);
      expect(find.text('BCAA Powder'), findsNothing);
    });
  });
}

class FakeSupplementProvider extends ChangeNotifier implements SupplementProvider {
  final List<Supplement> _supplements;
  final List<SupplementLog> _logs;

  FakeSupplementProvider({List<Supplement>? supplements, List<SupplementLog>? logs})
      : _supplements = supplements ?? [],
        _logs = logs ?? [];

  @override
  List<Supplement> get supplements => _supplements;

  @override
  List<SupplementLog> get logs => _logs;

  @override
  List<Supplement> get catalogPresets => [
        Supplement(
          id: 'catalog_whey_protein',
          name: 'Whey Protein',
          category: 'Protein',
          servingAmount: 1.0,
          servingUnit: 'scoop',
          scoopLevel: '1 Scoop',
          dosageMg: 30000.0,
          preferredTime: 'Post-Workout',
          startDate: DateTime(2026, 1, 1),
        ),
        Supplement(
          id: 'catalog_creatine',
          name: 'Creatine',
          category: 'Creatine & Strength',
          servingAmount: 1.0,
          servingUnit: 'scoop',
          scoopLevel: '1 Scoop',
          dosageMg: 5000.0,
          preferredTime: 'Post-Workout',
          startDate: DateTime(2026, 1, 1),
        ),
      ];

  @override
  List<Supplement> get basicSupplementPresets => catalogPresets;

  @override
  bool isSupplementChosen(Supplement preset) {
    return _supplements.any((s) => s.id == preset.id || s.name.trim().toLowerCase() == preset.name.trim().toLowerCase());
  }

  @override
  Future<void> toggleCatalogSupplement(Supplement preset) async {
    final idx = _supplements.indexWhere((s) => s.id == preset.id || s.name.trim().toLowerCase() == preset.name.trim().toLowerCase());
    if (idx != -1) {
      _supplements.removeAt(idx);
    } else {
      _supplements.add(preset);
    }
    notifyListeners();
  }

  @override
  Future<void> saveSupplement(Supplement supplement) async {
    final idx = _supplements.indexWhere((s) => s.id == supplement.id);
    if (idx != -1) {
      _supplements[idx] = supplement;
    } else {
      _supplements.add(supplement);
    }
    notifyListeners();
  }

  @override
  Future<void> deleteSupplement(String id) async {
    _supplements.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  @override
  Future<void> loadAllBasicSupplements() async {}

  @override
  void loadData() {}

  @override
  String getLogStatusForSupplement(String supplementId, DateTime date) {
    return 'pending';
  }

  @override
  double getTodayCompletionPercentage() {
    if (_supplements.isEmpty) return 0.0;
    return 0.0;
  }

  @override
  Future<void> toggleLogStatus(String supplementId, DateTime date, String currentStatus) async {}
}
