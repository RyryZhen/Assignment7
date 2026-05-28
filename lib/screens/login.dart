import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:qr_attendance/screens/home_student.dart';
import 'package:qr_attendance/screens/home_teacher.dart';
import 'package:qr_attendance/screens/register_student.dart';
import 'package:qr_attendance/screens/register_teacher.dart';
import 'package:quickalert/quickalert.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool hidePassword = true;
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login'), centerTitle: true),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            opacity: 0.3,
            alignment: Alignment.bottomCenter,
          ),
        ),
        padding: .all(12),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              const Text('Please fill out all required fields.'),
              const Gap(20),
              TextFormField(
                decoration: setTextDecoration('Email'),
                controller: emailCtrl,
                validator: (value) {
                  if (!EmailValidator.validate(value ?? '')) {
                    return '*Invalid email.';
                  } else if (value == null || value == '') {
                    return '*Required field.';
                  }
                  return null;
                },
              ),
              const Gap(8),
              TextFormField(
                obscureText: hidePassword, //def: true
                decoration: setTextDecoration('Password', isPassword: true),
                controller: passwordCtrl,
              ),
              const Gap(16),
              ElevatedButton(onPressed: login, child: Text('Login')),
              const Gap(8),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => RegisterStudentScreen()),
                ),
                child: Text('Register as Student'),
              ),
              const Gap(8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Are you a Teacher? "),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const RegisterTeacherScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Register here',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // height: double.infinity,
        // width: double.infinity,
      ),
    );
  }

  String? validateField(String? value) {
    if (value == null || value == '') {
      return '* Required field.';
    }
    return null;
  }

  InputDecoration setTextDecoration(String textName, {isPassword = false}) {
    return InputDecoration(
      border: OutlineInputBorder(),
      label: Text(textName),
      suffix: isPassword
          ? IconButton(
              onPressed: () {
                hidePassword = !hidePassword;
                setState(() {});
              },
              icon: Icon(
                hidePassword ? Icons.visibility : Icons.visibility_off,
              ),
            )
          : null,
    );
  }

  void login() {
    //validation form fields
    if (!formKey.currentState!.validate()) return;

    firebaselogin();
  }

  void firebaselogin() async {
    //progress
    QuickAlert.show(
      context: context,
      type: QuickAlertType.loading,
      title: 'Processing',
      text: 'Logging-in your account',
    );
    //login
    try {
      final userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: emailCtrl.text,
            password: passwordCtrl.text,
          );
      //check if user teacher / student -> firestore
      final docRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();
      final userType = docRef['type'];
      Navigator.of(context).pop();
      Widget homeScreen = HomeStudentScreen();
      if (userType == 'teacher') {
        homeScreen = HomeTeacherScreen();
      }
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => homeScreen));
    } on FirebaseAuthException catch (ex) {
      print(ex);
      Navigator.of(context).pop();
      var errorMessage = '';
      if (ex.code == 'invalid-credential') {
        errorMessage = 'Incorrect entered email or password';
      } else if (ex.code == 'user-disabled') {
        errorMessage = 'Your account is disabled.';
      }
      QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: 'Error',
        text: errorMessage,
      );
    }
  }
}

//https://tinyurl.com/artpubliclink
