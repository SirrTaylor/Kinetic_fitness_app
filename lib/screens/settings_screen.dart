import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utilities/themes.dart';
import '../widgets/generic_edit_modal.dart';
import '../services/unit_preference_service.dart';
import 'legal.dart';
import 'package:fitness_app/services/step_counter_service.dart';
import 'notifications_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // ── Update a single profile field in Supabase ─────────────
  Future<void> _updateProfile(BuildContext context, String column, dynamic value) async {
    final client = Supabase.instance.client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) return;

    try {
      await client.from('profiles').update({column: value}).eq('id', userId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated!')),
        );
      }
    } on PostgrestException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Database error: ${e.message}'), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating profile: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  // ── Sign Out ──────────────────────────────────────────────
 Future<void> _signOut(BuildContext context) async {
  // NEW: reset step state before signing out so it doesn't bleed into the next user
  await context.read<StepCounterService>().reloadForCurrentUser();
  await Supabase.instance.client.auth.signOut();
  if (context.mounted) {
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
  }
}

  // ── Delete Account ────────────────────────────────────────
  Future<void> _deleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('DELETE ACCOUNT?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('This action is permanent. All your data will be lost forever.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('DELETE', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final client = Supabase.instance.client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) return;

    try {
      await client.from('nutrition_records').delete().eq('user_id', userId);
      await client.from('profiles').delete().eq('id', userId);
      await client.auth.signOut();
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
      }
    } on PostgrestException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Database error: ${e.message}'), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting account: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  // ── Height input — handles both metric and imperial ───────
  void _showHeightInput(BuildContext context, UnitPreferenceService unitService) {
    if (unitService.isImperial) {
      // Two fields: feet and inches
      final feetController = TextEditingController();
      final inchesController = TextEditingController();

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 20,
            left: 25,
            right: 25,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('HEIGHT', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: feetController,
                      keyboardType: TextInputType.number,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: '5',
                        suffixText: 'ft',
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: inchesController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '11',
                        suffixText: 'in',
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    final feet = int.tryParse(feetController.text) ?? 0;
                    final inches = int.tryParse(inchesController.text) ?? 0;
                    final cm = unitService.feetInchesToCm(feet, inches);
                    _updateProfile(context, 'height_cm', cm);
                    context.read<StepCounterService>().updateStrideFromHeight(cm);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text('SAVE CHANGES', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      // Metric: single cm field
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: GenericEditModal(
            title: 'Height',
            hintText: 'Enter your height',
            suffixText: 'cm',
            keyboardType: TextInputType.number,
            onSave: (value) {
              final cm = double.tryParse(value) ?? 0;
              _updateProfile(context, 'height_cm', cm);
              context.read<StepCounterService>().updateStrideFromHeight(cm);
            },
          ),
        ),
      );
    }
  }

  // ── Weight input — handles both metric and imperial ───────
  void _showWeightInput(BuildContext context, UnitPreferenceService unitService) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: GenericEditModal(
          title: 'Weight',
          hintText: unitService.isImperial ? 'Enter your weight in lbs' : 'Enter your weight',
          suffixText: unitService.isImperial ? 'lbs' : 'kg',
          keyboardType: TextInputType.number,
          onSave: (value) {
            final input = double.tryParse(value) ?? 0;
            final kg = unitService.isImperial ? unitService.lbsToKg(input) : input;
            _updateProfile(context, 'weight_kg', kg);
          },
        ),
      ),
    );
  }

  // ── Generic edit modal ────────────────────────────────────
  void _showEditModal(
    BuildContext context,
    String title,
    String hint,
    String suffix,
    TextInputType type,
    String column, {
    dynamic Function(String)? transform,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: GenericEditModal(
          title: title,
          hintText: hint,
          suffixText: suffix,
          keyboardType: type,
          onSave: (value) {
            final parsed = transform != null ? transform(value) : value;
            _updateProfile(context, column, parsed);
          },
        ),
      ),
    );
  }

  // ── Date Picker ───────────────────────────────────────────
  Future<void> _showDatePicker(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 1, 12),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.teal),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final formatted = picked.toIso8601String().split('T')[0];
      // ignore: use_build_context_synchronously
      _updateProfile(context, 'date_of_birth', formatted);
    }
  }

  // ── Change Password ────────────────────────────────────────
void _showChangePasswordModal(BuildContext context) {
  final passwordController = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 20,
        left: 25,
        right: 25,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('NEW PASSWORD', 
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
          const SizedBox(height: 15),
          TextField(
            controller: passwordController,
            obscureText: true,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Enter at least 6 characters',
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: () async {
                final newPassword = passwordController.text.trim();
                if (newPassword.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password must be at least 6 characters')),
                  );
                  return;
                }

                try {
                  await Supabase.instance.client.auth.updateUser(
                    UserAttributes(password: newPassword),
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Password updated successfully!')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text('UPDATE PASSWORD', 
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    ),
  );
}
  void _showCalorieGoalInput(BuildContext context) {
    final controller = TextEditingController();

    // Pre-fill with current value from Supabase
    Supabase.instance.client
        .from('profiles')
        .select('calorie_goal')
        .eq('id', Supabase.instance.client.auth.currentUser!.id)
        .maybeSingle()
        .then((data) {
      if (data != null && data['calorie_goal'] != null) {
        controller.text = data['calorie_goal'].toString();
      }
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          top: 20,
          left: 25,
          right: 25,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('CALORIE GOAL', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
            const SizedBox(height: 6),
            const Text('Set your daily calorie target for nutrition tracking.',
                style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 20),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                hintText: '2400',
                suffixText: 'kcal',
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () async {
                  final goal = int.tryParse(controller.text.trim());
                  if (goal == null || goal < 500 || goal > 10000) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter a valid calorie goal (500–10000)')),
                    );
                    return;
                  }
                  Navigator.pop(context);
                  await _updateProfile(context, 'calorie_goal', goal);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.teal,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('SAVE GOAL',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UnitPreferenceService(),
      child: Consumer<UnitPreferenceService>(
        builder: (context, unitService, _) {
          return Scaffold(
            backgroundColor: AppColors.offWhite,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.black),
              title: const Text('SETTINGS',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, letterSpacing: 1)),
            ),
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text('BIOMETRICS & GOALS',
                    style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 15),

                // ── Unit toggle ──────────────────────────────
                Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.teal.withValues(alpha: 0.1),
                      child: const Icon(Icons.straighten, color: AppColors.teal, size: 20),
                    ),
                    title: const Text('Unit System', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(unitService.isImperial ? 'Imperial (lbs, ft/in)' : 'Metric (kg, cm)',
                        style: const TextStyle(fontSize: 12)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('KG', style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: unitService.isMetric ? AppColors.teal : Colors.grey,
                        )),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => unitService.setUnitSystem(
                            unitService.isImperial ? UnitSystem.metric : UnitSystem.imperial,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 44,
                            height: 24,
                            decoration: BoxDecoration(
                              color: unitService.isImperial ? AppColors.teal : Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: AnimatedAlign(
                              duration: const Duration(milliseconds: 200),
                              alignment: unitService.isImperial ? Alignment.centerRight : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.all(2),
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text('LBS', style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: unitService.isImperial ? AppColors.teal : Colors.grey,
                        )),
                      ],
                    ),
                  ),
                ),

                _buildSettingsTile(Icons.cake_outlined, 'Date of Birth', 'Update your date of birth',
                    () => _showDatePicker(context)),
                _buildSettingsTile(
                    Icons.height,
                    'Height',
                    unitService.isImperial ? 'Enter in feet & inches' : 'Enter in centimetres',
                    () => _showHeightInput(context, unitService)),
                _buildSettingsTile(
                    Icons.monitor_weight_outlined,
                    'Weight',
                    unitService.isImperial ? 'Enter in pounds' : 'Enter in kilograms',
                    () => _showWeightInput(context, unitService)),
                _buildSettingsTile(Icons.wc_outlined, 'Gender', 'Update your gender',
                    () => _showEditModal(context, 'Gender', 'Enter your gender', '', TextInputType.text, 'gender')),
                _buildSettingsTile(Icons.local_fire_department_outlined, 'Calorie Goal', 'Set your daily calorie target',
                    () => _showCalorieGoalInput(context)),

                const SizedBox(height: 30),
                const Text('ACCOUNT & SECURITY',
                    style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 15),
                _buildSettingsTile(Icons.notifications_active_outlined, 'Notifications & Reminders',
                    'Manage alerts and daily nudges', () {Navigator.push(context,MaterialPageRoute(builder: (_) => const NotificationsScreen()),);}),
                _buildSettingsTile(
                    Icons.lock_outline, 'Change Password', 'Update your login credentials', () => _showChangePasswordModal(context),),
                _buildSettingsTile(Icons.verified_user_outlined, 'Enable MFA', 'Two-factor authentication', () {}),

                const SizedBox(height: 30),
                const Text('LEGAL', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 15),
                _buildSettingsTile(Icons.privacy_tip_outlined, 'Privacy Policy', 'How we handle your data',
                    () => Navigator.push(context,MaterialPageRoute(builder: (context) => const LegalScreen(title: 'Privacy Policy', assetPath: 'assets/privacy_policy.md'),),),),
                _buildSettingsTile(Icons.description_outlined, 'Terms & Conditions',
                    'Legal agreement for using Kinetic', () => Navigator.push(context,MaterialPageRoute(builder: (context) => const LegalScreen(title: 'Terms & Conditions', assetPath: 'assets/terms.md'),),),),
                const SizedBox(height: 30),
                const Text('DANGER ZONE',
                    style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 15),
                _buildSettingsTile(Icons.delete_forever_outlined, 'Delete Account', 'Permanently remove your data',
                    () => _deleteAccount(context),
                    isDestructive: true),
                _buildSettingsTile(Icons.logout, 'Sign Out', 'Securely log out of Kinetic',
                    () => _signOut(context),
                    isDestructive: true),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, String subtitle, VoidCallback onTap,
      {bool isDestructive = false}) {
    Color mainColor = isDestructive ? Colors.redAccent : Colors.black;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: mainColor.withValues(alpha: 0.1),
          child: Icon(icon, color: mainColor, size: 20),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: mainColor)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: Icon(Icons.chevron_right, color: Colors.grey.withValues(alpha: 0.5)),
      ),
    );
  }
}