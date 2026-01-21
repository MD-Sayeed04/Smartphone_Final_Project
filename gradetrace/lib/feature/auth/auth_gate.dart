import 'package:flutter/material.dart';
import '../../core/services/supabase_service.dart';
import '../../widgets/main_navigation.dart';
import 'screens/auth_page.dart';


class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _supabase = SupabaseService();

  @override
  void initState() {
    super.initState();
   
    _supabase.client.auth.onAuthStateChange.listen((data) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return _supabase.isAuthenticated 
        ? const MainNavigation() 
        : const AuthPage();       
  }
}