import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('school_management.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // ================= STUDENTS টেবিল =================
    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        photo_path TEXT,
        dob TEXT,
        gender TEXT,
        blood_group TEXT,
        religion TEXT,
        birth_reg_no TEXT,
        class_name TEXT,
        section TEXT,
        roll TEXT,
        group_name TEXT,
        admission_date TEXT,
        previous_school TEXT,
        father_name TEXT,
        father_number TEXT,
        father_occupation TEXT,
        father_nid TEXT,
        mother_name TEXT,
        mother_number TEXT,
        mother_occupation TEXT,
        mother_nid TEXT,
        guardian_name TEXT,
        guardian_number TEXT,
        whatsapp_number TEXT,
        imo_number TEXT,
        email TEXT,
        facebook_id TEXT,
        instagram_id TEXT,
        tiktok_id TEXT,
        bkash_number TEXT,
        rocket_number TEXT,
        nogod_number TEXT,
        present_address TEXT,
        permanent_address TEXT,
        status TEXT DEFAULT 'Active',
        updated_at TEXT NOT NULL,
        is_dirty INTEGER DEFAULT 1
      )
    ''');

    // ================= TEACHERS টেবিল =================
    await db.execute('''
      CREATE TABLE teachers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        teacher_id TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        photo_path TEXT,
        dob TEXT,
        gender TEXT,
        blood_group TEXT,
        nid_no TEXT,
        marital_status TEXT,
        designation TEXT,
        subjects TEXT,
        class_teacher_of TEXT,
        joining_date TEXT,
        qualification TEXT,
        experience TEXT,
        phone_number TEXT,
        whatsapp_number TEXT,
        imo_number TEXT,
        email TEXT,
        facebook_id TEXT,
        instagram_id TEXT,
        tiktok_id TEXT,
        bkash_number TEXT,
        rocket_number TEXT,
        nogod_number TEXT,
        present_address TEXT,
        permanent_address TEXT,
        bank_account_number TEXT,
        status TEXT DEFAULT 'Active',
        updated_at TEXT NOT NULL,
        is_dirty INTEGER DEFAULT 1
      )
    ''');
  }

  // ================= STUDENT CRUD =================
  Future<int> insertStudent(Map<String, dynamic> row) async {
    final db = await database;
    return db.insert('students', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getAllStudents() async {
    final db = await database;
    return db.query('students', orderBy: 'name ASC');
  }

  Future<List<Map<String, dynamic>>> searchStudents(String query) async {
    final db = await database;
    return db.query(
      'students',
      where: 'name LIKE ? OR student_id LIKE ? OR class_name LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
  }

  Future<Map<String, dynamic>?> getStudentById(String studentId) async {
    final db = await database;
    final rows = await db.query(
      'students',
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, dynamic>?> findStudentByNameOrId(String input) async {
    final db = await database;
    final rows = await db.query(
      'students',
      where: 'LOWER(student_id) = ? OR LOWER(name) = ?',
      whereArgs: [input.toLowerCase(), input.toLowerCase()],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> updateStudent(Map<String, dynamic> row) async {
    final db = await database;
    return db.update(
      'students',
      row,
      where: 'student_id = ?',
      whereArgs: [row['student_id']],
    );
  }

  Future<int> deleteStudent(String studentId) async {
    final db = await database;
    return db.delete('students', where: 'student_id = ?', whereArgs: [studentId]);
  }

  Future<int> countStudents({String? status}) async {
    final db = await database;
    final result = status == null
        ? await db.rawQuery('SELECT COUNT(*) as c FROM students')
        : await db.rawQuery('SELECT COUNT(*) as c FROM students WHERE status = ?', [status]);
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ================= TEACHER CRUD =================
  Future<int> insertTeacher(Map<String, dynamic> row) async {
    final db = await database;
    return db.insert('teachers', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getAllTeachers() async {
    final db = await database;
    return db.query('teachers', orderBy: 'name ASC');
  }

  Future<List<Map<String, dynamic>>> searchTeachers(String query) async {
    final db = await database;
    return db.query(
      'teachers',
      where: 'name LIKE ? OR teacher_id LIKE ? OR designation LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
  }

  Future<Map<String, dynamic>?> getTeacherById(String teacherId) async {
    final db = await database;
    final rows = await db.query(
      'teachers',
      where: 'teacher_id = ?',
      whereArgs: [teacherId],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, dynamic>?> findTeacherByNameOrId(String input) async {
    final db = await database;
    final rows = await db.query(
      'teachers',
      where: 'LOWER(teacher_id) = ? OR LOWER(name) = ?',
      whereArgs: [input.toLowerCase(), input.toLowerCase()],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> updateTeacher(Map<String, dynamic> row) async {
    final db = await database;
    return db.update(
      'teachers',
      row,
      where: 'teacher_id = ?',
      whereArgs: [row['teacher_id']],
    );
  }

  Future<int> deleteTeacher(String teacherId) async {
    final db = await database;
    return db.delete('teachers', where: 'teacher_id = ?', whereArgs: [teacherId]);
  }

  Future<int> countTeachers({String? status}) async {
    final db = await database;
    final result = status == null
        ? await db.rawQuery('SELECT COUNT(*) as c FROM teachers')
        : await db.rawQuery('SELECT COUNT(*) as c FROM teachers WHERE status = ?', [status]);
    return Sqflite.firstIntValue(result) ?? 0;
  }
}