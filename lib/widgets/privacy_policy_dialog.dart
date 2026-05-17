import 'package:flutter/material.dart';
import '../utilities/themes.dart';

class PrivacyPolicyDialog extends StatelessWidget {
  const PrivacyPolicyDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxHeight: 500),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.teal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.privacy_tip, color: AppColors.teal, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'PRIVACY POLICY',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
            const Divider(height: 24),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSection(
                      '1. DATA COLLECTION',
                      'We collect the following information to provide and improve our services:\n'
                      '• Personal information (name, email, date of birth)\n'
                      '• Fitness data (workouts, steps, nutrition logs)\n'
                      '• Device information (for step counting)\n'
                      '• Health metrics (weight, height, fitness goals)',
                    ),
                    const SizedBox(height: 20),
                    _buildSection(
                      '2. HOW WE USE YOUR DATA',
                      'Your data helps us:\n'
                      '• Track your fitness progress\n'
                      '• Provide personalized workout recommendations\n'
                      '• Send reminders and notifications (with your permission)\n'
                      '• Improve our app features and user experience',
                    ),
                    const SizedBox(height: 20),
                    _buildSection(
                      '3. DATA STORAGE & SECURITY',
                      '• All data is encrypted in transit and at rest\n'
                      '• Your information is stored securely on Supabase servers\n'
                      '• We never share your personal data with third parties\n'
                      '• You can request data deletion at any time',
                    ),
                    const SizedBox(height: 20),
                    _buildSection(
                      '4. YOUR RIGHTS',
                      'You have the right to:\n'
                      '• Access your personal data\n'
                      '• Correct inaccurate information\n'
                      '• Delete your account and all associated data\n'
                      '• Opt-out of notifications',
                    ),
                    const SizedBox(height: 20),
                    _buildSection(
                      '5. CONTACT US',
                      'For privacy concerns or questions:\n'
                      'Email: privacy@kinetic.com\n'
                      'Last updated: December 2024',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.teal,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('I UNDERSTAND', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.teal),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.black87),
        ),
      ],
    );
  }
}