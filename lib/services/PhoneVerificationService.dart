import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class PhoneVerificationService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _projectId => Firebase.app().options.projectId;

  // Firebase phone auth expects E.164 format (for example: +94768802762).
  String? _normalizePhoneNumber(String rawPhone) {
    String value = rawPhone.trim().replaceAll(RegExp(r'[\s\-()]+'), '');

    if (value.startsWith('00')) {
      value = '+${value.substring(2)}';
    }

    if (!value.startsWith('+')) {
      return null;
    }

    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(value)) {
      return null;
    }

    return value;
  }

  //OTP Sending
  Future<void> sendOTP({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    final String? normalizedPhone = _normalizePhoneNumber(phoneNumber);
    if (normalizedPhone == null) {
      onError(
        'Enter a valid phone number with country code (example: +94768802762).',
      );
      return;
    }

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: normalizedPhone,
        timeout: Duration(seconds: 60),

        verificationCompleted: (PhoneAuthCredential credential) {
          print("Auto Verified");
        },
        verificationFailed: (FirebaseAuthException e) {
          if (e.code == 'invalid-phone-number') {
            onError('Invalid phone number');
          } else if (e.code == 'too-many-requests') {
            onError('Too many requests. Try again later');
          } else if (e.code == 'operation-not-allowed') {
            onError(
              'Phone sign-in is disabled for this app project ($_projectId). Enable Phone provider in Firebase Console for this exact project.',
            );
          } else if (e.code == 'invalid-app-credential') {
            onError(
              'Invalid app credential for project $_projectId. Add SHA-1 and SHA-256 for this Android app package in Firebase project settings.',
            );
          } else if (e.code == 'app-not-authorized' ||
              e.code == 'captcha-check-failed') {
            onError(
              'Phone auth is not configured correctly for project $_projectId. Check package name and SHA setup.',
            );
          } else {
            onError('[${e.code}] ${e.message ?? 'Verification failed'}');
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          print('OTP sent');
          onCodeSent(verificationId);
        },

        codeAutoRetrievalTimeout: (String verificationId) {
          print('Auto retrieval timeout');
        },
      );
    } on FirebaseAuthException catch (e) {
      onError('[${e.code}] ${e.message ?? 'Failed to send OTP'}');
    } catch (e) {
      print('Error sending OTP: $e');
      onError('Failed to send OTP. Please try again.');
    }
  }

  // OTP Verification
  Future<bool> verifyOTP({
    required String verificationId,
    required String otp,
    required Function(String error) onError,
  }) async {
    try {
      final PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );

      await _auth.signInWithCredential(credential);
      print('OTP verified successfully');
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-verification-code') {
        onError('Invalid OTP. Please try again');
      } else if (e.code == 'session-expired') {
        onError('OTP expired. Please resend');
      } else {
        onError(e.message ?? 'Verification failed');
      }
      return false;
    } catch (e) {
      onError(e.toString());
      return false;
    }
  }

  // Resending OTP
  Future<void> resendOTP({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    await sendOTP(
      phoneNumber: phoneNumber,
      onCodeSent: onCodeSent,
      onError: onError,
    );
  }
}
