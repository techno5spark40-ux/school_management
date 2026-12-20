import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'teacher_form_screen.dart';

class TeacherListScreen extends StatefulWidget {
  const TeacherListScreen({super.key});

  @override
  State<TeacherListScreen> createState() => _TeacherListScreenState();
}

class _TeacherListScreenState extends State<TeacherListScreen> {
  final _db = DatabaseHelper.instance;
  final _searchController = TextEditingController();

  List<Map<String, dynamic>> _teachers = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadTeachers();
  }

  Future<void> _loadTeachers() async {
    setState(() => _loading = true);
    final data = _searchQuery.isEmpty
        ? await _db.getAllTeachers()
        : await _db.searchTeachers(_searchQuery);
    if (!mounted) return;
    setState(() {
      _teachers = data;
      _loading = false;
    });
  }

  Future<void> _openForm({Map<String, dynamic>? existing}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TeacherFormScreen(existing: existing),
      ),
    );
    if (result == true) {
      _loadTeachers();
    }
  }

  Future<void> _confirmDelete(Map<String, dynamic> teacher) async {
    final name = teacher['NAME'] ?? '';
    final tid = teacher['TEACHER_ID'] ?? '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('মুছে ফেলবেন?'),
        content: Text('"$name" ($tid) স্থায়ীভাবে মুছে যাবে।'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('না'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('হ্যাঁ, মুছুন'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _db.deleteTeacher(tid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$name মুছে ফেলা হয়েছে')),
      );
      _loadTeachers();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('শিক্ষক তালিকা'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // সার্চ বার
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'নাম, ID বা পদবি দিয়ে খুঁজুন...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                          _loadTeachers();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value.trim());
                _loadTeachers();
              },
            ),
          ),

          // তালিকা
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _teachers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.person_outline,
                              size: 80,
                              color: Colors.grey.shade300,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isEmpty
                                  ? 'এখনো কোনো শিক্ষক যোগ করা হয়নি'
                                  : '"$_searchQuery" খুঁজে পাওয়া যায়নি',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (_searchQuery.isEmpty)
                              Text(
                                'নিচের + বাটনে ট্যাপ করে নতুন শিক্ষক যোগ করুন',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadTeachers,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: _teachers.length,
                          itemBuilder: (context, index) {
                            final t = _teachers[index];
                            final name = t['NAME'] ?? 'নাম নেই';
                            final tid = t['TEACHER_ID'] ?? '';
                            final desig = t['DESIGNATION'] ?? '';
                            final phone = t['PHONE_NUMBER'] ?? '';
                            final status = t['STATUS'] ?? 'Active';
                            final isActive = status == 'Active';

                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: InkWell(
                                onTap: () => _openForm(existing: t),
                                borderRadius: BorderRadius.circular(12),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: isActive
                                        ? Colors.teal.shade100
                                        : Colors.grey.shade300,
                                    child: Text(
                                      name.isNotEmpty
                                          ? name[0].toUpperCase()
                                          : '?',
                                      style: TextStyle(
                                        color: isActive
                                            ? Colors.teal.shade700
                                            : Colors.grey.shade700,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'ID: $tid${desig.isNotEmpty ? '  •  $desig' : ''}',
                                      ),
                                      if (phone.isNotEmpty) Text('📞 $phone'),
                                    ],
                                  ),
                                  trailing: PopupMenuButton<String>(
                                    onSelected: (action) {
                                      if (action == 'edit') {
                                        _openForm(existing: t);
                                      } else if (action == 'delete') {
                                        _confirmDelete(t);
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(Icons.edit, size: 18),
                                            SizedBox(width: 8),
                                            Text('এডিট'),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(Icons.delete, size: 18, color: Colors.red),
                                            SizedBox(width: 8),
                                            Text('মুছুন', style: TextStyle(color: Colors.red)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('নতুন শিক্ষক'),
        backgroundColor: Colors.indigo,
      ),
    );
  }
}