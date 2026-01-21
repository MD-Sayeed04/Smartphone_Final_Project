import 'package:flutter/material.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/utils/validators.dart';

/// ============================================================================
/// SIGNUP FORM WIDGET
/// ============================================================================
/// Handles new user registration
/// Creates auth account and profile record in database

class SignupForm extends StatefulWidget {
  final VoidCallback onSuccess; // Called after successful signup
  
  const SignupForm({super.key, required this.onSuccess});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  // ========== DEPENDENCIES ==========
  final _supabase = SupabaseService();
  
  // ========== CONTROLLERS ==========
  final _nameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  // ========== STATE ==========
  bool _loading = false;
  bool _showPassword = false;

  @override
  void dispose() {
    _nameController.dispose();
    _studentIdController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  
  Future<void> _handleSignup() async {
    if (!Validators.isNotEmpty(_nameController.text)) {
      _showMessage('Please enter your full name');
      return;
    }
    
    if (!Validators.isNotEmpty(_studentIdController.text)) {
      _showMessage('Please enter your student ID');
      return;
    }
    
    if (!Validators.isNotEmpty(_phoneController.text)) {
      _showMessage('Please enter your phone number');
      return;
    }
    
    if (!Validators.isValidEmail(_emailController.text.trim())) {
      _showMessage('Please enter a valid email address');
      return;
    }
    
    if (!Validators.isValidPassword(_passwordController.text)) {
      _showMessage('Password must be at least 6 characters long');
      return;
    }

    setState(() => _loading = true);

    try {
      final response = await _supabase.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (response.user == null) {
        _showMessage('Signup failed. Please try again.');
        return;
      }

      await _supabase.client.from('profiles').insert({
        'id': response.user!.id,
        'name': _nameController.text.trim(),
        'full_name': _nameController.text.trim(),
        'student_id': _studentIdController.text.trim(),
        'phone_number': _phoneController.text.trim(),
      });

      _showMessage('Signup successful! Please login.', isError: false);
      _clearFields();
      
      widget.onSuccess();
      
    } catch (e) {
      _showMessage('Signup error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _clearFields() {
    _nameController.clear();
    _studentIdController.clear();
    _phoneController.clear();
    _emailController.clear();
    _passwordController.clear();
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
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          const SizedBox(height: 8),
          
          _buildTextField(
            controller: _nameController,
            label: 'Full Name',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 12),
          
          _buildTextField(
            controller: _studentIdController,
            label: 'Student ID',
            icon: Icons.badge_outlined,
          ),
          const SizedBox(height: 12),
          
          _buildTextField(
            controller: _phoneController,
            label: 'Phone Number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          
          _buildTextField(
            controller: _emailController,
            label: 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          
          _buildTextField(
            controller: _passwordController,
            label: 'Password',
            icon: Icons.lock_outline,
            obscureText: !_showPassword,
            suffixIcon: IconButton(
              icon: Icon(
                _showPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                size: 20,
              ),
              onPressed: () => setState(() => _showPassword = !_showPassword),
            ),
          ),
          const SizedBox(height: 24),
          
          _loading
              ? const CircularProgressIndicator()
              : _buildSignupButton(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1E3C72), width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  /// Signup button
  Widget _buildSignupButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _handleSignup,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E3C72),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: const Text(
          'Sign Up',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}