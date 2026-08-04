import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class ImagePickerService {
  static final ImagePickerService instance = ImagePickerService._internal();
  factory ImagePickerService() => instance;
  ImagePickerService._internal();

  final ImagePicker _picker = ImagePicker();

  Future<String?> pickAndSaveImage(ImageSource source, {String subdirectory = 'contact_images'}) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image == null) return null;

      final appDocDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(appDocDir.path, subdirectory));
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final originalName = p.basename(image.path);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_$originalName';
      final savedPath = p.join(imagesDir.path, fileName);

      await image.saveTo(savedPath);
      return savedPath;
    } catch (e) {
      print('Error picking/saving image: $e');
      return null;
    }
  }

  Future<String?> saveImageToDeviceGallery(String imagePath) async {
    try {
      final status = await Permission.photos.request();
      if (!status.isGranted) {
        return null;
      }

      final file = File(imagePath);
      if (!await file.exists()) return null;

      final downloadsDir = await getDownloadsDirectory();
      if (downloadsDir == null) {
        final appDocDir = await getApplicationDocumentsDirectory();
        final savedDir = Directory(p.join(appDocDir.path, 'saved_images'));
        if (!await savedDir.exists()) {
          await savedDir.create(recursive: true);
        }
        final fileName = 'cash_notes_${DateTime.now().millisecondsSinceEpoch}_${p.basename(imagePath)}';
        final savedPath = p.join(savedDir.path, fileName);
        await file.copy(savedPath);
        return savedPath;
      }

      final fileName = 'cash_notes_${DateTime.now().millisecondsSinceEpoch}_${p.basename(imagePath)}';
      final savedPath = p.join(downloadsDir.path, fileName);
      await file.copy(savedPath);
      return savedPath;
    } on PlatformException catch (e) {
      print('Error saving image to gallery: $e');
      return null;
    } catch (e) {
      print('Error saving image to gallery: $e');
      return null;
    }
  }

  Future<bool> deleteImageFile(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return false;
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
      return true;
    } catch (e) {
      print('Error deleting image file: $e');
      return false;
    }
  }

  bool isLocalImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return false;
    return !imagePath.startsWith('http://') && !imagePath.startsWith('https://');
  }
}
