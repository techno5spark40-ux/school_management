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
      CREATE TABLE STUDENTS (
        ID INTEGER PRIMARY KEY AUTOINCREMENT,
        STUDENT_ID TEXT UNIQUE NOT NULL,
        NAME TEXT NOT NULL,
        PHOTO_PATH TEXT,
        DOB TEXT,
        GENDER TEXT,
        BLOOD_GROUP TEXT,
        RELIGION TEXT,
        BIRTH_REG_NO TEXT,
        CLASS_NAME TEXT,
        SECTION TEXT,
        ROLL TEXT,
        GROUP_NAME TEXT,
        ADMISSION_DATE TEXT,
        PREVIOUS_SCHOOL TEXT,
        FATHER_NAME TEXT,
        FATHER_NUMBER TEXT,
        FATHER_OCCUPATION TEXT,
        FATHER_NID TEXT,
        MOTHER_NAME TEXT,
        MOTHER_NUMBER TEXT,
        MOTHER_OCCUPATION TEXT,
        MOTHER_NID TEXT,
        GUARDIAN_NAME TEXT,
        GUARDIAN_NUMBER TEXT,
        WHATSAPP_NUMBER TEXT,
        IMO_NUMBER TEXT,
        EMAIL TEXT,
        FACEBOOK_ID TEXT,
        INSTAGRAM_ID TEXT,
        TIKTOK_ID TEXT,
        BKASH_NUMBER TEXT,
        ROCKET_NUMBER TEXT,
        NOGOD_NUMBER TEXT,
        PRESENT_ADDRESS TEXT,
        PERMANENT_ADDRESS TEXT,
        STATUS TEXT DEFAULT 'Active',
        UPDATED_AT TEXT NOT NULL,
        IS_DIRTY INTEGER DEFAULT 1
      )
    ''');

    // ================= TEACHERS টেবিল =================
    await db.execute('''
      CREATE TABLE TEACHERS (
        ID INTEGER PRIMARY KEY AUTOINCREMENT,
        TEACHER_ID TEXT UNIQUE NOT NULL,
        NAME TEXT NOT NULL,
        PHOTO_PATH TEXT,
        DOB TEXT,
        GENDER TEXT,
        BLOOD_GROUP TEXT,
        NID_NO TEXT,
        MARITAL_STATUS TEXT,
        DESIGNATION TEXT,
        SUBJECTS TEXT,
        CLASS_TEACHER_OF TEXT,
        JOINING_DATE TEXT,
        QUALIFICATION TEXT,
        EXPERIENCE TEXT,
        PHONE_NUMBER TEXT,
        WHATSAPP_NUMBER TEXT,
        IMO_NUMBER TEXT,
        EMAIL TEXT,
        FACEBOOK_ID TEXT,
        INSTAGRAM_ID TEXT,
        TIKTOK_ID TEXT,
        BKASH_NUMBER TEXT,
        ROCKET_NUMBER TEXT,
        NOGOD_NUMBER TEXT,
        PRESENT_ADDRESS TEXT,
        PERMANENT_ADDRESS TEXT,
        BANK_ACCOUNT_NUMBER TEXT,
        STATUS TEXT DEFAULT 'Active',
        UPDATED_AT TEXT NOT NULL,
        IS_DIRTY INTEGER DEFAULT 1
      )
    ''');
  }

  // ================= STUDENT CRUD =================
  Future<int> insertStudent(Map<String, dynamic> row) async {
    final db = await database;
    return db.insert('STUDENTS', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getAllStudents() async {
    final db = await database;
    return db.query('STUDENTS', orderBy: 'NAME ASC');
  }

  Future<List<Map<String, dynamic>>> searchStudents(String query) async {
    final db = await database;
    return db.query(
      'STUDENTS',
      where: 'NAME LIKE ? OR STUDENT_ID LIKE ? OR CLASS_NAME LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'NAME ASC',
    );
  }

  Future<Map<String, dynamic>?> getStudentById(String studentId) async {
    final db = await database;
    final rows = await db.query(
      'STUDENTS',
      where: 'STUDENT_ID = ?',
      whereArgs: [studentId],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, dynamic>?> findStudentByNameOrId(String input) async {
    final db = await database;
    final rows = await db.query(
      'STUDENTS',
      where: 'LOWER(STUDENT_ID) = ? OR LOWER(NAME) = ?',
      whereArgs: [input.toLowerCase(), input.toLowerCase()],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> updateStudent(Map<String, dynamic> row) async {
    final db = await database;
    return db.update(
      'STUDENTS',
      row,
      where: 'STUDENT_ID = ?',
      whereArgs: [row['STUDENT_ID']],
    );
  }

  Future<int> deleteStudent(String studentId) async {
    final db = await database;
    return db.delete('STUDENTS', where: 'STUDENT_ID = ?', whereArgs: [studentId]);
  }

  Future<int> countStudents({String? status}) async {
    final db = await database;
    final result = status == null
        ? await db.rawQuery('SELECT COUNT(*) as c FROM STUDENTS')
        : await db.rawQuery('SELECT COUNT(*) as c FROM STUDENTS WHERE STATUS = ?', [status]);
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ================= TEACHER CRUD =================
  Future<int> insertTeacher(Map<String, dynamic> row) async {
    final db = await database;
    return db.insert('TEACHERS', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getAllTeachers() async {
    final db = await database;
    return db.query('TEACHERS', orderBy: 'NAME ASC');
  }

  Future<List<Map<String, dynamic>>> searchTeachers(String query) async {
    final db = await database;
    return db.query(
      'TEACHERS',
      where: 'NAME LIKE ? OR TEACHER_ID LIKE ? OR DESIGNATION LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'NAME ASC',
    );
  }

  Future<Map<String, dynamic>?> getTeacherById(String teacherId) async {
    final db = await database;
    final rows = await db.query(
      'TEACHERS',
      where: 'TEACHER_ID = ?',
      whereArgs: [teacherId],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, dynamic>?> findTeacherByNameOrId(String input) async {
    final db = await database;
    final rows = await db.query(
      'TEACHERS',
      where: 'LOWER(TEACHER_ID) = ? OR LOWER(NAME) = ?',
      whereArgs: [input.toLowerCase(), input.toLowerCase()],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> updateTeacher(Map<String, dynamic> row) async {
    final db = await database;
    return db.update(
      'TEACHERS',
      row,
      where: 'TEACHER_ID = ?',
      whereArgs: [row['TEACHER_ID']],
    );
  }

  Future<int> deleteTeacher(String teacherId) async {
    final db = await database;
    return db.delete('TEACHERS', where: 'TEACHER_ID = ?', whereArgs: [teacherId]);
  }

  Future<int> countTeachers({String? status}) async {
    final db = await database;
    final result = status == null
        ? await db.rawQuery('SELECT COUNT(*) as c FROM TEACHERS')
        : await db.rawQuery('SELECT COUNT(*) as c FROM TEACHERS WHERE STATUS = ?', [status]);
    return Sqflite.firstIntValue(result) ?? 0;
  }
}