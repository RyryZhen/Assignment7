import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qr_attendance/screens/app_drawer.dart';
import 'package:qr_attendance/screens/class_details.dart'; // We will create this next

class HomeTeacherScreen extends StatelessWidget {
  const HomeTeacherScreen({super.key});

  void _showAddClassDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final codeCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Class'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Class Title'),
            ),
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(labelText: 'Class Code'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleCtrl.text.isNotEmpty && codeCtrl.text.isNotEmpty) {
                final uid = FirebaseAuth.instance.currentUser!.uid;
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .collection('classes')
                    .add({
                      'title': titleCtrl.text.trim(),
                      'code': codeCtrl.text.trim().toUpperCase(),
                      'createdAt': DateTime.now(),
                    });
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Teacher Dashboard'), centerTitle: true),
      drawer: const AppDrawer(),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('classes')
            .snapshots(),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No classes created yet. Tap + to add one.'),
            );
          }
          final listDoc = snapshot.data!.docs;
          return ListView.builder(
            itemCount: listDoc.length,
            itemBuilder: (_, index) {
              final classData = listDoc[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  title: Text(listDoc[index]['title']),
                  subtitle: Text('Code: ${listDoc[index]['code']}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ClassDetailsScreen(
                          classId: listDoc[index]
                              .id, // This is the firestore document auto-id
                          classTitle: listDoc[index]['title'],
                          classCode: listDoc[index]['code'],
                          teacherId: FirebaseAuth
                              .instance
                              .currentUser!
                              .uid, // Pass the teacher's UID
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddClassDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
