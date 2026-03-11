import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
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

  //Signin User
  Future<Object> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      return e.code;
    } catch (e) {
      print("Error while signing in $e");
      rethrow;
    }
  }

  //Google signin
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? user = await GoogleSignIn().signIn();

      if (user == null) {
        return null;
      }

      final GoogleSignInAuthentication googleAuth = await user.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print("Google Sign-In successful, credential");

      return await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (error) {
      print(error);
      return null;
    }
  }
}
