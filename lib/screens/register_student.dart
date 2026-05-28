import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:quickalert/quickalert.dart';

class RegisterStudentScreen extends StatefulWidget {
  const RegisterStudentScreen({super.key});

  @override
  State<RegisterStudentScreen> createState() => _RegisterStudentScreenState();
}

class _RegisterStudentScreenState extends State<RegisterStudentScreen> {
  bool hidePassword = true;
  final fnameCtrl = TextEditingController();
  final mnameCtrl = TextEditingController();
  final lnameCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final birthdateCtrl = TextEditingController();
  final sidCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final cpasswordCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Register as Student'), centerTitle: true),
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
              const Text(
                'To register as a student, please fill out all required fields.',
              ),
              const Gap(20),
              TextFormField(
                decoration: setTextDecoration('First name'),
                controller: fnameCtrl,
                validator: (value) {
                  return validateField(value);
                },
              ),
              const Gap(8),
              TextFormField(
                decoration: setTextDecoration('Middle name'),
                controller: mnameCtrl,
                validator: (value) {
                  return validateField(value);
                },
              ),
              const Gap(8),
              TextFormField(
                decoration: setTextDecoration('Last name'),
                controller: lnameCtrl,
                validator: (value) {
                  return validateField(value);
                },
              ),
              const Gap(8),
              TextFormField(
                controller: addressCtrl,
                decoration: setTextDecoration('Address'),
                validator: (value) {
                  return validateField(value);
                },
              ),
              const Gap(8),
              TextFormField(
                controller: birthdateCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Birth Date',
                  suffixIcon: IconButton(
                    onPressed: selectBirthDate,
                    icon: const Icon(Icons.calendar_today),
                  ),
                ),
                validator: (value) {
                  return validateField(value);
                },
              ),
              const Gap(8),
              TextFormField(
                decoration: setTextDecoration('Student ID'),
                controller: sidCtrl,
                validator: (value) {
                  return validateField(value);
                },
              ),
              const Gap(8),
              TextFormField(
                decoration: setTextDecoration('Student Email'),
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
              const Gap(8),
              TextFormField(
                obscureText: hidePassword,
                decoration: setTextDecoration(
                  'Confirm password',
                  isPassword: true,
                ),
                controller: cpasswordCtrl,
              ),
              const Gap(16),
              ElevatedButton(onPressed: register, child: Text('Register')),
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

  void register() {
    //validation form fields
    if (!formKey.currentState!.validate()) return;

    //quickalert
    QuickAlert.show(
      context: context,
      type: QuickAlertType.confirm,
      title: 'Are you sure?',
      confirmBtnText: 'YES',
      cancelBtnText: 'Cancel',
      onConfirmBtnTap: () {
        Navigator.of(context).pop();
        firebaseRegister();
      },
    );
  }

  void firebaseRegister() async {
    //progress
    try {
      QuickAlert.show(
        context: context,
        type: QuickAlertType.loading,
        title: 'Processing',
        text: 'Registering your account',
      );
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailCtrl.text,
            password: passwordCtrl.text,
          );
      print(userCredential.user?.uid);
      //store firebase firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user?.uid)
          .set({
            'firstName': fnameCtrl.text,
            'middleName': mnameCtrl.text,
            'lastName': lnameCtrl.text,
            'address': addressCtrl.text,
            'birthDate': birthdateCtrl.text,
            'studentID': sidCtrl.text,
            'email': emailCtrl.text,
            'type': 'student',
          });
      Navigator.of(context).pop();
      Navigator.of(context).pop();
      QuickAlert.show(
        context: context,
        type: QuickAlertType.success,
        title: 'User Registration',
        text: 'Your account was registered. You can now login',
      );
    } on FirebaseAuthException catch (ex) {
      print(ex.code);
      print(ex.message);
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

//https://tinyurl.com/artpubliclink
