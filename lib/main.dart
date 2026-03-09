import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await testFirestore();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp();
  }
}

Future<void> testFirestore() async {
  try {
    await FirebaseFirestore.instance.collection("test").doc("hello").set({
      "message": "Firebase is working!",
    });
    print("Firestore connected successfully!");
  } catch (e) {
    print("Firestore error: $e");
  }
}
