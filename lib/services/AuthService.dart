import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qart_app/models/UserModel.dart';
import 'package:qart_app/services/ImageService.dart';

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final ImageService _imageService = ImageService();

  //Registering User
  Future<UserModel?> signup({
    required String fName,
    required String lName,
    required String address,
    required String email,
    required String password,
    required String phone,
    File? profilePicture,
  }) async {
    try {
      final UserCredential userCredential = await auth
          .createUserWithEmailAndPassword(email: email, password: password);
      String uid = userCredential.user!.uid;
      String profileImageUrl = '';
      if (profilePicture != null) {
        profileImageUrl =
            await _imageService.uploadImage(uid, profilePicture) ?? '';
      }

      final UserModel user = UserModel(
        uid: uid,
        fName: fName,
        lName: lName,
        email: email,
        phone: phone,
        address: address,
        profilePicture: profileImageUrl,
      );

      await _db.collection('users').doc(uid).set(user.toMap());
      return user;
    } on FirebaseAuthException {
      rethrow;
    } on FirebaseException {
      rethrow;
    } catch (e) {
      print('Registration error: $e');
      rethrow;
    }
  }
}
