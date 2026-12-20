import 'package:flutter/material.dart';

class TeacherDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> teacher;
  const TeacherDetailsScreen({super.key, required this.teacher});

  @override
  Widget build(BuildContext context) {
    final name = teacher['NAME'] ?? '';
    final tid = teacher['TEACHER_ID'] ?? '';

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
                    radius: 40,
                    backgroundColor: Colors.teal.shade100,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ID: $tid',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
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
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.indigo.shade700,
              ),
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
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value.toString(),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}