import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'models/course.dart';
import 'providers/course_provider.dart';
import 'repositories/course_repository.dart';
import 'screens/course_detail_page.dart';
import 'screens/course_form_page.dart';
import 'screens/courses_page.dart';
import 'screens/favorites_page.dart';
import 'screens/home_page.dart';
import 'screens/profile_page.dart';
import 'services/course_api_service.dart';
import 'services/course_data_source.dart';
import 'services/course_supabase_service.dart';
import 'widgets/error_view.dart';

const String studentName = 'Marcellino Juventa Kurniantara';
const String studentId = '2415051060';
const String apiBaseUrl = 'https://jsonplaceholder.typicode.com';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseAnonKey,
  );

  // Data source aktif: Supabase (untuk REST dummy: CourseApiService(apiBaseUrl))
  // ignore: unused_local_variable
  const unusedRestExample = CourseApiService;
  final CourseDataSource dataSource = CourseSupabaseService();
  final repository = CourseRepository(dataSource);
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CourseProvider>().loadCourses();
    });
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

  void openCreateCourse() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => const CourseFormPage(
          studentId: studentId,
          studentName: studentName,
        ),
      ),
    );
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
        appBar: AppBar(title: const Text('Course Explorer v2')),
        body: ErrorView(
          message: provider.error!,
          onRetry: () => context.read<CourseProvider>().loadCourses(),
        ),
      );
    }
    if (provider.courses.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Course Explorer v2')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('$studentId - $studentName'),
              const SizedBox(height: 8),
              const Text('Data course belum tersedia'),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => context.read<CourseProvider>().loadCourses(),
                icon: const Icon(Icons.refresh),
                label: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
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
            title: const Text('Course Explorer v2'),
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
          floatingActionButton: FloatingActionButton.extended(
            onPressed: openCreateCourse,
            icon: const Icon(Icons.add),
            label: const Text('Tambah Course'),
          ),
        );
      },
    );
  }
}
