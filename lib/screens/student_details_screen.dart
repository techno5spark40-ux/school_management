import 'dart:io';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class StudentDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> student;
  const StudentDetailsScreen({super.key, required this.student});

  @override
  State<StudentDetailsScreen> createState() => _StudentDetailsScreenState();
}

class _StudentDetailsScreenState extends State<StudentDetailsScreen> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _documents = [];

  @override
  void initState() {
    super.initState();
    _loadDocs();
  }

  Future<void> _loadDocs() async {
    final sid = widget.student['STUDENT_ID'] ?? '';
    final docs = await _db.getDocuments('student', sid);
    if (!mounted) return;
    setState(() => _documents = docs);
  }

  void _openImage(String path) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: InteractiveViewer(
          child: Image.file(File(path)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final student = widget.student;
    final name = student['NAME'] ?? '';
    final sid = student['STUDENT_ID'] ?? '';
    final photoPath = student['PHOTO_PATH'];
    final hasPhoto = photoPath != null && File(photoPath).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: const Text('ছাত্রের তথ্য'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pop(context),
            tooltip: 'লগআউট',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.indigo.shade100,
                    backgroundImage: hasPhoto ? FileImage(File(photoPath)) : null,
                    child: !hasPhoto
                        ? Text(
                            name.isNotEmpty ? name[0].toUpperCase() : '?',
                            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.indigo.shade700),
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('ID: $sid', style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          _section('মৌলিক তথ্য', [
            _row('জন্ম তারিখ', student['DOB']),
            _row('লিঙ্গ', student['GENDER']),
            _row('রক্তের গ্রুপ', student['BLOOD_GROUP']),
            _row('ধর্ম', student['RELIGION']),
            _row('জন্ম নিবন্ধন', student['BIRTH_REG_NO']),
          ]),

          _section('একাডেমিক তথ্য', [
            _row('ক্লাস', student['CLASS_NAME']),
            _row('শাখা', student['SECTION']),
            _row('রোল', student['ROLL']),
            _row('গ্রুপ', student['GROUP_NAME']),
            _row('ভর্তির তারিখ', student['ADMISSION_DATE']),
            _row('পূর্ববর্তী স্কুল', student['PREVIOUS_SCHOOL']),
          ]),

          _section('পারিবারিক তথ্য', [
            _row('পিতার নাম', student['FATHER_NAME']),
            _row('পিতার নম্বর', student['FATHER_NUMBER']),
            _row('পিতার পেশা', student['FATHER_OCCUPATION']),
            _row('পিতার NID', student['FATHER_NID']),
            _row('মাতার নাম', student['MOTHER_NAME']),
            _row('মাতার নম্বর', student['MOTHER_NUMBER']),
            _row('মাতার পেশা', student['MOTHER_OCCUPATION']),
            _row('মাতার NID', student['MOTHER_NID']),
            _row('অভিভাবক', student['GUARDIAN_NAME']),
            _row('অভিভাবকের নম্বর', student['GUARDIAN_NUMBER']),
          ]),

          _section('যোগাযোগ', [
            _row('WhatsApp', student['WHATSAPP_NUMBER']),
            _row('Imo', student['IMO_NUMBER']),
            _row('ইমেইল', student['EMAIL']),
            _row('Facebook', student['FACEBOOK_ID']),
            _row('Instagram', student['INSTAGRAM_ID']),
            _row('TikTok', student['TIKTOK_ID']),
          ]),

          _section('আর্থিক ও ঠিকানা', [
            _row('Bkash', student['BKASH_NUMBER']),
            _row('Rocket', student['ROCKET_NUMBER']),
            _row('Nagad', student['NOGOD_NUMBER']),
            _row('বর্তমান ঠিকানা', student['PRESENT_ADDRESS']),
            _row('স্থায়ী ঠিকানা', student['PERMANENT_ADDRESS']),
          ]),

          // ডকুমেন্ট সেকশন
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ডকুমেন্টসমূহ',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo.shade700),
                  ),
                  const Divider(),
                  if (_documents.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Text('কোনো ডকুমেন্ট নেই'),
                    )
                  else
                    ..._documents.map((d) {
                      final path = d['FILE_PATH'] ?? '';
                      final exists = File(path).existsSync();
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.description, color: Colors.indigo),
                          title: Text(d['DOC_TYPE'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(d['FILE_NAME'] ?? '', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                          trailing: exists
                              ? IconButton(
                                  icon: const Icon(Icons.open_in_new),
                                  onPressed: () => _openImage(path),
                                )
                              : const Icon(Icons.error, color: Colors.red),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo.shade700),
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          ),
          Expanded(
            child: Text(value.toString(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}