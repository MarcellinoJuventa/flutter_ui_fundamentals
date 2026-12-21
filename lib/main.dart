import 'package:flutter/material.dart';

const String studentName = 'Marcellino Juventa Kurniantara';
const String studentId = '2415051060';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WS5 - Expanded, Flexible, Wrap',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const FlexibleWrapPage(),
    );
  }
}

class FlexibleWrapPage extends StatelessWidget {
  const FlexibleWrapPage({super.key});

  static const List<String> skills = [
    'Dart',
    'Flutter UI',
    'LayoutBuilder',
    'MediaQuery',
    'Navigation',
    'JSON Parsing',
    'Git & GitHub',
  ];

  Widget buildBox(String title, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tahap 4: Expanded, Flexible, & Wrap'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '$studentId - $studentName',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Row dengan Expanded (flex 2 : 1):',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: buildBox(
                    'Panel A (flex: 2)',
                    'Mengambil 2/3 ruang',
                    Colors.blue.shade100,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: buildBox(
                    'Panel B (flex: 1)',
                    '1/3 ruang',
                    Colors.green.shade100,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Wrap untuk Skill Chips (otomatis pindah baris):',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: skills
                  .map((e) => Chip(label: Text(e)))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
