import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:qr_attendance/screens/login.dart';
import 'package:qr_attendance/screens/register_student.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //initialize firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(QRApp());
}

class QRApp extends StatelessWidget {
  const QRApp({super.key});

  //QR Attendance
  //Register Student & Teacher, firebase_auth & firestore
  //Login - fireabase_auth
  //Scan QR student - firestore, qr scanenr
  //Generate QR teacher - gen qr

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: LoginScreen());
  }
}
