import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  //Picking image from gallery
  Future<File?> pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image != null) {
      return File(image.path);
    }
    return null;
  }

  //Uploading image
  Future<String?> uploadImage(String userId, File image) async {
    try {
      Reference ref = _storage
          .ref()
          .child('profile_pictures')
          .child('$userId.jpg');
      await ref.putFile(image);
      String downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }

  //Deleting profile image
  Future<void> deleteProfileImage(String userId) async {
    try {
      await _storage.ref().child('profile_images/$userId.jpg').delete();
    } catch (e) {
      print('Delete error: $e');
    }
  }
}
