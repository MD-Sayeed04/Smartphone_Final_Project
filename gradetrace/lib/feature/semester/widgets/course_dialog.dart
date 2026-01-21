import 'package:flutter/material.dart';
import '../../../core/services/supabase_service.dart';
import '../services/gpa_calculator.dart';
import 'assessment_dialog.dart';
import '../../../core/contants/grading.dart';

class CourseDialog extends StatefulWidget {
  final String semesterId;
  final String semesterName;
  final VoidCallback onRefresh;

  const CourseDialog({
    super.key,
    required this.semesterId,
    required this.semesterName,
    required this.onRefresh,
  });

  @override
  State<CourseDialog> createState() => _CourseDialogState();
}

class _CourseDialogState extends State<CourseDialog> {
  final _supabase = SupabaseService();
  final _gpaCalculator = GPACalculator();

  final _courseNameController = TextEditingController();
  final _courseCodeController = TextEditingController();
  final _creditsController = TextEditingController(text: '3');

  List<dynamic> _courses = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  @override
  void dispose() {
    _courseNameController.dispose();
    _courseCodeController.dispose();
    _creditsController.dispose();
    super.dispose();
  }

  Future<void> _loadCourses() async {
    setState(() => _isLoading = true);
    final courses = await _supabase.client
        .from('courses')
        .select()
        .eq('semester_id', widget.semesterId);
    setState(() {
      _courses = courses;
      _isLoading = false;
    });
  }

  Future<void> _addCourse() async {
    if (_courseNameController.text.trim().isEmpty) return;
    final credits = int.tryParse(_creditsController.text) ?? 3;

    await _supabase.client.from('courses').insert({
      'name': _courseNameController.text.trim(),
      'course_code': _courseCodeController.text.trim(),
      'semester_id': widget.semesterId,
      'total_marks': 100,
      'credits': credits,
      'target_grade': 'A',
    });

    _courseNameController.clear();
    _courseCodeController.clear();
    _creditsController.text = '3';

    await _loadCourses();

    // Refresh parent semester status
    widget.onRefresh();
  }

  Future<void> _deleteCourse(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Course'),
        content: Text('Delete "$name"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _supabase.client.from('courses').delete().eq('id', id);
      await _loadCourses();

      // Refresh parent semester status
      widget.onRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('Courses - ${widget.semesterName}'),
      content: SizedBox(
        width: double.maxFinite,
        height: 500,
        child: Column(
          children: [
            _buildAddCourseForm(),
            const Divider(height: 30),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _courses.isEmpty
                      ? const Center(child: Text('No courses yet.', style: TextStyle(color: Colors.grey)))
                      : _buildCourseList(),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    );
  }

  Widget _buildAddCourseForm() {
    return Column(
      children: [
        TextField(
          controller: _courseNameController,
          decoration: const InputDecoration(
            labelText: 'Course Name',
            hintText: 'e.g., Data Structures',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: _courseCodeController,
                decoration: const InputDecoration(
                  labelText: 'Course Code',
                  hintText: 'e.g., CSE101',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _creditsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Credits',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Center(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add Course'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3C72),
              foregroundColor: Colors.white,
            ),
            onPressed: _addCourse,
          ),
        ),
      ],
    );
  }

  Widget _buildCourseList() {
    return ListView.builder(
      itemCount: _courses.length,
      itemBuilder: (context, index) {
        final course = _courses[index];
        return _CourseCard(
          course: course,
          gpaCalculator: _gpaCalculator,
          onDelete: _deleteCourse,
          onRefresh: _loadCourses,
        );
      },
    );
  }
}

class _CourseCard extends StatelessWidget {
  final Map<String, dynamic> course;
  final GPACalculator gpaCalculator;
  final Function(String id, String name) onDelete;
  final VoidCallback onRefresh;

  const _CourseCard({
    required this.course,
    required this.gpaCalculator,
    required this.onDelete,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final supabase = SupabaseService();

    return Card(
      color: Colors.grey.shade50,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  course['name'],
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.blue.shade100, borderRadius: BorderRadius.circular(4)),
                child: Text('${course['credits'] ?? 3} Credits', style: const TextStyle(fontSize: 11)),
              ),
            ],
          ),
          if (course['course_code'] != null && course['course_code'].toString().isNotEmpty)
            Text(course['course_code'], style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
          const SizedBox(height: 8),
          FutureBuilder<Map<String, double>>(
            future: gpaCalculator.getCourseStats(course['id']),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2));

              final stats = snapshot.data!;
              final obtained = stats['obtained']!;
              final courseTotal = stats['courseTotal']!;
              final percent = (obtained / courseTotal) * 100;
              final gradeData = GradingSystem.gradeFromPercent(percent);

              final target = course['target_grade'] ?? 'A';
              final targetPercent = GradingSystem.gradeThreshold[target]!;
              final needed = GradingSystem.requiredMarks(targetPercent: targetPercent, courseTotal: courseTotal, obtained: obtained);

              Color progressColor;
              if (percent >= 80) progressColor = Colors.green;
              else if (percent >= 60) progressColor = Colors.blue;
              else if (percent >= 40) progressColor = Colors.orange;
              else progressColor = Colors.red;

              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${obtained.toStringAsFixed(1)} / $courseTotal  (${gradeData['grade']} | ${gradeData['point']})', style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 4),
                LinearProgressIndicator(value: obtained / courseTotal, minHeight: 8, color: progressColor, backgroundColor: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
                const SizedBox(height: 4),
                Text(
                  needed <= 0 ? 'Target $target achieved! 🎉' : 'Need ${needed.toStringAsFixed(1)} more marks for $target',
                  style: TextStyle(fontSize: 12, color: needed <= 0 ? Colors.green : Colors.orange),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Text('Target: ', style: TextStyle(fontSize: 12)),
                    DropdownButton<String>(
                      value: target,
                      underline: const SizedBox(),
                      isDense: true,
                      items: GradingSystem.gradeThreshold.keys.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                      onChanged: (v) async {
                        await supabase.client.from('courses').update({'target_grade': v}).eq('id', course['id']);
                        onRefresh();
                      },
                    ),
                  ],
                ),
              ]);
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.assignment, size: 18),
                label: const Text('Assessments'),
                onPressed: () => _openAssessmentsDialog(context),
              ),
              IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => onDelete(course['id'], course['name'])),
            ],
          ),
        ]),
      ),
    );
  }

  void _openAssessmentsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AssessmentDialog(
        courseId: course['id'],
        courseName: course['name'],
        onRefresh: onRefresh, // ensures real-time update
      ),
    );
  }
}
