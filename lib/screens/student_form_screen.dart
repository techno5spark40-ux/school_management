import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';

class StudentFormScreen extends StatefulWidget {
  final Map<String, dynamic>? existing;
  const StudentFormScreen({super.key, this.existing});

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseHelper.instance;

  // Controllers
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

  String? _gender;
  String? _bloodGroup;
  String? _religion;
  String? _className;
  String? _section;
  String? _group;
  String? _status = 'Active';
  String _admissionDate = '';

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
      _studentId.text = s['student_id'] ?? '';
      _name.text = s['name'] ?? '';
      _dob.text = s['dob'] ?? '';
      _birthRegNo.text = s['birth_reg_no'] ?? '';
      _roll.text = s['roll'] ?? '';
      _previousSchool.text = s['previous_school'] ?? '';
      _fatherName.text = s['father_name'] ?? '';
      _fatherNumber.text = s['father_number'] ?? '';
      _fatherOcc.text = s['father_occupation'] ?? '';
      _fatherNid.text = s['father_nid'] ?? '';
      _motherName.text = s['mother_name'] ?? '';
      _motherNumber.text = s['mother_number'] ?? '';
      _motherOcc.text = s['mother_occupation'] ?? '';
      _motherNid.text = s['mother_nid'] ?? '';
      _guardianName.text = s['guardian_name'] ?? '';
      _guardianNumber.text = s['guardian_number'] ?? '';
      _whatsapp.text = s['whatsapp_number'] ?? '';
      _imo.text = s['imo_number'] ?? '';
      _email.text = s['email'] ?? '';
      _facebook.text = s['facebook_id'] ?? '';
      _instagram.text = s['instagram_id'] ?? '';
      _tiktok.text = s['tiktok_id'] ?? '';
      _bkash.text = s['bkash_number'] ?? '';
      _rocket.text = s['rocket_number'] ?? '';
      _nogod.text = s['nogod_number'] ?? '';
      _presentAddr.text = s['present_address'] ?? '';
      _permanentAddr.text = s['permanent_address'] ?? '';
      _gender = s['gender'];
      _bloodGroup = s['blood_group'];
      _religion = s['religion'];
      _className = s['class_name'];
      _section = s['section'];
      _group = s['group_name'];
      _status = s['status'] ?? 'Active';
      _admissionDate = s['admission_date'] ?? '';
    }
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final now = DateTime.now().toIso8601String();
    final data = {
      'student_id': _studentId.text.trim(),
      'name': _name.text.trim(),
      'dob': _dob.text.trim(),
      'gender': _gender,
      'blood_group': _bloodGroup,
      'religion': _religion,
      'birth_reg_no': _birthRegNo.text.trim(),
      'class_name': _className,
      'section': _section,
      'roll': _roll.text.trim(),
      'group_name': _group,
      'admission_date': _admissionDate,
      'previous_school': _previousSchool.text.trim(),
      'father_name': _fatherName.text.trim(),
      'father_number': _fatherNumber.text.trim(),
      'father_occupation': _fatherOcc.text.trim(),
      'father_nid': _fatherNid.text.trim(),
      'mother_name': _motherName.text.trim(),
      'mother_number': _motherNumber.text.trim(),
      'mother_occupation': _motherOcc.text.trim(),
      'mother_nid': _motherNid.text.trim(),
      'guardian_name': _guardianName.text.trim(),
      'guardian_number': _guardianNumber.text.trim(),
      'whatsapp_number': _whatsapp.text.trim(),
      'imo_number': _imo.text.trim(),
      'email': _email.text.trim(),
      'facebook_id': _facebook.text.trim(),
      'instagram_id': _instagram.text.trim(),
      'tiktok_id': _tiktok.text.trim(),
      'bkash_number': _bkash.text.trim(),
      'rocket_number': _rocket.text.trim(),
      'nogod_number': _nogod.text.trim(),
      'present_address': _presentAddr.text.trim(),
      'permanent_address': _permanentAddr.text.trim(),
      'status': _status,
      'updated_at': now,
      'is_dirty': 1,
    };

    try {
      if (_isEdit) {
        await _db.updateStudent(data);
      } else {
        await _db.insertStudent(data);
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

            // ===== পারিবারিক তথ্য =====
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