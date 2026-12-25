import 'package:flutter/foundation.dart';

import '../data/student_data.dart';
import '../models/student.dart';
import '../services/profile_storage.dart';

class ProfileStore extends ChangeNotifier {
  ProfileStore(this._storage);

  final ProfileStorage _storage;
  Student _student = defaultStudent;
  bool _isDarkMode = false;

  Student get student => _student;

  bool get isDarkMode => _isDarkMode;

  Future<void> load() async {
    _student = await _storage.loadStudent() ?? defaultStudent;
    _isDarkMode = await _storage.loadDarkMode();
    notifyListeners();
  }

  Future<void> updateStudent(Student student) async {
    _student = student;
    notifyListeners();
    await _storage.saveStudent(student);
  }

  Future<void> setDarkMode(bool isDarkMode) async {
    _isDarkMode = isDarkMode;
    notifyListeners();
    await _storage.saveDarkMode(isDarkMode);
  }
}
