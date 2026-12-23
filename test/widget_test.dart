import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_ui_fundamentals/main.dart';
import 'package:flutter_ui_fundamentals/models/course.dart';
import 'package:flutter_ui_fundamentals/providers/course_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/course_repository.dart';
import 'package:flutter_ui_fundamentals/services/course_api_service.dart';

class _FakeCourseApiService extends CourseApiService {
  _FakeCourseApiService() : super('https://example.com');

  @override
  Future<List<Course>> getCourses() async {
    return const [
      Course(id: 1, code: 'MOB01', title: 'Git & GitHub', credits: 2, status: 'done'),
      Course(id: 2, code: 'MOB02', title: 'Dart Fundamentals', credits: 2, status: 'done'),
      Course(id: 3, code: 'MOB03', title: 'Flutter UI', credits: 3, status: 'active'),
    ];
  }
}

class _FailingCourseApiService extends CourseApiService {
  _FailingCourseApiService() : super('https://example.com');

  @override
  Future<List<Course>> getCourses() async {
    throw Exception('Simulasi error CourseApiService');
  }
}

class _EmptyCourseApiService extends CourseApiService {
  _EmptyCourseApiService() : super('https://example.com');

  @override
  Future<List<Course>> getCourses() async => const [];
}

void main() {
  testWidgets('Course Explorer v2 loads student identity and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CourseProvider(CourseRepository(_FakeCourseApiService())),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Course Data Manager'), findsOneWidget);
    expect(find.text('NIM: 2415051060'), findsOneWidget);
    expect(find.text('Marcellino Juventa Kurniantara'), findsOneWidget);
  });

  testWidgets('Course Explorer v2 shows error state when service fails', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) =>
            CourseProvider(CourseRepository(_FailingCourseApiService())),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal memuat data:'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('Course Explorer v2 shows empty state when no courses', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) =>
            CourseProvider(CourseRepository(_EmptyCourseApiService())),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Data course belum tersedia'), findsOneWidget);
  });
}
