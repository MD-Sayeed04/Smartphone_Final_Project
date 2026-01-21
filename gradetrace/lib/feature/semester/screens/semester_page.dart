import 'package:flutter/material.dart';
import '../../../core/services/supabase_service.dart';
import '../widgets/semester_list.dart';


class SemesterPage extends StatefulWidget {
  const SemesterPage({super.key});

  @override
  State<SemesterPage> createState() => _SemesterPageState();
}

class _SemesterPageState extends State<SemesterPage> {
  final _supabase = SupabaseService();
  
  final _semesterController = TextEditingController();
  
  List<dynamic> _semesters = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchSemesters();
  }

  @override
  void dispose() {
    _semesterController.dispose();
    super.dispose();
  }

  Future<void> _fetchSemesters() async {
    setState(() => _isLoading = true);
    
    final user = _supabase.currentUser;
    if (user == null) return;
    
    try {
      final data = await _supabase.client
          .from('semesters')
          .select()
          .eq('user_id', user.id)
          .order('created_at');

      setState(() {
        _semesters = data;
        _isLoading = false;
      });
    } catch (e) {
      _showMessage('Error loading semesters: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addSemester() async {
    if (_semesterController.text.trim().isEmpty) {
      _showMessage('Please enter semester name');
      return;
    }

    final user = _supabase.currentUser;
    if (user == null) return;
    
    try {
      await _supabase.client.from('semesters').insert({
        'name': _semesterController.text.trim(),
        'user_id': user.id,
      });
      
      _semesterController.clear();
      _showMessage('Semester added successfully', isError: false);
      _fetchSemesters();
    } catch (e) {
      _showMessage('Error adding semester: $e');
    }
  }

  Future<void> _deleteSemester(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Semester'),
        content: Text(
          'Are you sure you want to delete "$name"?\n\n'
          'This will also delete all courses and assessments in this semester.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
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

    if (confirm != true) return;

    try {
      await _supabase.client.from('semesters').delete().eq('id', id);
      _showMessage('Semester deleted', isError: false);
      _fetchSemesters();
    } catch (e) {
      _showMessage('Error deleting semester: $e');
    }
  }

  void _showMessage(String msg, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3C72),
        elevation: 0,
        title: const Text(
          'Semesters',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      
      // Floating action button with background
      floatingActionButton: Stack(
        children: [
          // Background decoration (optional)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: const AssetImage('assets/images/semester_bg.png'),
                  fit: BoxFit.contain,
                  opacity: 0.1,
                ),
              ),
            ),
          ),
          
          // FAB
          FloatingActionButton(
            onPressed: _addSemester,
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF1E3C72),
            child: const Icon(Icons.add, size: 28),
          ),
        ],
      ),
      
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Input field for new semester
                  TextField(
                    controller: _semesterController,
                    decoration: InputDecoration(
                      labelText: 'New Semester',
                      hintText: 'e.g., Fall 2024',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF1E3C72),
                          width: 2,
                        ),
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.add_circle,
                          color: Color(0xFF1E3C72),
                        ),
                        onPressed: _addSemester,
                      ),
                    ),
                    onSubmitted: (_) => _addSemester(),
                  ),
                  const SizedBox(height: 12),
                  
                  // Semester list
                  Expanded(
                    child: SemesterList(
                      semesters: _semesters,
                      onDelete: _deleteSemester,
                      onRefresh: _fetchSemesters,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}