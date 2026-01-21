import 'package:flutter/material.dart';
import '../../../core/services/supabase_service.dart';
import '../widgets/profile_form.dart';
import '../widgets/security_section.dart';

/// ============================================================================
/// PROFILE SETTINGS PAGE
/// ============================================================================
/// Allows users to edit their profile information and change password
class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  // ========== DEPENDENCIES ==========
  final _supabase = SupabaseService();

  // ========== CONTROLLERS ==========
  final _nameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _phoneController = TextEditingController();

  // ========== STATE ==========
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _studentIdController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // ========== DATA OPERATIONS ==========

  /// Loads profile data from database
  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);

    final user = _supabase.currentUser;
    if (user == null) return;

    try {
      final data = await _supabase.client
          .from('profiles')
          .select('full_name, student_id, phone_number')
          .eq('id', user.id)
          .single();

      _nameController.text = data['full_name'] ?? '';
      _studentIdController.text = data['student_id'] ?? '';
      _phoneController.text = data['phone_number'] ?? '';
    } catch (e) {
      _showMessage('Error loading profile: $e');
    }

    setState(() => _isLoading = false);
  }

  /// Saves profile changes
  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty) {
      _showMessage('Please enter your name');
      return;
    }
    if (_studentIdController.text.trim().isEmpty) {
      _showMessage('Please enter your student ID');
      return;
    }

    setState(() => _isSaving = true);

    final user = _supabase.currentUser;
    if (user == null) return;

    try {
      await _supabase.client.from('profiles').update({
        'full_name': _nameController.text.trim(),
        'student_id': _studentIdController.text.trim(),
        'phone_number': _phoneController.text.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', user.id);

      _showMessage('Profile updated successfully');
    } catch (e) {
      _showMessage('Error saving profile: $e');
    }

    setState(() => _isSaving = false);
  }

  // ========== UI HELPERS ==========

  /// Shows a snackbar message
  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ========== BUILD ==========

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Theme.of(context).primaryColor.withOpacity(0.8),
                  Theme.of(context).primaryColor.withOpacity(0.4),
                ],
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                // Header with Profile Picture
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Profile Picture
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.white,
                            child: CircleAvatar(
                              radius: 57,
                              backgroundImage:
                                  AssetImage('assets/images/profile.jpg'),
                              backgroundColor: Colors.grey[200],
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              backgroundColor: Theme.of(context).primaryColor,
                              radius: 20,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.camera_alt,
                                  size: 20,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  // TODO: Implement image picker
                                  _showMessage('Image upload coming soon!');
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Profile Settings',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                      ),
                    ],
                  ),
                ),

                // Content Area
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Profile Information Section
                                ProfileForm(
                                  nameCtrl: _nameController,
                                  idCtrl: _studentIdController,
                                  phoneCtrl: _phoneController,
                                  isSaving: _isSaving,
                                  onSave: _saveProfile,
                                ),

                                const SizedBox(height: 24),

                                // Security Section
                                const SecuritySection(),
                              ],
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}