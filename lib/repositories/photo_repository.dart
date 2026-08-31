import '../services/hive_service.dart';
import '../models/progress_photo.dart';

class PhotoRepository {
  final HiveService _hiveService = HiveService();

  List<ProgressPhoto> getAllPhotos() {
    final Map<dynamic, dynamic> rawMap = _hiveService.photosBox.toMap();
    final List<ProgressPhoto> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(ProgressPhoto.fromMap(val));
      }
    });
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> savePhoto(ProgressPhoto photo) async {
    await _hiveService.photosBox.put(photo.id, photo.toMap());
  }

  Future<void> deletePhoto(String id) async {
    await _hiveService.photosBox.delete(id);
  }
}
