import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qr_attendance/screens/app_drawer.dart';
import 'package:qr_attendance/screens/qr_scanner.dart';

class HomeStudentScreen extends StatefulWidget {
  const HomeStudentScreen({super.key});

  @override
  State<HomeStudentScreen> createState() => _HomeStudentScreenState();
}

class _HomeStudentScreenState extends State<HomeStudentScreen> {
  final String? studentUid = FirebaseAuth.instance.currentUser?.uid;

  Stream<List<Map<String, String>>> get enrolledClassesStream {
    if (studentUid == null) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(studentUid)
        .collection('enrolled_classes')
        .orderBy('lastScannedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'title': (data['classTitle'] ?? 'Unknown class').toString(),
              'code': (data['classCode'] ?? 'Unknown code').toString(),
            };
          }).toList();
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Attendance'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const QRScanScreen())),
            icon: const Icon(Icons.qr_code_scanner),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: studentUid == null
          ? const Center(child: Text('No student signed in.'))
          : StreamBuilder<List<Map<String, String>>>(
              stream: enrolledClassesStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Unable to load classes: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final classes = snapshot.data ?? [];
                if (classes.isEmpty) {
                  return ListView(
                    padding: const EdgeInsets.all(8),
                    children: const [
                      Card(
                        child: ListTile(
                          title: Text('No classes scanned yet'),
                          subtitle: Text(
                            'Scan a class QR code to see it here.',
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: classes.length,
                  itemBuilder: (context, index) {
                    final classInfo = classes[index];
                    return Card(
                      child: ListTile(
                        title: Text(classInfo['title'] ?? 'Unknown class'),
                        subtitle: Text('Code: ${classInfo['code'] ?? ''}'),
                        leading: const Icon(Icons.class_),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
