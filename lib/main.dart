import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:provider/provider.dart';
import 'course_provider.dart';

const String studentName = 'Marcellino Juventa Kurniantara';
const String studentId = '2415051060';

Future<Map<String, dynamic>> loadStudentData() async {
  final jsonString = await rootBundle.loadString(
    'assets/data/student_data.json',
  );
  return jsonDecode(jsonString) as Map<String, dynamic>;
}

int columnsFor(double width) {
  if (width < 600) return 1;
  if (width < 840) return 2;
  return 3;
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CourseProvider(),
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
  late Future<Map<String, dynamic>> dataFuture;
  // Single source of truth: seluruh screen membaca & mengubah favoriteCodes dari parent ini
  final Set<String> favoriteCodes = {};
  final ValueNotifier<int> favoriteCountNotifier = ValueNotifier<int>(0);
  bool isOpeningDetail = false;

  @override
  void initState() {
    super.initState();
    dataFuture = loadStudentData();
  }

  @override
  void dispose() {
    favoriteCountNotifier.dispose();
    super.dispose();
  }

  void toggleFavorite(String code, String title) {
    setState(() {
      if (favoriteCodes.contains(code)) {
        favoriteCodes.remove(code);
      } else {
        favoriteCodes.add(code);
      }
      favoriteCountNotifier.value = favoriteCodes.length;
    });
    final added = favoriteCodes.contains(code);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? '$title ditambahkan ke Favorite'
              : '$title dihapus dari Favorite',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> openCourseDetail(Map<String, dynamic> course) async {
    if (isOpeningDetail) return;
    isOpeningDetail = true;

    final code = course['code'] as String;
    final wasFavorite = favoriteCodes.contains(code);
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CourseDetailPage(
          course: course,
          initialFavorite: wasFavorite,
        ),
      ),
    );

    isOpeningDetail = false;
    if (!mounted || result == null || result == wasFavorite) return;
    toggleFavorite(code, course['title'] as String);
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
    return FutureBuilder<Map<String, dynamic>>(
      future: dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Gagal memuat data: ${snapshot.error}')),
          );
        }

        final data = snapshot.data!;
        final student = data['student'] as Map<String, dynamic>;
        final courses = (data['courses'] as List<dynamic>)
            .cast<Map<String, dynamic>>();

        final pages = [
          HomePage(
            student: student,
            courses: courses,
            favoriteCountNotifier: favoriteCountNotifier,
            onExploreCourses: () => setState(() => currentIndex = 1),
          ),
          CoursesPage(
            courses: courses,
            favoriteCodes: favoriteCodes,
            onTapCourse: openCourseDetail,
            onToggleFavorite: toggleFavorite,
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
    required this.favoriteCountNotifier,
    required this.onExploreCourses,
  });

  final Map<String, dynamic> student;
  final List<Map<String, dynamic>> courses;
  final ValueNotifier<int> favoriteCountNotifier;
  final VoidCallback onExploreCourses;

  @override
  Widget build(BuildContext context) {
    final totalCredits = courses.fold<int>(
      0,
      (sum, c) => sum + (c['credits'] as int),
    );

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
          ValueListenableBuilder<int>(
            valueListenable: favoriteCountNotifier,
            builder: (context, favCount, child) {
              return CourseSummaryChips(
                totalCourses: courses.length,
                totalCredits: totalCredits,
                favoriteCount: favCount,
              );
            },
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () {
                favoriteCountNotifier.value = favoriteCountNotifier.value + 1;
              },
              icon: const Icon(Icons.add),
              label: const Text('Tambah Hitungan Favorite (ValueNotifier)'),
            ),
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
    required this.favoriteCodes,
    required this.onTapCourse,
    required this.onToggleFavorite,
  });

  final List<Map<String, dynamic>> courses;
  final Set<String> favoriteCodes;
  final void Function(Map<String, dynamic>) onTapCourse;
  final void Function(String code, String title) onToggleFavorite;

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.courses.where((c) {
      final title = (c['title'] as String).toLowerCase();
      final code = (c['code'] as String).toLowerCase();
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
                        isFavorite: widget.favoriteCodes.contains(
                          course['code'],
                        ),
                        onTap: () => widget.onTapCourse(course),
                        onFavoritePressed: () => widget.onToggleFavorite(
                          course['code'] as String,
                          course['title'] as String,
                        ),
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
                      isFavorite: widget.favoriteCodes.contains(course['code']),
                      onTap: () => widget.onTapCourse(course),
                      onFavoritePressed: () => widget.onToggleFavorite(
                        course['code'] as String,
                        course['title'] as String,
                      ),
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
    required this.isFavorite,
    required this.onTap,
    required this.onFavoritePressed,
  });

  final Map<String, dynamic> course;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoritePressed;

  @override
  Widget build(BuildContext context) {
    final status = course['status'] as String;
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
                      course['title'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('${course['code']} • ${course['credits']} SKS'),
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
              IconButton(
                onPressed: onFavoritePressed,
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.grey,
                ),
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
    required this.initialFavorite,
  });

  final Map<String, dynamic> course;
  final bool initialFavorite;

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  late bool isFavorite;
  // Local state: hanya dibutuhkan oleh CourseDetailPage untuk show/hide detail tambahan
  bool showExtraInfo = false;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.initialFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    return Scaffold(
      appBar: AppBar(title: Text(course['title'] as String)),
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
                  course['title'] as String,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Kode: ${course['code']}'),
                Text('SKS: ${course['credits']}'),
                Text('Status: ${course['status']}'),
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
                    setState(() => isFavorite = !isFavorite);
                    Navigator.pop(context, isFavorite);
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
