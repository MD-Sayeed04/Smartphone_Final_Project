import 'package:supabase_flutter/supabase_flutter.dart';


class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();
  
  SupabaseClient get client => Supabase.instance.client;
  
  User? get currentUser => client.auth.currentUser;
  
  String? get currentUserId => currentUser?.id;
  
  bool get isAuthenticated => currentUser != null;
}