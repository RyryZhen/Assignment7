import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:quickalert/quickalert.dart';

class RegisterTeacherScreen extends StatefulWidget {
  const RegisterTeacherScreen({super.key});

  @override
  State<RegisterTeacherScreen> createState() => _RegisterTeacherScreenState();
}

class _RegisterTeacherScreenState extends State<RegisterTeacherScreen> {
  bool hidePassword = true;
  final fnameCtrl = TextEditingController();
  final mnameCtrl = TextEditingController();
  final lnameCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final birthdateCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final cpasswordCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  void firebaseRegister() async {
    if (!formKey.currentState!.validate()) return;
    if (passwordCtrl.text != cpasswordCtrl.text) {
      QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: 'Error',
        text: 'Passwords do not match!',
      );
      return;
    }

    try {
      QuickAlert.show(
        context: context,
        type: QuickAlertType.loading,
        title: 'Processing',
        text: 'Registering teacher account...',
      );

      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailCtrl.text.trim(),
            password: passwordCtrl.text,
          );

      // Store teacher data explicitly with type 'teacher'
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user?.uid)
          .set({
            'firstName': fnameCtrl.text.trim(),
            'middleName': mnameCtrl.text.trim(),
            'lastName': lnameCtrl.text.trim(),
            'address': addressCtrl.text.trim(),
            'birthDate': birthdateCtrl.text.trim(),
            'email': emailCtrl.text.trim(),
            'type': 'teacher', // <-- CRUCIAL FOR LOGIN ROUTING
          });

      if (mounted) {
        Navigator.of(context).pop(); // Close loading
        Navigator.of(context).pop(); // Go back to login
        QuickAlert.show(
          context: context,
          type: QuickAlertType.success,
          title: 'Success',
          text: 'Teacher account registered! You can now login.',
        );
      }
    } on FirebaseAuthException catch (ex) {
      if (mounted) {
        Navigator.of(context).pop();
        QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: 'Error',
          text: ex.message,
        );
      }
    }
  }

  void selectBirthDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      setState(() {
        birthdateCtrl.text = _formatDate(pickedDate);
      });
    }
  }

  String _formatDate(DateTime date) {
    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${monthNames[date.month - 1]} ${date.day}, ${date.year}';
  }

  InputDecoration setDec(String lbl) =>
      InputDecoration(border: const OutlineInputBorder(), labelText: lbl);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register as Teacher'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: fnameCtrl,
                decoration: setDec('First Name'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const Gap(10),
              TextFormField(
                controller: mnameCtrl,
                decoration: setDec('Middle Name'),
              ),
              const Gap(10),
              TextFormField(
                controller: lnameCtrl,
                decoration: setDec('Last Name'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const Gap(10),
              TextFormField(
                controller: addressCtrl,
                decoration: setDec('Address'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const Gap(10),
              TextFormField(
                controller: birthdateCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Birth Date',
                  suffixIcon: IconButton(
                    onPressed: selectBirthDate,
                    icon: const Icon(Icons.calendar_today),
                  ),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const Gap(10),
              TextFormField(
                controller: emailCtrl,
                decoration: setDec('Email Address'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const Gap(10),
              TextFormField(
                controller: passwordCtrl,
                obscureText: hidePassword,
                decoration: setDec('Password'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const Gap(10),
              TextFormField(
                controller: cpasswordCtrl,
                obscureText: hidePassword,
                decoration: setDec('Confirm Password'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const Gap(20),
              ElevatedButton(
                onPressed: firebaseRegister,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
                child: const Text('Register Account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
