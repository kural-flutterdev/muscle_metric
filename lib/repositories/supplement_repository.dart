import '../services/hive_service.dart';
import '../models/supplement.dart';
import '../models/supplement_log.dart';

class SupplementRepository {
  final HiveService _hiveService = HiveService();

  static const String _userChosenMigrationKey = 'supplements_user_chosen_v1';

  List<Supplement> getAllSupplements() {
    try {
      final alreadyMigrated = _hiveService.preferencesBox.get(_userChosenMigrationKey, defaultValue: false) == true;
      if (!alreadyMigrated) {
        // Clear all previous auto-seeded defaults so only user-chosen supplements appear
        final autoSeededIds = [
          '01_whey_protein',
          '02_creatine',
          '03_multivitamin',
          '04_vitamin_tablet',
          '05_omega3_tablet',
          '06_pre_workout',
          '07_bcaa',
          'supp_whey_protein',
          'supp_creatine',
          'supp_multivitamin_tab',
          'supp_vitamin_c_tab',
          'supp_vitamin_d3_tab',
          'supp_vitamin_b_complex_tab',
          'supp_vitamin_e_tab',
          'supp_omega3_tab',
          'supp_bcaa_powder',
          'supp_eaa_powder',
          'supp_pre_workout',
          'supp_glutamine',
          'supp_zma_tab',
          'supp_calcium_tab',
          'supp_electrolytes',
          'supp_ashwagandha_tab',
          'supp_glucosamine_tab',
          'supp_casein_protein',
          'supp_l_carnitine_tab',
          'supp_collagen_peptides',
        ];
        for (final id in autoSeededIds) {
          _hiveService.supplementsBox.delete(id);
        }
        _hiveService.preferencesBox.put(_userChosenMigrationKey, true);
      }

      final Map<dynamic, dynamic> rawMap = _hiveService.supplementsBox.toMap();
      final List<Supplement> list = [];
      rawMap.forEach((key, val) {
        if (val is Map) {
          list.add(Supplement.fromMap(val));
        }
      });
      list.sort((a, b) => a.id.compareTo(b.id));
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<void> seedDefaultSupplements() async {
    final defaults = getCatalogSupplements();
    for (final supp in defaults) {
      await _hiveService.supplementsBox.put(supp.id, supp.toMap());
    }
    await _hiveService.preferencesBox.put(_userChosenMigrationKey, true);
  }

  List<Supplement> getCatalogSupplements() {
    final now = DateTime.now();
    return [
      Supplement(
        id: 'catalog_whey_protein',
        name: 'Whey Protein',
        category: 'Protein',
        servingAmount: 1.0,
        servingUnit: 'scoop',
        scoopLevel: '1 Scoop',
        dosageMg: 30000.0,
        preferredTime: 'Post-Workout',
        startDate: now,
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
        startDate: now,
      ),
      Supplement(
        id: 'catalog_multivitamin',
        name: 'Multivitamin Tablet',
        category: 'Vitamins & Minerals',
        servingAmount: 1.0,
        servingUnit: 'tablet',
        scoopLevel: '1 Tablet',
        dosageMg: 1000.0,
        preferredTime: 'Morning',
        startDate: now,
      ),
      Supplement(
        id: 'catalog_vitamin_c_d3',
        name: 'Vitamin C / D3 Tablet',
        category: 'Vitamins & Minerals',
        servingAmount: 1.0,
        servingUnit: 'tablet',
        scoopLevel: '1 Tablet',
        dosageMg: 500.0,
        preferredTime: 'Morning',
        startDate: now,
      ),
      Supplement(
        id: 'catalog_omega3',
        name: 'Omega-3 Tablet',
        category: 'Omega & Healthy Fats',
        servingAmount: 1.0,
        servingUnit: 'tablet',
        scoopLevel: '1 Tablet',
        dosageMg: 1000.0,
        preferredTime: 'With Meal',
        startDate: now,
      ),
      Supplement(
        id: 'catalog_pre_workout',
        name: 'Pre-Workout',
        category: 'Pre-Workout',
        servingAmount: 1.0,
        servingUnit: 'scoop',
        scoopLevel: '1 Scoop',
        dosageMg: 6500.0,
        preferredTime: 'Pre-Workout',
        startDate: now,
      ),
      Supplement(
        id: 'catalog_bcaa',
        name: 'BCAA Powder',
        category: 'Amino Acids',
        servingAmount: 1.0,
        servingUnit: 'scoop',
        scoopLevel: '1 Scoop',
        dosageMg: 7000.0,
        preferredTime: 'Intra-Workout',
        startDate: now,
      ),
      Supplement(
        id: 'catalog_glutamine',
        name: 'Glutamine Powder',
        category: 'Recovery',
        servingAmount: 1.0,
        servingUnit: 'scoop',
        scoopLevel: '1 Scoop',
        dosageMg: 5000.0,
        preferredTime: 'Post-Workout',
        startDate: now,
      ),
      Supplement(
        id: 'catalog_ashwagandha',
        name: 'Ashwagandha Tablet',
        category: 'General Health',
        servingAmount: 1.0,
        servingUnit: 'tablet',
        scoopLevel: '1 Tablet',
        dosageMg: 500.0,
        preferredTime: 'Evening',
        startDate: now,
      ),
      Supplement(
        id: 'catalog_electrolytes',
        name: 'Electrolytes Powder',
        category: 'Recovery',
        servingAmount: 1.0,
        servingUnit: 'scoop',
        scoopLevel: '1 Scoop',
        dosageMg: 1000.0,
        preferredTime: 'Intra-Workout',
        startDate: now,
      ),
      Supplement(
        id: 'catalog_collagen',
        name: 'Collagen Peptides',
        category: 'Joint Support',
        servingAmount: 1.0,
        servingUnit: 'scoop',
        scoopLevel: '1 Scoop',
        dosageMg: 10000.0,
        preferredTime: 'Morning',
        startDate: now,
      ),
      Supplement(
        id: 'catalog_zma',
        name: 'ZMA Tablet',
        category: 'Vitamins & Minerals',
        servingAmount: 1.0,
        servingUnit: 'tablet',
        scoopLevel: '1 Tablet',
        dosageMg: 500.0,
        preferredTime: 'Night',
        startDate: now,
      ),
    ];
  }

  List<Supplement> getDefaultBasicSupplements() => getCatalogSupplements();

  Future<void> saveSupplement(Supplement supplement) async {
    await _hiveService.supplementsBox.put(supplement.id, supplement.toMap());
  }

  Future<void> deleteSupplement(String id) async {
    await _hiveService.supplementsBox.delete(id);
  }

  // Logs
  List<SupplementLog> getAllLogs() {
    final Map<dynamic, dynamic> rawMap = _hiveService.supplementLogsBox.toMap();
    final List<SupplementLog> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(SupplementLog.fromMap(val));
      }
    });
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> saveLog(SupplementLog log) async {
    await _hiveService.supplementLogsBox.put(log.id, log.toMap());
  }

  Future<void> updateLogStatus(String supplementId, DateTime date, String status) async {
    final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    final logId = "${supplementId}_$dateStr";

    final existing = _hiveService.supplementLogsBox.get(logId);
    String name = 'Supplement';
    if (existing != null && existing is Map) {
      name = existing['supplementName'] ?? 'Supplement';
    } else {
      final suppMap = _hiveService.supplementsBox.get(supplementId);
      if (suppMap != null && suppMap is Map) {
        name = suppMap['name'] ?? 'Supplement';
      }
    }

    final log = SupplementLog(
      id: logId,
      supplementId: supplementId,
      supplementName: name,
      date: date,
      status: status,
      takenTime: status == 'taken' ? DateTime.now() : null,
    );

    await saveLog(log);
  }
}
