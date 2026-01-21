import 'package:flutter/material.dart';
import '../services/gpa_calculator.dart';
import 'course_dialog.dart';

class SemesterList extends StatelessWidget {
  final List<dynamic> semesters;
  final Function(String id, String name) onDelete;
  final VoidCallback onRefresh;

  const SemesterList({
    super.key,
    required this.semesters,
    required this.onDelete,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    // Empty state
    if (semesters.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'No semesters yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first semester above',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: semesters.length,
      itemBuilder: (context, index) {
        final semester = semesters[index];
        return _SemesterCard(
          semester: semester,
          onDelete: onDelete,
          onRefresh: onRefresh,
        );
      },
    );
  }
}

class _SemesterCard extends StatelessWidget {
  final Map<String, dynamic> semester;
  final Function(String id, String name) onDelete;
  final VoidCallback onRefresh;

  const _SemesterCard({
    required this.semester,
    required this.onDelete,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final gpaCalculator = GPACalculator();

    return Card(
      elevation: 2,
      color: Colors.blue.shade50,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        
        title: Row(
          children: [
            Expanded(
              child: Text(
                semester['name'],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            
            FutureBuilder<Map<String, dynamic>>(
              future: gpaCalculator.calculateSemesterGPA(semester['id']),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                }

                final gpaData = snapshot.data!;
                final gpa = gpaData['gpa'] as double;
                final courses = gpaData['coursesCount'] as int;

                if (courses == 0) {
                  return const Text(
                    'No courses',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  );
                }

                Color gpaColor;
                if (gpa >= 3.5) {
                  gpaColor = Colors.green;
                } else if (gpa >= 3.0) {
                  gpaColor = Colors.blue;
                } else if (gpa >= 2.5) {
                  gpaColor = Colors.orange;
                } else {
                  gpaColor = Colors.red;
                }

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: gpaColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: gpaColor),
                  ),
                  child: Text(
                    'GPA: ${gpa.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: gpaColor,
                      fontSize: 14,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.book, color: Color(0xFF1E3C72)),
              tooltip: 'View Courses',
              onPressed: () => _openCoursesDialog(context),
            ),
            
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              tooltip: 'Delete Semester',
              onPressed: () => onDelete(semester['id'], semester['name']),
            ),
          ],
        ),
      ),
    );
  }

  void _openCoursesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => CourseDialog(
        semesterId: semester['id'],
        semesterName: semester['name'],
        onRefresh: onRefresh,
      ),
    );
  }
}