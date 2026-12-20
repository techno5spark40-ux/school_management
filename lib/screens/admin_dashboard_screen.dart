import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'student_list_screen.dart';
import 'teacher_list_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _db = DatabaseHelper.instance;
  bool _loading = true;

  int _totalStudents = 0;
  int _activeStudents = 0;
  int _totalTeachers = 0;
  int _activeTeachers = 0;
  List<Map<String, dynamic>> _todayBirthdays = [];
  List<Map<String, dynamic>> _upcomingBirthdays = [];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _loading = true);

    final totalStu = await _db.countStudents();
    final activeStu = await _db.countStudents(status: 'Active');
    final totalTch = await _db.countTeachers();
    final activeTch = await _db.countTeachers(status: 'Active');

    // জন্মদিনের হিসাব
    final today = DateTime.now();
    final allStudents = await _db.getAllStudents();
    final allTeachers = await _db.getAllTeachers();

    final todayList = <Map<String, dynamic>>[];
    final upcomingList = <Map<String, dynamic>>[];

    void checkBirthday(Map<String, dynamic> item, String role) {
      final dobStr = item['DOB'];
      if (dobStr == null || dobStr.toString().isEmpty) return;
      try {
        final dob = DateTime.parse(dobStr.toString());
        // এই বছরের জন্মদিন
        final thisYear = DateTime(today.year, dob.month, dob.day);
        final diff = thisYear.difference(DateTime(today.year, today.month, today.day)).inDays;

        final entry = {
          'name': item['NAME'] ?? '',
          'id': role == 'Student' ? (item['STUDENT_ID'] ?? '') : (item['TEACHER_ID'] ?? ''),
          'class_or_designation': role == 'Student'
              ? (item['CLASS_NAME'] ?? '')
              : (item['DESIGNATION'] ?? ''),
          'role': role,
          'dob': dob,
          'days': diff,
        };

        if (diff == 0) {
          todayList.add(entry);
        } else if (diff > 0 && diff <= 7) {
          upcomingList.add(entry);
        } else if (diff < 0) {
          // জন্মদিন পেরিয়ে গেছে — পরের বছরের জন্য
          final nextYear = DateTime(today.year + 1, dob.month, dob.day);
          final nextDiff = nextYear.difference(DateTime(today.year, today.month, today.day)).inDays;
          if (nextDiff <= 7) {
            entry['days'] = nextDiff;
            upcomingList.add(entry);
          }
        }
      } catch (_) {
        // ভুল ফরম্যাট হলে এড়িয়ে যান
      }
    }

    for (final s in allStudents) {
      checkBirthday(s, 'Student');
    }
    for (final t in allTeachers) {
      checkBirthday(t, 'Teacher');
    }

    upcomingList.sort((a, b) => (a['days'] as int).compareTo(b['days'] as int));

    if (!mounted) return;
    setState(() {
      _totalStudents = totalStu;
      _activeStudents = activeStu;
      _totalTeachers = totalTch;
      _activeTeachers = activeTch;
      _todayBirthdays = todayList;
      _upcomingBirthdays = upcomingList;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin ড্যাশবোর্ড'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStats,
            tooltip: 'রিফ্রেশ',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pop(context),
            tooltip: 'লগআউট',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ===== স্ট্যাট কার্ড =====
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    title: 'মোট ছাত্র',
                    value: _totalStudents.toString(),
                    subtitle: 'সক্রিয়: $_activeStudents',
                    icon: Icons.people,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    title: 'মোট শিক্ষক',
                    value: _totalTeachers.toString(),
                    subtitle: 'সক্রিয়: $_activeTeachers',
                    icon: Icons.person,
                    color: Colors.teal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _actionButton(
                    context,
                    icon: Icons.people,
                    label: 'ছাত্র তালিকা',
                    color: Colors.indigo,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const StudentListScreen()),
                      );
                      _loadStats();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _actionButton(
                    context,
                    icon: Icons.person,
                    label: 'শিক্ষক তালিকা',
                    color: Colors.teal,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TeacherListScreen()),
                      );
                      _loadStats();
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ===== আজকের জন্মদিন =====
            Row(
              children: [
                const Icon(Icons.cake, color: Colors.pink),
                const SizedBox(width: 8),
                const Text(
                  'আজকের জন্মদিন',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  '${_todayBirthdays.length} জন',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_todayBirthdays.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.grey.shade400),
                      const SizedBox(width: 8),
                      Text(
                        'আজ কারো জন্মদিন নেই',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._todayBirthdays.map(_birthdayCard),

            const SizedBox(height: 20),

            // ===== আসন্ন জন্মদিন =====
            Row(
              children: [
                const Icon(Icons.event, color: Colors.orange),
                const SizedBox(width: 8),
                const Text(
                  'আসন্ন জন্মদিন (৭ দিন)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  '${_upcomingBirthdays.length} জন',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_upcomingBirthdays.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.grey.shade400),
                      const SizedBox(width: 8),
                      Text(
                        'আসন্ন ৭ দিনে কোনো জন্মদিন নেই',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._upcomingBirthdays.map(_birthdayCard),
          ],
        ),
      ),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _birthdayCard(Map<String, dynamic> b) {
    final name = b['name'] as String;
    final role = b['role'] as String;
    final info = b['class_or_designation'] as String;
    final days = b['days'] as int;
    final dob = b['dob'] as DateTime;

    final dayText = days == 0 ? 'আজ' : '$days দিন পরে';
    final dateText = '${dob.day.toString().padLeft(2, '0')}/${dob.month.toString().padLeft(2, '0')}';

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: role == 'Student' ? Colors.indigo.shade100 : Colors.teal.shade100,
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: TextStyle(
              color: role == 'Student' ? Colors.indigo.shade700 : Colors.teal.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('$role${info.isNotEmpty ? ' • $info' : ''} • $dateText'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: days == 0 ? Colors.pink.shade50 : Colors.orange.shade50,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            dayText,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: days == 0 ? Colors.pink.shade700 : Colors.orange.shade700,
            ),
          ),
        ),
      ),
    );
  }
}