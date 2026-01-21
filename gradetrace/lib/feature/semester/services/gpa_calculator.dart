import 'package:gradetrace/core/contants/grading.dart';
import '../../../core/services/supabase_service.dart';

class GPACalculator {
  final _supabase = SupabaseService();

  Future<Map<String, dynamic>> calculateSemesterGPA(String semesterId) async {
    final courses = await _supabase.client
        .from('courses')
        .select('id, credits')
        .eq('semester_id', semesterId);

    if (courses.isEmpty) {
      return {'gpa': 0.0, 'totalCredits': 0, 'coursesCount': 0};
    }

    double totalPoints = 0.0;
    int totalCredits = 0;

    for (final course in courses) {
      final courseId = course['id'];
      final credits = (course['credits'] as num?)?.toInt() ?? 3;

      final assessments = await _supabase.client
          .from('assessments')
          .select('marks, total_marks')
          .eq('course_id', courseId);

      final courseData = await _supabase.client
          .from('courses')
          .select('total_marks')
          .eq('id', courseId)
          .single();

      final courseTotal = (courseData['total_marks'] as num).toDouble();

      double obtained = 0;
      for (final a in assessments) {
        obtained += (a['marks'] as num).toDouble();
      }

      final percent = (obtained / courseTotal) * 100;
      final gradeData = GradingSystem.gradeFromPercent(percent);
      final point = gradeData['point'];

      totalPoints += point * credits;
      totalCredits += credits;
    }

    final gpa = totalCredits > 0 ? totalPoints / totalCredits : 0.0;

    return {
      'gpa': gpa,
      'totalCredits': totalCredits,
      'coursesCount': courses.length,
    };
  }


  Future<Map<String, double>> getCourseStats(String courseId) async {
    final assessments = await _supabase.client
        .from('assessments')
        .select('marks, total_marks')
        .eq('course_id', courseId);

    final course = await _supabase.client
        .from('courses')
        .select('total_marks')
        .eq('id', courseId)
        .single();

    double obtained = 0;
    double completedTotal = 0;

    for (final a in assessments) {
      obtained += (a['marks'] as num).toDouble();
      completedTotal += (a['total_marks'] as num).toDouble();
    }

    final courseTotal = (course['total_marks'] as num).toDouble();

    return {
      'obtained': obtained,
      'completedTotal': completedTotal,
      'courseTotal': courseTotal,
    };
  }
}