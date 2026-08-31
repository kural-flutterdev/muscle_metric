import 'package:flutter/material.dart';
import '../repositories/photo_repository.dart';
import '../models/progress_photo.dart';

class PhotoProvider extends ChangeNotifier {
  final PhotoRepository _repository = PhotoRepository();

  List<ProgressPhoto> _photos = [];
  List<ProgressPhoto> get photos => _photos;

  PhotoProvider() {
    loadPhotos();
  }

  void loadPhotos() {
    _photos = _repository.getAllPhotos();
    notifyListeners();
  }

  Future<void> savePhoto(ProgressPhoto photo) async {
    await _repository.savePhoto(photo);
    loadPhotos();
  }

  Future<void> deletePhoto(String id) async {
    await _repository.deletePhoto(id);
    loadPhotos();
  }
}
