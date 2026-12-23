import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_ui_fundamentals/main.dart';
import 'package:flutter_ui_fundamentals/models/course.dart';
import 'package:flutter_ui_fundamentals/providers/course_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/course_repository.dart';
import 'package:flutter_ui_fundamentals/services/course_service.dart';

class _FailingCourseService extends CourseService {
  @override
  Future<List<Course>> loadCourses() async {
    throw Exception('Simulasi error CourseService');
  }

  @override
  Future<Map<String, dynamic>> loadStudent() async {
    throw Exception('Simulasi error CourseService');
  }
}

void main() {
  testWidgets('Course Explorer v2 loads student identity and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CourseProvider(CourseRepository(CourseService())),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Course Explorer v2'), findsOneWidget);
    expect(find.text('NIM: 2415051060'), findsOneWidget);
    expect(find.text('Marcellino Juventa Kurniantara'), findsOneWidget);
  });

  testWidgets('Course Explorer v2 shows error state when service fails', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) =>
            CourseProvider(CourseRepository(_FailingCourseService())),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal memuat data:'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });
}
