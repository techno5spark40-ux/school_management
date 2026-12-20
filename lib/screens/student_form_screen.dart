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
  final _fatherOcc = TextEditingController();
  final _motherName = TextEditingController();
  final _motherOcc = TextEditingController();
  final _parentsNid = TextEditingController();
  final _localGuardian = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _email = TextEditingController();
  final _facebook = TextEditingController();
  final _presentAddr = TextEditingController();
  final _permanentAddr = TextEditingController();
  final _emergency = TextEditingController();
  final _health = TextEditingController();
  final _transport = TextEditingController();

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
      _fatherOcc.text = s['father_occupation'] ?? '';
      _motherName.text = s['mother_name'] ?? '';
      _motherOcc.text = s['mother_occupation'] ?? '';
      _parentsNid.text = s['parents_nid'] ?? '';
      _localGuardian.text = s['local_guardian'] ?? '';
      _phone.text = s['phone'] ?? '';
      _whatsapp.text = s['whatsapp'] ?? '';
      _email.text = s['email'] ?? '';
      _facebook.text = s['facebook_id'] ?? '';
      _presentAddr.text = s['present_address'] ?? '';
      _permanentAddr.text = s['permanent_address'] ?? '';
      _emergency.text = s['emergency_contact'] ?? '';
      _health.text = s['health_issue'] ?? '';
      _transport.text = s['transport'] ?? '';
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

  Future<void> _pickDate(TextEditingController c, {bool isAdmission = false}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      final formatted = DateFormat('yyyy-MM-dd').format(picked);
      setState(() {
        c.text = formatted;
        if (isAdmission) _admissionDate = formatted;
      });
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
      'father_occupation': _fatherOcc.text.trim(),
      'mother_name': _motherName.text.trim(),
      'mother_occupation': _motherOcc.text.trim(),
      'parents_nid': _parentsNid.text.trim(),
      'local_guardian': _localGuardian.text.trim(),
      'phone': _phone.text.trim(),
      'whatsapp': _whatsapp.text.trim(),
      'email': _email.text.trim(),
      'facebook_id': _facebook.text.trim(),
      'present_address': _presentAddr.text.trim(),
      'permanent_address': _permanentAddr.text.trim(),
      'emergency_contact': _emergency.text.trim(),
      'health_issue': _health.text.trim(),
      'transport': _transport.text.trim(),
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
    _fatherOcc.dispose();
    _motherName.dispose();
    _motherOcc.dispose();
    _parentsNid.dispose();
    _localGuardian.dispose();
    _phone.dispose();
    _whatsapp.dispose();
    _email.dispose();
    _facebook.dispose();
    _presentAddr.dispose();
    _permanentAddr.dispose();
    _emergency.dispose();
    _health.dispose();
    _transport.dispose();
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

  Widget _dropdown(String label, String? value, List<String> items, ValueChanged<String?> onChanged, {bool required = false}) {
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
        validator: required ? (v) => v == null ? '$label নির্বাচন করুন' : null : null,
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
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
            _field('Student ID *', _studentId, hint: 'যেমন: STU001', keyboard: TextInputType.text),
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
            _field('পিতার পেশা', _fatherOcc),
            _field('মাতার নাম', _motherName),
            _field('মাতার পেশা', _motherOcc),
            _field('পিতা-মাতার NID', _parentsNid, keyboard: TextInputType.number),
            _field('স্থানীয় অভিভাবক', _localGuardian),

            // ===== যোগাযোগ =====
            _sectionTitle('যোগাযোগ'),
            _field('ফোন', _phone, keyboard: TextInputType.phone),
            _field('WhatsApp', _whatsapp, keyboard: TextInputType.phone),
            _field('ইমেইল', _email, keyboard: TextInputType.emailAddress),
            _field('Facebook ID', _facebook),
            _field('বর্তমান ঠিকানা', _presentAddr),
            _field('স্থায়ী ঠিকানা', _permanentAddr),
            _field('ইমার্জেন্সি কন্ট্যাক্ট', _emergency, keyboard: TextInputType.phone),

            // ===== অন্যান্য =====
            _sectionTitle('অন্যান্য'),
            _field('স্বাস্থ্য সমস্যা (যদি থাকে)', _health),
            _field('যাতায়াত', _transport, hint: 'যেমন: স্কুল বাস, নিজস্ব'),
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