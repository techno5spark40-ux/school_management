import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../services/file_service.dart';

class StudentFormScreen extends StatefulWidget {
  final Map<String, dynamic>? existing;
  const StudentFormScreen({super.key, this.existing});

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseHelper.instance;
  final _fileService = FileService.instance;

  final _studentId = TextEditingController();
  final _name = TextEditingController();
  final _dob = TextEditingController();
  final _birthRegNo = TextEditingController();
  final _roll = TextEditingController();
  final _previousSchool = TextEditingController();
  final _fatherName = TextEditingController();
  final _fatherNumber = TextEditingController();
  final _fatherOcc = TextEditingController();
  final _fatherNid = TextEditingController();
  final _motherName = TextEditingController();
  final _motherNumber = TextEditingController();
  final _motherOcc = TextEditingController();
  final _motherNid = TextEditingController();
  final _guardianName = TextEditingController();
  final _guardianNumber = TextEditingController();
  final _whatsapp = TextEditingController();
  final _imo = TextEditingController();
  final _email = TextEditingController();
  final _facebook = TextEditingController();
  final _instagram = TextEditingController();
  final _tiktok = TextEditingController();
  final _bkash = TextEditingController();
  final _rocket = TextEditingController();
  final _nogod = TextEditingController();
  final _presentAddr = TextEditingController();
  final _permanentAddr = TextEditingController();
  final _docNameController = TextEditingController();

  String? _gender;
  String? _bloodGroup;
  String? _religion;
  String? _className;
  String? _section;
  String? _group;
  String? _status = 'Active';
  String _admissionDate = '';

  String? _photoPath;
  final List<Map<String, dynamic>> _documents = [];

  bool _isEdit = false;
  bool _saving = false;

  final _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
  final _religions = ['ইসলাম', 'হিন্দু', 'খ্রিস্টান', 'বৌদ্ধ', 'অন্যান্য'];
  final _genders = ['Male', 'Female', 'Other'];
  final _classes = ['Play', 'Nursery', 'KG', 'Class 1', 'Class 2', 'Class 3', 'Class 4', 'Class 5', 'Class 6', 'Class 7', 'Class 8', 'Class 9', 'Class 10'];
  final _sections = ['A', 'B', 'C', 'D'];
  final _groupsList = ['সাধারণ', 'বিজ্ঞান', 'মানবিক', 'ব্যবসায় শিক্ষা'];

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _isEdit = true;
      final s = widget.existing!;
      _studentId.text = s['STUDENT_ID'] ?? '';
      _name.text = s['NAME'] ?? '';
      _dob.text = s['DOB'] ?? '';
      _birthRegNo.text = s['BIRTH_REG_NO'] ?? '';
      _roll.text = s['ROLL'] ?? '';
      _previousSchool.text = s['PREVIOUS_SCHOOL'] ?? '';
      _fatherName.text = s['FATHER_NAME'] ?? '';
      _fatherNumber.text = s['FATHER_NUMBER'] ?? '';
      _fatherOcc.text = s['FATHER_OCCUPATION'] ?? '';
      _fatherNid.text = s['FATHER_NID'] ?? '';
      _motherName.text = s['MOTHER_NAME'] ?? '';
      _motherNumber.text = s['MOTHER_NUMBER'] ?? '';
      _motherOcc.text = s['MOTHER_OCCUPATION'] ?? '';
      _motherNid.text = s['MOTHER_NID'] ?? '';
      _guardianName.text = s['GUARDIAN_NAME'] ?? '';
      _guardianNumber.text = s['GUARDIAN_NUMBER'] ?? '';
      _whatsapp.text = s['WHATSAPP_NUMBER'] ?? '';
      _imo.text = s['IMO_NUMBER'] ?? '';
      _email.text = s['EMAIL'] ?? '';
      _facebook.text = s['FACEBOOK_ID'] ?? '';
      _instagram.text = s['INSTAGRAM_ID'] ?? '';
      _tiktok.text = s['TIKTOK_ID'] ?? '';
      _bkash.text = s['BKASH_NUMBER'] ?? '';
      _rocket.text = s['ROCKET_NUMBER'] ?? '';
      _nogod.text = s['NOGOD_NUMBER'] ?? '';
      _presentAddr.text = s['PRESENT_ADDRESS'] ?? '';
      _permanentAddr.text = s['PERMANENT_ADDRESS'] ?? '';
      _gender = s['GENDER'];
      _bloodGroup = s['BLOOD_GROUP'];
      _religion = s['RELIGION'];
      _className = s['CLASS_NAME'];
      _section = s['SECTION'];
      _group = s['GROUP_NAME'];
      _status = s['STATUS'] ?? 'Active';
      _admissionDate = s['ADMISSION_DATE'] ?? '';
      _photoPath = s['PHOTO_PATH'];
      _loadDocuments();
    }
  }

  Future<void> _loadDocuments() async {
    final sid = _studentId.text.trim();
    if (sid.isEmpty) return;
    final docs = await _db.getDocuments('student', sid);
    if (!mounted) return;
    setState(() {
      _documents.clear();
      for (final d in docs) {
        _documents.add({
          'id': d['ID'],
          'doc_type': d['DOC_TYPE'],
          'file_path': d['FILE_PATH'],
          'file_name': d['FILE_NAME'],
        });
      }
    });
  }

  Future<void> _pickDate(TextEditingController c) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      c.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('গ্যালারি থেকে নিন'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('ক্যামেরা দিয়ে তুলুন'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(fromCamera: true);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPhoto({bool fromCamera = false}) async {
    try {
      final path = await _fileService.pickImage(fromCamera: fromCamera);
      if (path != null) {
        setState(() => _photoPath = path);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ছবি নিতে সমস্যা: $e')),
      );
    }
  }

  Future<void> _addDocument() async {
    try {
      final path = await _fileService.pickDocument();
      if (path == null) return;
      if (!mounted) return;
      _docNameController.clear();
      final name = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('ডকুমেন্টের নাম'),
          content: TextField(
            controller: _docNameController,
            decoration: const InputDecoration(
              hintText: 'যেমন: জন্ম নিবন্ধন, NID',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('বাতিল'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, _docNameController.text.trim()),
              child: const Text('যোগ করুন'),
            ),
          ],
        ),
      );
      if (name == null || name.isEmpty) return;
      setState(() {
        _documents.add({
          'doc_type': name,
          'file_path': path,
          'file_name': path.split('/').last,
        });
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ডকুমেন্ট যোগ করতে সমস্যা: $e')),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now().toIso8601String();
    final data = {
      'STUDENT_ID': _studentId.text.trim(),
      'NAME': _name.text.trim(),
      'PHOTO_PATH': _photoPath,
      'DOB': _dob.text.trim(),
      'GENDER': _gender,
      'BLOOD_GROUP': _bloodGroup,
      'RELIGION': _religion,
      'BIRTH_REG_NO': _birthRegNo.text.trim(),
      'CLASS_NAME': _className,
      'SECTION': _section,
      'ROLL': _roll.text.trim(),
      'GROUP_NAME': _group,
      'ADMISSION_DATE': _admissionDate,
      'PREVIOUS_SCHOOL': _previousSchool.text.trim(),
      'FATHER_NAME': _fatherName.text.trim(),
      'FATHER_NUMBER': _fatherNumber.text.trim(),
      'FATHER_OCCUPATION': _fatherOcc.text.trim(),
      'FATHER_NID': _fatherNid.text.trim(),
      'MOTHER_NAME': _motherName.text.trim(),
      'MOTHER_NUMBER': _motherNumber.text.trim(),
      'MOTHER_OCCUPATION': _motherOcc.text.trim(),
      'MOTHER_NID': _motherNid.text.trim(),
      'GUARDIAN_NAME': _guardianName.text.trim(),
      'GUARDIAN_NUMBER': _guardianNumber.text.trim(),
      'WHATSAPP_NUMBER': _whatsapp.text.trim(),
      'IMO_NUMBER': _imo.text.trim(),
      'EMAIL': _email.text.trim(),
      'FACEBOOK_ID': _facebook.text.trim(),
      'INSTAGRAM_ID': _instagram.text.trim(),
      'TIKTOK_ID': _tiktok.text.trim(),
      'BKASH_NUMBER': _bkash.text.trim(),
      'ROCKET_NUMBER': _rocket.text.trim(),
      'NOGOD_NUMBER': _nogod.text.trim(),
      'PRESENT_ADDRESS': _presentAddr.text.trim(),
      'PERMANENT_ADDRESS': _permanentAddr.text.trim(),
      'STATUS': _status,
      'UPDATED_AT': now,
      'IS_DIRTY': 1,
    };

    try {
      if (_isEdit) {
        await _db.updateStudent(data);
      } else {
        await _db.insertStudent(data);
      }

      final sid = _studentId.text.trim();
      final existingDocs = await _db.getDocuments('student', sid);
      for (final d in existingDocs) {
        await _db.deleteDocument(d['ID'] as int);
      }
      for (final d in _documents) {
        await _db.insertDocument({
          'OWNER_TYPE': 'student',
          'OWNER_ID': sid,
          'DOC_TYPE': d['doc_type'],
          'FILE_PATH': d['file_path'],
          'FILE_NAME': d['file_name'],
          'UPDATED_AT': now,
          'IS_DIRTY': 1,
        });
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => _saving = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('সেভ করতে সমস্যা: $e')),
      );
    }
  }

  @override
  void dispose() {
    _studentId.dispose();
    _name.dispose();
    _dob.dispose();
    _birthRegNo.dispose();
    _roll.dispose();
    _previousSchool.dispose();
    _fatherName.dispose();
    _fatherNumber.dispose();
    _fatherOcc.dispose();
    _fatherNid.dispose();
    _motherName.dispose();
    _motherNumber.dispose();
    _motherOcc.dispose();
    _motherNid.dispose();
    _guardianName.dispose();
    _guardianNumber.dispose();
    _whatsapp.dispose();
    _imo.dispose();
    _email.dispose();
    _facebook.dispose();
    _instagram.dispose();
    _tiktok.dispose();
    _bkash.dispose();
    _rocket.dispose();
    _nogod.dispose();
    _presentAddr.dispose();
    _permanentAddr.dispose();
    _docNameController.dispose();
    super.dispose();
  }

  Widget _field(String label, TextEditingController c, {String? hint, TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: c,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }

  Widget _dropdown(String label, String? value, List<String> items, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DropdownButtonFormField<String>(
        value: value,
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 6),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Colors.indigo.shade700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'ছাত্র এডিট' : 'নতুন ছাত্র'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ===== ছবি =====
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.indigo.shade100,
                    backgroundImage: _photoPath != null && File(_photoPath!).existsSync()
                        ? FileImage(File(_photoPath!))
                        : null,
                    child: _photoPath == null || !File(_photoPath!).existsSync()
                        ? Icon(Icons.person, size: 55, color: Colors.indigo.shade400)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _showPhotoOptions,
                      child: const CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.indigo,
                        child: Icon(Icons.camera_alt, size: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_photoPath != null)
              Center(
                child: TextButton(
                  onPressed: () => setState(() => _photoPath = null),
                  child: const Text('ছবি মুছুন', style: TextStyle(color: Colors.red)),
                ),
              ),

            // ===== মৌলিক তথ্য =====
            _sectionTitle('মৌলিক তথ্য'),
            _field('Student ID *', _studentId, hint: 'যেমন: STU001'),
            _field('নাম *', _name),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: TextFormField(
                controller: _dob,
                readOnly: true,
                onTap: () => _pickDate(_dob),
                decoration: InputDecoration(
                  labelText: 'জন্ম তারিখ',
                  hintText: 'yyyy-mm-dd',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            _dropdown('লিঙ্গ', _gender, _genders, (v) => setState(() => _gender = v)),
            _dropdown('রক্তের গ্রুপ', _bloodGroup, _bloodGroups, (v) => setState(() => _bloodGroup = v)),
            _dropdown('ধর্ম', _religion, _religions, (v) => setState(() => _religion = v)),
            _field('জন্ম নিবন্ধন নম্বর', _birthRegNo),

            // ===== একাডেমিক =====
            _sectionTitle('একাডেমিক তথ্য'),
            _dropdown('ক্লাস', _className, _classes, (v) => setState(() => _className = v)),
            _dropdown('শাখা (Section)', _section, _sections, (v) => setState(() => _section = v)),
            _field('রোল', _roll, keyboard: TextInputType.number),
            _dropdown('গ্রুপ', _group, _groupsList, (v) => setState(() => _group = v)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: TextFormField(
                controller: TextEditingController(text: _admissionDate),
                readOnly: true,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => _admissionDate = DateFormat('yyyy-MM-dd').format(picked));
                  }
                },
                decoration: InputDecoration(
                  labelText: 'ভর্তির তারিখ',
                  prefixIcon: const Icon(Icons.event),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            _field('পূর্ববর্তী স্কুল', _previousSchool),

            // ===== পারিবারিক =====
            _sectionTitle('পারিবারিক তথ্য'),
            _field('পিতার নাম', _fatherName),
            _field('পিতার নম্বর', _fatherNumber, keyboard: TextInputType.phone),
            _field('পিতার পেশা', _fatherOcc),
            _field('পিতার NID', _fatherNid, keyboard: TextInputType.number),
            _field('মাতার নাম', _motherName),
            _field('মাতার নম্বর', _motherNumber, keyboard: TextInputType.phone),
            _field('মাতার পেশা', _motherOcc),
            _field('মাতার NID', _motherNid, keyboard: TextInputType.number),
            _field('অভিভাবকের নাম', _guardianName),
            _field('অভিভাবকের নম্বর', _guardianNumber, keyboard: TextInputType.phone),

            // ===== যোগাযোগ =====
            _sectionTitle('যোগাযোগ'),
            _field('WhatsApp নম্বর', _whatsapp, keyboard: TextInputType.phone),
            _field('Imo নম্বর', _imo, keyboard: TextInputType.phone),
            _field('ইমেইল', _email, keyboard: TextInputType.emailAddress),
            _field('Facebook ID', _facebook),
            _field('Instagram ID', _instagram),
            _field('TikTok ID', _tiktok),

            // ===== আর্থিক ও ঠিকানা =====
            _sectionTitle('আর্থিক ও ঠিকানা'),
            _field('Bkash নম্বর', _bkash, keyboard: TextInputType.phone),
            _field('Rocket নম্বর', _rocket, keyboard: TextInputType.phone),
            _field('Nagad নম্বর', _nogod, keyboard: TextInputType.phone),
            _field('বর্তমান ঠিকানা', _presentAddr),
            _field('স্থায়ী ঠিকানা', _permanentAddr),
            _dropdown('স্ট্যাটাস', _status, ['Active', 'Inactive'], (v) => setState(() => _status = v)),

            // ===== ডকুমেন্ট =====
            _sectionTitle('ডকুমেন্টসমূহ'),
            if (_documents.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'কোনো ডকুমেন্ট যোগ করা হয়নি',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            ..._documents.map((d) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.description, color: Colors.indigo),
                    title: Text(d['doc_type'] ?? ''),
                    subtitle: Text(d['file_name'] ?? ''),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => setState(() => _documents.remove(d)),
                    ),
                  ),
                )),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _addDocument,
              icon: const Icon(Icons.attach_file),
              label: const Text('ডকুমেন্ট যোগ করুন'),
            ),

            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.save),
                label: Text(_isEdit ? 'আপডেট করুন' : 'সেভ করুন', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}