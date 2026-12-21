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
    final List<Map<String, dynamic>> topics = [
      {'title': 'Git & GitHub', 'subtitle': 'Version control', 'done': true},
      {'title': 'Dart Fundamentals', 'subtitle': 'Language basics', 'done': true},
      {'title': 'Flutter UI Fundamentals', 'subtitle': 'Widgets & layout', 'done': false},
      {'title': '$studentId - $studentName', 'subtitle': 'Pemilik aplikasi', 'done': false},
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Flutter UI Fundamentals'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                '$studentId - $studentName',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: topics.length,
                itemBuilder: (context, index) {
                  final item = topics[index];
                  return ListTile(
                    leading: Icon(
                      item['done'] == true ? Icons.check_circle : Icons.circle_outlined,
                    ),
                    title: Text(item['title'] as String),
                    subtitle: Text(item['subtitle'] as String),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
