import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import '../widgets/course_card.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.onTapCourse,
  });

  final String studentId;
  final String studentName;
  final void Function(Course) onTapCourse;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    final favoriteCourses = provider.courses
        .where((c) => provider.isFavorite(c.code))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$studentId - $studentName',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text('Course Favorite (${favoriteCourses.length})'),
          const SizedBox(height: 12),
          Expanded(
            child: favoriteCourses.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada course favorit. Tekan ikon hati pada daftar course.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: favoriteCourses.length,
                    itemBuilder: (context, index) {
                      final course = favoriteCourses[index];
                      return CourseCard(
                        course: course,
                        onTap: () => onTapCourse(course),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
