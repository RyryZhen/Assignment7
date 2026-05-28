import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:quickalert/quickalert.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final formKey = GlobalKey<FormState>();
  final fnameCtrl = TextEditingController();
  final mnameCtrl = TextEditingController();
  final lnameCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final birthdateCtrl = TextEditingController();

  final uid = FirebaseAuth.instance.currentUser?.uid;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUserProfile();
  }

  void loadUserProfile() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        fnameCtrl.text = data['firstName'] ?? '';
        mnameCtrl.text = data['middleName'] ?? '';
        lnameCtrl.text = data['lastName'] ?? '';
        addressCtrl.text = data['address'] ?? '';
        birthdateCtrl.text = data['birthDate'] ?? '';
      }
    } catch (e) {
      print("Error loading profile: $e");
    }
    setState(() {
      isLoading = false;
    });
  }

  void selectBirthDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        // Formats date nicely into human readable YYYY-MM-DD string
        birthdateCtrl.text = pickedDate.toString().split(' ')[0];
      });
    }
  }

  void updateProfile() async {
    if (!formKey.currentState!.validate()) return;

    QuickAlert.show(
      context: context,
      type: QuickAlertType.loading,
      title: 'Saving',
      text: 'Updating profile changes...',
    );

    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'firstName': fnameCtrl.text.trim(),
        'middleName': mnameCtrl.text.trim(),
        'lastName': lnameCtrl.text.trim(),
        'address': addressCtrl.text.trim(),
        'birthDate': birthdateCtrl.text.trim(),
      });

      Navigator.of(context).pop(); // Close loading alert
      QuickAlert.show(
        context: context,
        type: QuickAlertType.success,
        title: 'Success',
        text: 'Profile updated successfully!',
      );
    } catch (e) {
      Navigator.of(context).pop();
      QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: 'Error',
        text: 'Failed to update profile.',
      );
    }
  }

  InputDecoration setDecor(String label) =>
      InputDecoration(border: const OutlineInputBorder(), label: Text(label));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile'), centerTitle: true),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: fnameCtrl,
                      decoration: setDecor('First Name'),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const Gap(10),
                    TextFormField(
                      controller: mnameCtrl,
                      decoration: setDecor('Middle Name'),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const Gap(10),
                    TextFormField(
                      controller: lnameCtrl,
                      decoration: setDecor('Last Name'),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const Gap(10),
                    TextFormField(
                      controller: addressCtrl,
                      decoration: setDecor('Address'),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const Gap(10),
                    TextFormField(
                      controller: birthdateCtrl,
                      readOnly: true,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        label: const Text('Birth Date'),
                        suffixIcon: IconButton(
                          onPressed: selectBirthDate,
                          icon: const Icon(Icons.calendar_today),
                        ),
                      ),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const Gap(24),
                    ElevatedButton(
                      onPressed: updateProfile,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                      child: const Text(
                        'Save Changes',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
