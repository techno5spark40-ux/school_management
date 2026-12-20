import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';

class TeacherFormScreen extends StatefulWidget {
  final Map<String, dynamic>? existing;
  const TeacherFormScreen({super.key, this.existing});

  @override
  State<TeacherFormScreen> createState() => _TeacherFormScreenState();
}

class _TeacherFormScreenState extends State<TeacherFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseHelper.instance;

  // Controllers
  final _teacherId = TextEditingController();
  final _name = TextEditingController();
  final _dob = TextEditingController();
  final _nidNo = TextEditingController();
  final _designation = TextEditingController();
  final _subjects = TextEditingController();
  final _classTeacherOf = TextEditingController();
  final _qualification = TextEditingController();
  final _experience = TextEditingController();
  final _phoneNumber = TextEditingController();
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
  final _bankAccount = TextEditingController();

  String? _gender;
  String? _bloodGroup;
  String? _maritalStatus;
  String? _status = 'Active';
  String _joiningDate = '';

  bool _isEdit = false;
  bool _saving = false;

  final _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
  final _genders = ['Male', 'Female', 'Other'];
  final _maritalStatuses = ['অবিবাহিত', 'বিবাহিত', 'তালাকপ্রাপ্ত', 'বিধবা/বিপত্নীক'];

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _isEdit = true;
      final t = widget.existing!;
      _teacherId.text = t['TEACHER_ID'] ?? '';
      _name.text = t['NAME'] ?? '';
      _dob.text = t['DOB'] ?? '';
      _nidNo.text = t['NID_NO'] ?? '';
      _designation.text = t['DESIGNATION'] ?? '';
      _subjects.text = t['SUBJECTS'] ?? '';
      _classTeacherOf.text = t['CLASS_TEACHER_OF'] ?? '';
      _qualification.text = t['QUALIFICATION'] ?? '';
      _experience.text = t['EXPERIENCE'] ?? '';
      _phoneNumber.text = t['PHONE_NUMBER'] ?? '';
      _whatsapp.text = t['WHATSAPP_NUMBER'] ?? '';
      _imo.text = t['IMO_NUMBER'] ?? '';
      _email.text = t['EMAIL'] ?? '';
      _facebook.text = t['FACEBOOK_ID'] ?? '';
      _instagram.text = t['INSTAGRAM_ID'] ?? '';
      _tiktok.text = t['TIKTOK_ID'] ?? '';
      _bkash.text = t['BKASH_NUMBER'] ?? '';
      _rocket.text = t['ROCKET_NUMBER'] ?? '';
      _nogod.text = t['NOGOD_NUMBER'] ?? '';
      _presentAddr.text = t['PRESENT_ADDRESS'] ?? '';
      _permanentAddr.text = t['PERMANENT_ADDRESS'] ?? '';
      _bankAccount.text = t['BANK_ACCOUNT_NUMBER'] ?? '';
      _gender = t['GENDER'];
      _bloodGroup = t['BLOOD_GROUP'];
      _maritalStatus = t['MARITAL_STATUS'];
      _status = t['STATUS'] ?? 'Active';
      _joiningDate = t['JOINING_DATE'] ?? '';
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
      'TEACHER_ID': _teacherId.text.trim(),
      'NAME': _name.text.trim(),
      'DOB': _dob.text.trim(),
      'GENDER': _gender,
      'BLOOD_GROUP': _bloodGroup,
      'NID_NO': _nidNo.text.trim(),
      'MARITAL_STATUS': _maritalStatus,
      'DESIGNATION': _designation.text.trim(),
      'SUBJECTS': _subjects.text.trim(),
      'CLASS_TEACHER_OF': _classTeacherOf.text.trim(),
      'JOINING_DATE': _joiningDate,
      'QUALIFICATION': _qualification.text.trim(),
      'EXPERIENCE': _experience.text.trim(),
      'PHONE_NUMBER': _phoneNumber.text.trim(),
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
      'BANK_ACCOUNT_NUMBER': _bankAccount.text.trim(),
      'STATUS': _status,
      'UPDATED_AT': now,
      'IS_DIRTY': 1,
    };

    try {
      if (_isEdit) {
        await _db.updateTeacher(data);
      } else {
        await _db.insertTeacher(data);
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
    _teacherId.dispose();
    _name.dispose();
    _dob.dispose();
    _nidNo.dispose();
    _designation.dispose();
    _subjects.dispose();
    _classTeacherOf.dispose();
    _qualification.dispose();
    _experience.dispose();
    _phoneNumber.dispose();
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
    _bankAccount.dispose();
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
        title: Text(_isEdit ? 'শিক্ষক এডিট' : 'নতুন শিক্ষক'),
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
            _field('Teacher ID *', _teacherId, hint: 'যেমন: TCH001'),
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
            _field('NID নম্বর', _nidNo, keyboard: TextInputType.number),
            _dropdown('বৈবাহিক অবস্থা', _maritalStatus, _maritalStatuses, (v) => setState(() => _maritalStatus = v)),

            // ===== পেশাগত তথ্য =====
            _sectionTitle('পেশাগত তথ্য'),
            _field('পদবি (Designation)', _designation, hint: 'যেমন: সহকারী শিক্ষক'),
            _field('বিষয়সমূহ (Subjects)', _subjects, hint: 'যেমন: গণিত, ইংরেজি'),
            _field('ক্লাস টিচার অফ', _classTeacherOf, hint: 'যেমন: Class 6 A'),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: TextFormField(
                controller: TextEditingController(text: _joiningDate),
                readOnly: true,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(1990),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => _joiningDate = DateFormat('yyyy-MM-dd').format(picked));
                  }
                },
                decoration: InputDecoration(
                  labelText: 'যোগদানের তারিখ',
                  prefixIcon: const Icon(Icons.event),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            _field('শিক্ষাগত যোগ্যতা', _qualification, hint: 'যেমন: B.Ed, M.A'),
            _field('অভিজ্ঞতা', _experience, hint: 'যেমন: 5 বছর'),

            // ===== যোগাযোগ =====
            _sectionTitle('যোগাযোগ'),
            _field('ফোন নম্বর', _phoneNumber, keyboard: TextInputType.phone),
            _field('WhatsApp নম্বর', _whatsapp, keyboard: TextInputType.phone),
            _field('Imo নম্বর', _imo, keyboard: TextInputType.phone),
            _field('ইমেইল', _email, keyboard: TextInputType.emailAddress),
            _field('Facebook ID', _facebook),
            _field('Instagram ID', _instagram),
            _field('TikTok ID', _tiktok),

            // ===== আর্থিক =====
            _sectionTitle('আর্থিক তথ্য'),
            _field('Bkash নম্বর', _bkash, keyboard: TextInputType.phone),
            _field('Rocket নম্বর', _rocket, keyboard: TextInputType.phone),
            _field('Nagad নম্বর', _nogod, keyboard: TextInputType.phone),
            _field('ব্যাংক অ্যাকাউন্ট নম্বর', _bankAccount),

            // ===== ঠিকানা ও স্ট্যাটাস =====
            _sectionTitle('ঠিকানা ও স্ট্যাটাস'),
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