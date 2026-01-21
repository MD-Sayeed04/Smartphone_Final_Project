import 'package:flutter/material.dart';
import '../widgets/login_form.dart';
import '../widgets/signup_form.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // Initialize with 2 tabs (Login at index 0, Signup at index 1)
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background layer with image
          _buildBackground(),
          
          // Gradient overlay for better text contrast
          _buildGradientOverlay(),
          
          // Main content (card with forms)
          _buildMainContent(),
        ],
      ),
    );
  }

  /// Background image with dark tint
  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/login.jpg'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  /// Semi-transparent gradient for text readability
  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF1E3C72).withOpacity(0.8),
            const Color(0xFF2A5298).withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  /// Main card containing logo, tabs, and forms
  Widget _buildMainContent() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 450),
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // App logo
                const Icon(
                  Icons.school,
                  size: 56,
                  color: Color(0xFF1E3C72),
                ),
                const SizedBox(height: 16),
                
                // App title
                const Text(
                  'Academic Tracker',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3C72),
                  ),
                ),
                const SizedBox(height: 8),
                
                // Subtitle
                Text(
                  'Manage your academic progress',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Tab buttons (Login / Signup)
                _buildTabButtons(),
                const SizedBox(height: 24),
                
                // Form content area
                SizedBox(
                  height: _tabController.index == 0 ? 240 : 480,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      LoginForm(onSuccess: () {}),  // Login form
                      SignupForm(                    // Signup form
                        onSuccess: () => _tabController.animateTo(0),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildTabButton(
            label: 'Login',
            index: 0,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildTabButton(
            label: 'Sign Up',
            index: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildTabButton({required String label, required int index}) {
    return GestureDetector(
      onTap: () => _tabController.animateTo(index),
      child: AnimatedBuilder(
        animation: _tabController,
        builder: (context, child) {
          final isSelected = _tabController.index == index;
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: isSelected 
                  ? const Color(0xFF1E3C72) 
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF1E3C72),
                width: 2,
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected 
                    ? Colors.white 
                    : const Color(0xFF1E3C72),
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          );
        },
      ),
    );
  }
}