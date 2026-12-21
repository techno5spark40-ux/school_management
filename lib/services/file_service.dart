import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';

class FileService {
  static final FileService instance = FileService._();
  FileService._();

  final ImagePicker _picker = ImagePicker();

  Future<Directory> _appDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'school_files'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<String?> pickImage({bool fromCamera = false}) async {
    final XFile? picked = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 1200,
    );
    if (picked == null) return null;
    return _copyToAppDir(picked.path, prefix: 'img');
  }

  Future<String?> pickDocument() async {
    final XFile? picked = await _picker.pickMedia();
    if (picked == null) return null;
    return _copyToAppDir(picked.path, prefix: 'doc');
  }

  Future<String> _copyToAppDir(String sourcePath, {String prefix = 'file'}) async {
    final dir = await _appDir();
    final ext = p.extension(sourcePath);
    final name = '${prefix}_${DateTime.now().millisecondsSinceEpoch}$ext';
    final destPath = p.join(dir.path, name);
    final copied = await File(sourcePath).copy(destPath);
    return copied.path;
  }

  Future<void> deleteFile(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}