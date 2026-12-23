import 'package:flutter/foundation.dart';
import '../models/course.dart';
import '../repositories/course_repository.dart';

class CourseProvider extends ChangeNotifier {
  final CourseRepository repository;

  CourseProvider(this.repository);

  List<Course> courses = [];
  final Map<String, dynamic> student = const {
    'nim': '2415051060',
    'name': 'Marcellino Juventa Kurniantara',
    'program': 'Pendidikan Teknik Informatika',
  };
  bool isLoading = false;
  String? error;

  final Set<String> favorites = {};

  int get favoriteCount => favorites.length;

  bool isFavorite(String code) => favorites.contains(code);

  Future<void> loadCourses() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      courses = await repository.getCourses();
    } catch (e) {
      error = _formatError(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _formatError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Failed host lookup')) {
      return 'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.';
    }
    if (msg.contains('42501') || msg.contains('permission denied')) {
      return 'Akses ditolak oleh kebijakan database/RLS (42501).';
    }
    if (msg.contains('FormatException') || msg.contains('type \'Null\'')) {
      return 'Format data dari server tidak sesuai dengan model Course.';
    }
    return msg;
  }

  Future<void> addCourse(Course course) async {
    await repository.createCourse(course);
    await loadCourses();
  }

  Future<void> editCourse(int id, Course course) async {
    await repository.updateCourse(id, course);
    await loadCourses();
  }

  Future<void> removeCourse(int id, String code) async {
    await repository.deleteCourse(id);
    favorites.remove(code);
    await loadCourses();
  }

  void toggleFavorite(String code) {
    if (favorites.contains(code)) {
      favorites.remove(code);
    } else {
      favorites.add(code);
    }
    notifyListeners();
  }
}
