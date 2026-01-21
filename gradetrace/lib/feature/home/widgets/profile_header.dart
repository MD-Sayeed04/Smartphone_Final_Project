
import 'package:flutter/material.dart';

class ProfileHeader extends StatelessWidget {
  final Map<String, dynamic>? profileData;

  const ProfileHeader({
    super.key,
    required this.profileData,
  });

  @override
  Widget build(BuildContext context) {
    final name =
        (profileData?['full_name'] as String?)?.trim().isNotEmpty == true
            ? profileData!['full_name']
            : 'Student';

    final studentId = profileData?['student_id'];

    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'S';

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF1E3C72),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          if (studentId != null && studentId.toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'ID: $studentId',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
