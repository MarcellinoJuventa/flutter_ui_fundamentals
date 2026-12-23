import 'package:flutter/material.dart';
import '../models/course.dart';
import '../widgets/course_card.dart';

int columnsFor(double width) {
  if (width < 600) return 1;
  if (width < 840) return 2;
  return 3;
}

class CoursesPage extends StatefulWidget {
  const CoursesPage({
    super.key,
    required this.courses,
    required this.studentId,
    required this.studentName,
    required this.onTapCourse,
  });

  final List<Course> courses;
  final String studentId;
  final String studentName;
  final void Function(Course) onTapCourse;

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.courses.where((c) {
      final title = c.title.toLowerCase();
      final code = c.code.toLowerCase();
      final q = query.toLowerCase();
      return title.contains(q) || code.contains(q);
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.studentId} - ${widget.studentName}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search courses...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (value) => setState(() => query = value),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = columnsFor(constraints.maxWidth);
                if (cols == 1) {
                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final course = filtered[index];
                      return CourseCard(
                        course: course,
                        onTap: () => widget.onTapCourse(course),
                      );
                    },
                  );
                }

                return GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 124,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final course = filtered[index];
                    return CourseCard(
                      course: course,
                      onTap: () => widget.onTapCourse(course),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
