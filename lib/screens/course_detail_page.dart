import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import 'course_form_page.dart';

class CourseDetailPage extends StatefulWidget {
  const CourseDetailPage({
    super.key,
    required this.course,
    required this.studentId,
    required this.studentName,
  });

  final Course course;
  final String studentId;
  final String studentName;

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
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
                Text(
                  '${widget.studentId} - ${widget.studentName}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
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
                    OutlinedButton.icon(
                      onPressed: () async {
                        final updated = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CourseFormPage(
                              studentId: widget.studentId,
                              studentName: widget.studentName,
                              initialCourse: course,
                            ),
                          ),
                        );
                        if (updated == true && context.mounted) {
                          Navigator.pop(context);
                        }
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Hapus Course'),
                            content: Text(
                              'Yakin ingin menghapus "${course.title}"?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Batal'),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Hapus'),
                              ),
                            ],
                          ),
                        );

                        if (confirmed != true || !context.mounted) return;
                        try {
                          await context
                              .read<CourseProvider>()
                              .removeCourse(course.id ?? 1, code);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Course berhasil dihapus'),
                            ),
                          );
                          Navigator.pop(context);
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Gagal menghapus course: $e'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.delete),
                      label: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
