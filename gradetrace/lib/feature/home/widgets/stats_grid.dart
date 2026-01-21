import 'package:flutter/material.dart';
import 'package:gradetrace/core/contants/colors.dart';

/// ============================================================================
/// STATS GRID WIDGET
/// ============================================================================
/// Displays 4 statistics cards in a 2x2 grid
/// Shows: Semesters, Courses, Overall GPA, Credits

class StatsGrid extends StatelessWidget {
  final Map<String, dynamic> stats;

  const StatsGrid({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final totalSemesters = stats['totalSemesters'] ?? 0;
    final totalCourses = stats['totalCourses'] ?? 0;
    final overallGPA = (stats['overallGPA'] ?? 0.0) as double;
    final totalCredits = stats['totalCredits'] ?? 0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Semesters',
                value: '$totalSemesters',
                icon: Icons.calendar_today,
                color: Colors.purple.shade400,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Courses',
                value: '$totalCourses',
                icon: Icons.book,
                color: Colors.blue.shade400,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Overall GPA',
                value: overallGPA.toStringAsFixed(2),
                icon: Icons.grade,
                color: AppColors.getGPAColor(overallGPA),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Credits',
                value: '$totalCredits',
                icon: Icons.school,
                color: Colors.teal.shade400,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}