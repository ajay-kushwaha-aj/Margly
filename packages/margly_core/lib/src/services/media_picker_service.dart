import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Real device Camera & Gallery picker shared across Margly Driver & Partner apps.
abstract final class MarglyMediaPicker {
  static final ImagePicker _picker = ImagePicker();

  static Future<String?> pickFromCamera() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 75,
        maxWidth: 1600,
      );
      return file?.path;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static Future<String?> pickFromGallery() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1600,
      );
      return file?.path;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
