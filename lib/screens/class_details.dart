import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ClassDetailsScreen extends StatefulWidget {
  final String classId;
  final String classTitle;
  final String classCode;
  final String teacherId;

  const ClassDetailsScreen({
    super.key,
    required this.classId,
    required this.classTitle,
    required this.classCode,
    required this.teacherId,
  });

  @override
  State<ClassDetailsScreen> createState() => _ClassDetailsScreenState();
}

class _ClassDetailsScreenState extends State<ClassDetailsScreen> {
  // Defaults filtering view to today's date string matching the scanner format
  String selectedDateStr = DateTime.now().toString().split(' ')[0];

  void _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        selectedDateStr = picked.toString().split(' ')[0];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final String qrPayload =
        "${widget.teacherId}|${widget.classId}|${widget.classTitle}|${widget.classCode}";

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.classTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: _pickDate,
            tooltip: 'Filter Attendance Date',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // QR Code Section
            Center(
              child: QrImageView(
                data: qrPayload,
                version: QrVersions.auto,
                size: 180.0,
              ),
            ),
            Text(
              'Code: ${widget.classCode}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 30),

            // Filter Control Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Attendance Logs: $selectedDateStr",
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.edit_calendar, size: 18),
                  label: const Text("Change Date"),
                ),
              ],
            ),

            // Live Attendance List Stream
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(widget.teacherId)
                  .collection('classes')
                  .doc(widget.classId)
                  .collection('attendance')
                  .doc(selectedDateStr)
                  .collection('present_students')
                  .orderBy('scannedAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(20.0),
                    key: ValueKey('loading'),
                    child: CircularProgressIndicator(),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text(
                      'No students checked in for $selectedDateStr',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  );
                }

                final logs = snapshot.data!.docs;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    final data = logs[index].data() as Map<String, dynamic>;
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(data['name'] ?? 'Unknown'),
                        subtitle: Text('ID: ${data['studentID'] ?? 'N/A'}'),
                        trailing: Text(
                          data['timestamp'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
