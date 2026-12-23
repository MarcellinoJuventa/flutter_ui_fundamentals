import 'package:flutter/material.dart';

class CourseSummaryChips extends StatelessWidget {
  const CourseSummaryChips({
    super.key,
    required this.totalCourses,
    required this.totalCredits,
    required this.favoriteCount,
  });

  final int totalCourses;
  final int totalCredits;
  final int favoriteCount;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Chip(label: Text('Total Course: $totalCourses')),
        Chip(label: Text('Total SKS: $totalCredits')),
        Chip(label: Text('Favorite: $favoriteCount')),
      ],
    );
  }
}
