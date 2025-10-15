import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ndbdsrqggjkvtoxogaie.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5kYmRzcnFnZ2prdnRveG9nYWllIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA0OTA4MDUsImV4cCI6MjA3NjA2NjgwNX0.ncPBKNi5uLauzYO8sufNQI6Wp_7puZlmW8A3mXAoD5g',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BMI Calculator',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const AuthScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
