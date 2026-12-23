import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'providers/course_provider.dart';
import 'repositories/course_repository.dart';
import 'screens/responsive_shell.dart';
import 'services/course_api_service.dart';
import 'services/course_data_source.dart';
import 'services/course_supabase_service.dart';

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
  const restReference = CourseApiService;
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
      title: 'Course Data Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ResponsiveShell(
        studentId: studentId,
        studentName: studentName,
      ),
    );
  }
}
