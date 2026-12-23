import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'course_provider.dart';
import 'models/course.dart';
import 'repositories/course_repository.dart';
import 'services/course_service.dart';

const String studentName = 'Marcellino Juventa Kurniantara';
const String studentId = '2415051060';

int columnsFor(double width) {
  if (width < 600) return 1;
  if (width < 840) return 2;
  return 3;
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
      title: 'Course Explorer',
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
        builder: (_) => CourseDetailPage(course: course),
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
        onTapCourse: openCourseDetail,
      ),
      ProfilePage(student: student),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isExpanded = constraints.maxWidth >= 840;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Course Explorer'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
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

class StudentIdentityBanner extends StatelessWidget {
  const StudentIdentityBanner({
    super.key,
    required this.nim,
    required this.name,
    required this.program,
  });

  final String nim;
  final String name;
  final String program;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 28,
              backgroundImage: AssetImage('assets/images/profile.jpg'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NIM: $nim',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Program Studi: $program',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
    final totalCredits = courses.fold<int>(
      0,
      (sum, c) => sum + c.credits,
    );
    // context.watch() mendengarkan perubahan CourseProvider dan rebuild saat favoriteCount berubah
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

class CoursesPage extends StatefulWidget {
  const CoursesPage({
    super.key,
    required this.courses,
    required this.onTapCourse,
  });

  final List<Course> courses;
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
          const Text(
            '$studentId - $studentName',
            style: TextStyle(fontWeight: FontWeight.bold),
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

class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.course,
    required this.onTap,
  });

  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final code = course.code;
    final title = course.title;
    final status = course.status;
    final (String label, Color color) = switch (status) {
      'done' => ('Selesai', Colors.green),
      'active' => ('Active', Colors.orange),
      _ => ('Planned', Colors.blueGrey),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('$code • ${course.credits} SKS'),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              // Consumer membatasi rebuild hanya pada IconButton favorite saja
              Consumer<CourseProvider>(
                builder: (context, provider, _) {
                  final isFav = provider.isFavorite(code);
                  return IconButton(
                    onPressed: () {
                      context.read<CourseProvider>().toggleFavorite(code);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            !isFav
                                ? '$title ditambahkan ke Favorite'
                                : '$title dihapus dari Favorite',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.grey,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CourseDetailPage extends StatefulWidget {
  const CourseDetailPage({
    super.key,
    required this.course,
  });

  final Course course;

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  // Local state: hanya dibutuhkan oleh CourseDetailPage untuk show/hide detail tambahan
  bool showExtraInfo = false;

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final code = course.code;
    final isFavorite = context.watch<CourseProvider>().isFavorite(code);

    return Scaffold(
      appBar: AppBar(title: Text(course.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '$studentId - $studentName',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Divider(height: 24),
                Text(
                  course.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Kode: $code'),
                Text('SKS: ${course.credits}'),
                Text('Status: ${course.status}'),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    setState(() => showExtraInfo = !showExtraInfo);
                  },
                  icon: Icon(
                    showExtraInfo ? Icons.expand_less : Icons.expand_more,
                  ),
                  label: Text(
                    showExtraInfo
                        ? 'Sembunyikan Detail Tambahan'
                        : 'Tampilkan Detail Tambahan',
                  ),
                ),
                if (showExtraInfo)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Local state (setState): detail tambahan ini hanya milik CourseDetailPage.',
                    ),
                  ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<CourseProvider>().toggleFavorite(code);
                  },
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                  ),
                  label: Text(
                    isFavorite ? 'Hapus dari Favorite' : 'Pilih / Favorite',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.student});

  final Map<String, dynamic> student;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController nimController;
  final commentController = TextEditingController();
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(
      text: widget.student['name'] as String,
    );
    nimController = TextEditingController(
      text: widget.student['nim'] as String,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    nimController.dispose();
    commentController.dispose();
    super.dispose();
  }

  Future<void> submitFeedback() async {
    if (!formKey.currentState!.validate()) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Kirim feedback sekarang?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    setState(() => isSubmitting = false);
    commentController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Feedback berhasil dikirim')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StudentIdentityBanner(
            nim: widget.student['nim'] as String,
            name: widget.student['name'] as String,
            program: widget.student['program'] as String,
          ),
          const SizedBox(height: 16),
          const Text(
            'Form Feedback',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nimController,
                  decoration: const InputDecoration(
                    labelText: 'NIM',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'NIM wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: commentController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Komentar (minimal 5 karakter)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Komentar minimal 5 karakter'
                      : null,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: isSubmitting ? null : submitFeedback,
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Kirim Feedback'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
