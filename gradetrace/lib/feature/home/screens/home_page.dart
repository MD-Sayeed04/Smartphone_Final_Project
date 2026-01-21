
import 'package:flutter/material.dart';
import '../../../core/services/supabase_service.dart';
import '../widgets/profile_header.dart';
import '../widgets/stats_grid.dart';
import '../widgets/features_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _supabase = SupabaseService();

  Map<String, dynamic>? _profileData;
  Map<String, dynamic>? _statsData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadProfile(),
      _loadStatistics(),
    ]);
    setState(() => _isLoading = false);
  }

  Future<void> _loadProfile() async {
    final user = _supabase.currentUser;
    if (user == null) return;

    final data = await _supabase.client
        .from('profiles')
        .select('full_name, student_id, phone_number')
        .eq('id', user.id)
        .maybeSingle();

    if (mounted) {
      setState(() => _profileData = data);
    }
  }

  Future<void> _loadStatistics() async {
    final user = _supabase.currentUser;
    if (user == null) return;

    final semesters = await _supabase.client
        .from('semesters')
        .select('id')
        .eq('user_id', user.id);

    if (semesters.isEmpty) {
      setState(() => _statsData = {
            'totalSemesters': 0,
            'totalCourses': 0,
            'overallGPA': 0.0,
            'totalCredits': 0,
          });
      return;
    }

    int totalCourses = 0;
    double totalPoints = 0;
    int totalCredits = 0;

    for (final semester in semesters) {
      final courses = await _supabase.client
          .from('courses')
          .select('id, credits, total_marks')
          .eq('semester_id', semester['id']);

      totalCourses += courses.length;

      for (final course in courses) {
        final credits = (course['credits'] as num?)?.toInt() ?? 3;
        final courseTotal = (course['total_marks'] as num).toDouble();

        final assessments = await _supabase.client
            .from('assessments')
            .select('marks')
            .eq('course_id', course['id']);

        double obtained = 0;
        for (final a in assessments) {
          obtained += (a['marks'] as num).toDouble();
        }

        final percent = (obtained / courseTotal) * 100;
        final point = _gradePointFromPercent(percent);

        totalPoints += point * credits;
        totalCredits += credits;
      }
    }

    setState(() => _statsData = {
          'totalSemesters': semesters.length,
          'totalCourses': totalCourses,
          'overallGPA': totalCredits > 0 ? totalPoints / totalCredits : 0.0,
          'totalCredits': totalCredits,
        });
  }

  double _gradePointFromPercent(double percent) {
    if (percent >= 80) return 4.0;
    if (percent >= 75) return 3.75;
    if (percent >= 70) return 3.50;
    if (percent >= 65) return 3.25;
    if (percent >= 60) return 3.0;
    if (percent >= 55) return 2.75;
    if (percent >= 50) return 2.50;
    if (percent >= 45) return 2.25;
    if (percent >= 40) return 2.0;
    return 0.0;
  }

  Future<void> _handleLogout() async {
    await _supabase.client.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3C72),
        elevation: 0,
        title: const Text(
          'Dashboard',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.logout,
              color: Colors.white,
              size: 26,
            ),
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    ProfileHeader(profileData: _profileData),
                    if (_statsData != null)
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Academic Overview',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3C72),
                              ),
                            ),
                            const SizedBox(height: 16),
                            StatsGrid(stats: _statsData!),
                            const SizedBox(height: 24),
                            const FeaturesCard(),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
 