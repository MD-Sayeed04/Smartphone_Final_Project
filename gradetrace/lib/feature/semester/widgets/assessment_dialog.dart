import 'package:flutter/material.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/utils/validators.dart';


class AssessmentDialog extends StatefulWidget {
  final String courseId;
  final String courseName;
  final VoidCallback onRefresh;

  const AssessmentDialog({
    super.key,
    required this.courseId,
    required this.courseName,
    required this.onRefresh,
  });

  @override
  State<AssessmentDialog> createState() => _AssessmentDialogState();
}

class _AssessmentDialogState extends State<AssessmentDialog> {
  final _supabase = SupabaseService();
  final _nameController = TextEditingController();
  final _marksController = TextEditingController();
  final _totalController = TextEditingController();

  List<dynamic> _assessments = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAssessments();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _marksController.dispose();
    _totalController.dispose();
    super.dispose();
  }

  Future<void> _loadAssessments() async {
    setState(() => _isLoading = true);
    final assessments = await _supabase.client
        .from('assessments')
        .select()
        .eq('course_id', widget.courseId)
        .order('created_at');
    setState(() {
      _assessments = assessments;
      _isLoading = false;
    });
  }

  Future<void> _addAssessment() async {
    final marks = double.tryParse(_marksController.text);
    final total = double.tryParse(_totalController.text);

    if (!Validators.isNotEmpty(_nameController.text)) {
      _showMessage('Please enter assessment name');
      return;
    }
    if (marks == null || total == null) {
      _showMessage('Please enter valid marks');
      return;
    }
    if (marks > total) {
      _showMessage('Obtained marks cannot be greater than total marks');
      return;
    }

    final currentTotal = _assessments.fold<double>(
      0,
      (sum, item) => sum + (item['total_marks'] as num).toDouble(),
    );

    if (currentTotal + total > 100) {
      _showMessage(
          'Adding this assessment exceeds the course maximum of 100.\n'
          'Remaining marks: ${100 - currentTotal}');
      return;
    }

    await _supabase.client.from('assessments').insert({
      'course_id': widget.courseId,
      'name': _nameController.text.trim(),
      'marks': marks,
      'total_marks': total,
    });

    _nameController.clear();
    _marksController.clear();
    _totalController.clear();

    await _loadAssessments();
    widget.onRefresh();
  }

  Future<void> _deleteAssessment(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Assessment'),
        content: Text('Delete "$name"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _supabase.client.from('assessments').delete().eq('id', id);
      await _loadAssessments();
      widget.onRefresh();
    }
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  double get _remainingMarks {
    final totalUsed = _assessments.fold<double>(
      0,
      (sum, item) => sum + (item['total_marks'] as num).toDouble(),
    );
    return 100 - totalUsed;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('Assessments - ${widget.courseName}'),
      content: SizedBox(
        width: double.maxFinite,
        height: 450,
        child: Column(
          children: [
            _buildAddAssessmentForm(),
            const Divider(height: 30),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _assessments.isEmpty
                      ? _buildEmptyState()
                      : _buildAssessmentList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
      ],
    );
  }

Widget _buildAddAssessmentForm() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: _nameController,
        decoration: const InputDecoration(
          labelText: 'Assessment Name',
          hintText: 'e.g., Quiz 1',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _marksController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Marks Obtained', border: OutlineInputBorder()),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _totalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Total Marks', border: OutlineInputBorder()),
            ),
          ),
        ],
      ),
      const SizedBox(height: 5),
      Align(
        alignment: Alignment.centerRight,
        child: Text(
          'Remaining marks: ${_remainingMarks.toStringAsFixed(1)}',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ),
      Center(
        child: ElevatedButton.icon(
          icon: const Icon(Icons.add),
    label: const Text('Add Assessment'),
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF1E3C72),
      foregroundColor: Colors.white,
    ),
    onPressed: _addAssessment,
  ),
),
    ],
  );
}


  Widget _buildEmptyState() => const Center(
        child: Text(
          'No assessments yet.\nAdd your first assessment above!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );

  Widget _buildAssessmentList() {
    return ListView.builder(
      itemCount: _assessments.length,
      itemBuilder: (context, index) {
        final assessment = _assessments[index];
        return _AssessmentCard(
          assessment: assessment,
          onDelete: _deleteAssessment,
        );
      },
    );
  }
}

class _AssessmentCard extends StatelessWidget {
  final Map<String, dynamic> assessment;
  final Function(String id, String name) onDelete;

  const _AssessmentCard({required this.assessment, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final marks = assessment['marks'] as num;
    final totalMarks = assessment['total_marks'] as num;
    final percent = (marks / totalMarks) * 100;

    Color percentColor;
    if (percent >= 80) {
      percentColor = Colors.green;
    } else if (percent >= 60) {
      percentColor = Colors.blue;
    } else if (percent >= 40) {
      percentColor = Colors.orange;
    } else {
      percentColor = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(assessment['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('$marks / $totalMarks'),
            Text('${percent.toStringAsFixed(1)}%', style: TextStyle(color: percentColor, fontWeight: FontWeight.bold)),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => onDelete(assessment['id'], assessment['name']),
        ),
      ),
    );
  }
}
