import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'models/course.dart';
import 'providers/course_provider.dart';
import 'repositories/course_repository.dart';
import 'screens/course_detail_page.dart';
import 'screens/courses_page.dart';
import 'screens/favorites_page.dart';
import 'screens/home_page.dart';
import 'screens/profile_page.dart';
import 'services/course_service.dart';

const String studentName = 'Marcellino Juventa Kurniantara';
const String studentId = '2415051060';
const String apiUrl = 'https://jsonplaceholder.typicode.com/posts?_limit=5';

Future<List<Course>> fetchCourses() async {
  final response = await http.get(Uri.parse(apiUrl));
  if (response.statusCode == 200) {
    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((e) => Course.fromJson(e as Map<String, dynamic>))
        .toList();
  }
  throw Exception('HTTP ${response.statusCode}');
}

void main() {
  final repository = CourseRepository(CourseService());
  runApp(
    ChangeNotifierProvider(
      create: (_) => CourseProvider(repository),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Course Explorer v2',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ResponsiveShell(),
    );
  }
}

class ResponsiveShell extends StatefulWidget {
  const ResponsiveShell({super.key});

  @override
  State<ResponsiveShell> createState() => _ResponsiveShellState();
}

class _ResponsiveShellState extends State<ResponsiveShell> {
  int currentIndex = 0;
  bool isOpeningDetail = false;
  int? fetchedApiCount;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CourseProvider>().loadCourses();
      _testHttpGet();
    });
  }

  Future<void> _testHttpGet() async {
    try {
      final items = await fetchCourses();
      debugPrint('HTTP GET jumlah item: ${items.length}');
      if (mounted) {
        setState(() => fetchedApiCount = items.length);
      }
    } catch (e) {
      debugPrint('HTTP GET error: $e');
    }
  }

  Future<void> openCourseDetail(Course course) async {
    if (isOpeningDetail) return;
    isOpeningDetail = true;

    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => CourseDetailPage(
          course: course,
          studentId: studentId,
          studentName: studentName,
        ),
      ),
    );

    isOpeningDetail = false;
  }

  Widget buildNavigationBar() {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) => setState(() => currentIndex = index),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.school), label: 'Courses'),
        NavigationDestination(icon: Icon(Icons.favorite), label: 'Favorites'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
      ],
    );
  }

  Widget buildNavigationRail() {
    return NavigationRail(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) => setState(() => currentIndex = index),
      labelType: NavigationRailLabelType.all,
      destinations: const [
        NavigationRailDestination(icon: Icon(Icons.home), label: Text('Home')),
        NavigationRailDestination(
          icon: Icon(Icons.school),
          label: Text('Courses'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.favorite),
          label: Text('Favorites'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person),
          label: Text('Profile'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();

    if (provider.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (provider.error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Gagal memuat data: ${provider.error}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => context.read<CourseProvider>().loadCourses(),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (provider.student.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final student = provider.student;
    final courses = provider.courses;

    final pages = [
      HomePage(
        student: student,
        courses: courses,
        onExploreCourses: () => setState(() => currentIndex = 1),
      ),
      CoursesPage(
        courses: courses,
        studentId: studentId,
        studentName: studentName,
        onTapCourse: openCourseDetail,
      ),
      FavoritesPage(
        studentId: studentId,
        studentName: studentName,
        onTapCourse: openCourseDetail,
      ),
      ProfilePage(student: student),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isExpanded = constraints.maxWidth >= 840;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              fetchedApiCount == null
                  ? 'Course Explorer v2'
                  : 'Course Explorer v2 (API: $fetchedApiCount item)',
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: 'Muat Ulang Data',
                onPressed: () => context.read<CourseProvider>().loadCourses(),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: isExpanded
              ? Row(
                  children: [
                    buildNavigationRail(),
                    const VerticalDivider(width: 1),
                    Expanded(child: pages[currentIndex]),
                  ],
                )
              : pages[currentIndex],
          bottomNavigationBar: isExpanded ? null : buildNavigationBar(),
        );
      },
    );
  }
}
