import 'package:flutter/material.dart';
import 'package:gradetrace/feature/auth/auth_gate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://wjyjcgnleotwqhluvgmi.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndqeWpjZ25sZW90d3FobHV2Z21pIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjcyODc3NDksImV4cCI6MjA4Mjg2Mzc0OX0.oxmx6G8wbO7uOAPg25AOVMQF68qpLa54Hl5b7yVh2xw',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false, 
      home: AuthGate(), 
    );
  }
}