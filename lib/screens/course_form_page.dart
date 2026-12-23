import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';

class CourseFormPage extends StatefulWidget {
  const CourseFormPage({
    super.key,
    required this.studentId,
    required this.studentName,
    this.initialCourse,
  });

  final String studentId;
  final String studentName;
  final Course? initialCourse;

  @override
  State<CourseFormPage> createState() => _CourseFormPageState();
}

class _CourseFormPageState extends State<CourseFormPage> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController codeController;
  late final TextEditingController titleController;
  late final TextEditingController creditsController;
  late String status;
  bool isSaving = false;

  bool get isEditMode => widget.initialCourse != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialCourse;
    codeController = TextEditingController(text: initial?.code ?? '');
    titleController = TextEditingController(text: initial?.title ?? '');
    creditsController = TextEditingController(
      text: initial != null ? initial.credits.toString() : '',
    );
    status = initial?.status ?? 'planned';
  }

  @override
  void dispose() {
    codeController.dispose();
    titleController.dispose();
    creditsController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (isSaving) return;
    if (!formKey.currentState!.validate()) return;

    setState(() => isSaving = true);
    try {
      final course = Course(
        id: widget.initialCourse?.id,
        code: codeController.text.trim(),
        title: titleController.text.trim(),
        credits: int.parse(creditsController.text.trim()),
        status: status,
      );

      final provider = context.read<CourseProvider>();
      if (isEditMode) {
        await provider.editCourse(widget.initialCourse!.id ?? 1, course);
      } else {
        await provider.addCourse(course);
      }
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditMode
                ? 'Course berhasil diperbarui'
                : 'Course berhasil dibuat',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditMode
                ? 'Gagal memperbarui course: $e'
                : 'Gagal membuat course: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Course' : 'Tambah Course'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${widget.studentId} - ${widget.studentName}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: codeController,
                readOnly: isEditMode,
                decoration: InputDecoration(
                  labelText: 'Kode Course (misal MOB06)',
                  helperText:
                      isEditMode ? 'Kode tidak dapat diubah saat edit' : null,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Kode wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Course',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: creditsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'SKS / Credits',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Credits wajib diisi';
                  }
                  final parsed = int.tryParse(v.trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Credits harus berupa angka > 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'planned', child: Text('planned')),
                  DropdownMenuItem(value: 'active', child: Text('active')),
                  DropdownMenuItem(value: 'done', child: Text('done')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => status = value);
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isSaving ? null : submit,
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isEditMode ? 'Simpan Perubahan' : 'Simpan Course'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
