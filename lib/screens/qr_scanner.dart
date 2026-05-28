import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:quickalert/quickalert.dart';

class QRScanScreen extends StatefulWidget {
  const QRScanScreen({super.key});

  @override
  State<QRScanScreen> createState() => _QRScanScreenState();
}

class _QRScanScreenState extends State<QRScanScreen> {
  MobileScannerController cameraController = MobileScannerController();
  bool isScanning = true;

  void handleScannedData(String rawValue) async {
    if (!isScanning) return;
    setState(() {
      isScanning = false;
    }); // Block consecutive triggers
    cameraController.stop();

    try {
      final payload = rawValue.trim();
      final parts = payload.split('|');
      if (parts.length < 3) {
        throw Exception("Invalid QR Code Format");
      }

      final teacherId = parts[0];
      final classId = parts[1];
      final classTitle = parts[2];
      String classCode = parts.length > 3 ? parts[3] : '';

      if (classCode.isEmpty) {
        final classDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(teacherId)
            .collection('classes')
            .doc(classId)
            .get();
        if (!classDoc.exists) {
          throw Exception('Class document not found for code lookup.');
        }
        classCode = classDoc.data()?['code']?.toString() ?? 'Unknown code';
      }

      await _registerAttendanceForClass(
        teacherId: teacherId,
        classId: classId,
        classTitle: classTitle,
        classCode: classCode,
      );
    } catch (e) {
      if (mounted) {
        QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: 'Scan Failed',
          text: 'Could not process attendance registration. Clear error: $e',
          onConfirmBtnTap: () {
            Navigator.pop(context);
            setState(() {
              isScanning = true;
            });
            cameraController.start();
          },
        );
      }
    }
  }

  Future<void> _registerAttendanceForClass({
    required String teacherId,
    required String classId,
    required String classTitle,
    required String classCode,
  }) async {
    final studentUid = FirebaseAuth.instance.currentUser!.uid;

    final studentDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(studentUid)
        .get();
    final studentName = "${studentDoc['firstName']} ${studentDoc['lastName']}";
    final studentIdNum = studentDoc['studentID'] ?? 'N/A';

    final String todayDateStr = DateTime.now().toString().split(' ')[0];
    final String timeStr = TimeOfDay.now().format(context);

    await FirebaseFirestore.instance
        .collection('users')
        .doc(teacherId)
        .collection('classes')
        .doc(classId)
        .collection('attendance')
        .doc(todayDateStr)
        .collection('present_students')
        .doc(studentUid)
        .set({
          'name': studentName,
          'studentID': studentIdNum,
          'timestamp': timeStr,
          'scannedAt': FieldValue.serverTimestamp(),
        });

    await FirebaseFirestore.instance
        .collection('users')
        .doc(studentUid)
        .collection('enrolled_classes')
        .doc('${teacherId}_$classId')
        .set({
          'classTitle': classTitle,
          'classCode': classCode,
          'teacherId': teacherId,
          'classId': classId,
          'lastScannedAt': FieldValue.serverTimestamp(),
        });

    if (mounted) {
      QuickAlert.show(
        context: context,
        type: QuickAlertType.success,
        title: 'Attendance Logged!',
        text:
            'Successfully checked into $classTitle\nDate: $todayDateStr at $timeStr',
        onConfirmBtnTap: () {
          Navigator.pop(context);
          Navigator.pop(context);
        },
      );
    }
  }

  Future<void> _enterClassCode() async {
    final codeCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Class Code'),
        content: TextField(
          controller: codeCtrl,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Class code',
            hintText: 'e.g. MAD2026',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final code = codeCtrl.text.trim();
              if (code.isEmpty) return;
              Navigator.pop(context);
              await _findClassByCode(code);
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  Future<void> _findClassByCode(String code) async {
    try {
      QuickAlert.show(
        context: context,
        type: QuickAlertType.loading,
        title: 'Searching',
        text: 'Looking for class code $code...',
      );

      final querySnapshot = await FirebaseFirestore.instance
          .collectionGroup('classes')
          .where('code', isEqualTo: code.toUpperCase())
          .get();

      Navigator.pop(context);

      if (querySnapshot.docs.isEmpty) {
        QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: 'Not Found',
          text: 'No class found for code $code.',
        );
        return;
      }

      if (querySnapshot.docs.length > 1) {
        QuickAlert.show(
          context: context,
          type: QuickAlertType.warning,
          title: 'Multiple matches',
          text:
              'More than one class was found for that code. Using the first match.',
        );
      }

      final classDoc = querySnapshot.docs.first;
      final teacherId = classDoc.reference.parent.parent?.id;
      if (teacherId == null) {
        throw Exception('Class document has invalid path.');
      }

      await _registerAttendanceForClass(
        teacherId: teacherId,
        classId: classDoc.id,
        classTitle: classDoc['title'] ?? 'Unknown class',
        classCode: classDoc['code'] ?? code.toUpperCase(),
      );
    } catch (e) {
      if (mounted) {
        QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: 'Search Failed',
          text: 'Could not find class by code. Please contact your instructor!',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Class QR'),
        actions: [
          IconButton(
            icon: const Icon(Icons.keyboard_alt),
            tooltip: 'Enter class code manually',
            onPressed: _enterClassCode,
          ),
        ],
      ),
      body: MobileScanner(
        controller: cameraController,
        onDetect: (barcodes) {
          final String? code = barcodes.barcodes.first.rawValue;
          if (code != null && isScanning) {
            handleScannedData(code);
          }
        },
      ),
    );
  }
}
