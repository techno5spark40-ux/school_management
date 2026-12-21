import 'dart:io';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class TeacherDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> teacher;
  const TeacherDetailsScreen({super.key, required this.teacher});

  @override
  State<TeacherDetailsScreen> createState() => _TeacherDetailsScreenState();
}

class _TeacherDetailsScreenState extends State<TeacherDetailsScreen> {
  final _db = DatabaseHelper.instance;
  List<Map<String, dynamic>> _documents = [];

  @override
  void initState() {
    super.initState();
    _loadDocs();
  }

  Future<void> _loadDocs() async {
    final tid = widget.teacher['TEACHER_ID'] ?? '';
    final docs = await _db.getDocuments('teacher', tid);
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
    final teacher = widget.teacher;
    final name = teacher['NAME'] ?? '';
    final tid = teacher['TEACHER_ID'] ?? '';
    final photoPath = teacher['PHOTO_PATH'];
    final hasPhoto = photoPath != null && File(photoPath).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: const Text('শিক্ষকের তথ্য'),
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
                    backgroundColor: Colors.teal.shade100,
                    backgroundImage: hasPhoto ? FileImage(File(photoPath)) : null,
                    child: !hasPhoto
                        ? Text(
                            name.isNotEmpty ? name[0].toUpperCase() : '?',
                            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.teal.shade700),
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('ID: $tid', style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          _section('মৌলিক তথ্য', [
            _row('জন্ম তারিখ', teacher['DOB']),
            _row('লিঙ্গ', teacher['GENDER']),
            _row('রক্তের গ্রুপ', teacher['BLOOD_GROUP']),
            _row('NID', teacher['NID_NO']),
            _row('বৈবাহিক অবস্থা', teacher['MARITAL_STATUS']),
          ]),

          _section('পেশাগত তথ্য', [
            _row('পদবি', teacher['DESIGNATION']),
            _row('বিষয়', teacher['SUBJECTS']),
            _row('ক্লাস টিচার', teacher['CLASS_TEACHER_OF']),
            _row('যোগদান', teacher['JOINING_DATE']),
            _row('যোগ্যতা', teacher['QUALIFICATION']),
            _row('অভিজ্ঞতা', teacher['EXPERIENCE']),
          ]),

          _section('যোগাযোগ', [
            _row('ফোন', teacher['PHONE_NUMBER']),
            _row('WhatsApp', teacher['WHATSAPP_NUMBER']),
            _row('Imo', teacher['IMO_NUMBER']),
            _row('ইমেইল', teacher['EMAIL']),
            _row('Facebook', teacher['FACEBOOK_ID']),
            _row('Instagram', teacher['INSTAGRAM_ID']),
            _row('TikTok', teacher['TIKTOK_ID']),
          ]),

          _section('আর্থিক ও ঠিকানা', [
            _row('Bkash', teacher['BKASH_NUMBER']),
            _row('Rocket', teacher['ROCKET_NUMBER']),
            _row('Nagad', teacher['NOGOD_NUMBER']),
            _row('ব্যাংক অ্যাকাউন্ট', teacher['BANK_ACCOUNT_NUMBER']),
            _row('বর্তমান ঠিকানা', teacher['PRESENT_ADDRESS']),
            _row('স্থায়ী ঠিকানা', teacher['PERMANENT_ADDRESS']),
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