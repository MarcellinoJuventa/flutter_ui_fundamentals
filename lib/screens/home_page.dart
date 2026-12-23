import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import '../widgets/course_summary_chips.dart';
import '../widgets/student_identity_banner.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.student,
    required this.courses,
    required this.onExploreCourses,
  });

  final Map<String, dynamic> student;
  final List<Course> courses;
  final VoidCallback onExploreCourses;

  @override
  Widget build(BuildContext context) {
    final totalCredits = courses.fold<int>(0, (sum, c) => sum + c.credits);
    final favoriteCount = context.watch<CourseProvider>().favoriteCount;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StudentIdentityBanner(
            nim: student['nim'] as String,
            name: student['name'] as String,
            program: student['program'] as String,
          ),
          const SizedBox(height: 12),
          CourseSummaryChips(
            totalCourses: courses.length,
            totalCredits: totalCredits,
            favoriteCount: favoriteCount,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Belajar',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Jelajahi daftar mata kuliah, tandai favorit, dan kirim feedback pada tab Profile.',
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: onExploreCourses,
                    icon: const Icon(Icons.explore),
                    label: const Text('Lihat Daftar Course'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
