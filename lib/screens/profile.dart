import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import '../utilities/themes.dart';
import '../services/unit_preference_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  Future<Map<String, dynamic>> _getProfileData() async {
    final client = Supabase.instance.client;
    final userId = client.auth.currentUser!.id;

    final profile = await client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();

    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30)).toIso8601String();
    final records = await client
        .from('nutrition_records')
        .select()
        .eq('user_id', userId)
        .gte('recorded_at', thirtyDaysAgo);

    final List loggedDays = (records as List)
        .map((r) => (r['recorded_at'] as String).split('T')[0])
        .toSet()
        .toList();

    int streak = 0;
    final today = DateTime.now();
    for (int i = 0; i < 365; i++) {
      final day = today.subtract(Duration(days: i)).toIso8601String().split('T')[0];
      if (loggedDays.contains(day)) {
        streak++;
      } else {
        break;
      }
    }

    return {
      'profile': profile,
      'totalLogs': records.length,
      'activeDays': loggedDays.length,
      'streak': streak,
    };
  }

  String _formatMemberSince(String? dateStr) {
    if (dateStr == null) return 'MEMBER';
    final dt = DateTime.tryParse(dateStr);
    if (dt == null) return 'MEMBER';
    const months = ['JAN','FEB','MAR','APR','MAY','JUN','JUL','AUG','SEP','OCT','NOV','DEC'];
    return 'MEMBER SINCE ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatDob(String? dobStr) {
    if (dobStr == null) return 'N/A';
    final dt = DateTime.tryParse(dobStr);
    if (dt == null) return 'N/A';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UnitPreferenceService>(
      builder: (context, unitService, _) {
        return FutureBuilder<Map<String, dynamic>>(
          future: _getProfileData(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final profile = snapshot.data!['profile'] as Map<String, dynamic>;
            final int totalLogs = snapshot.data!['totalLogs'];
            final int activeDays = snapshot.data!['activeDays'];
            final int streak = snapshot.data!['streak'];

            final String fullName = profile['full_name'] ?? 'Athlete';
            final String? createdAt = profile['created_at'];
            final String? goal = profile['goal'];
            final double? weightKg = (profile['weight_kg'] as num?)?.toDouble();
            final double? heightCm = (profile['height_cm'] as num?)?.toDouble();
            final String? gender = profile['gender'];
            final String? dob = profile['date_of_birth'];

            return RefreshIndicator(
              onRefresh: () async => setState(() {}),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(left: 25, right: 25, top: 10, bottom: 130),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    CircleAvatar(
                      radius: 60,
                      backgroundColor: AppColors.teal,
                      child: Text(
                        fullName.isNotEmpty ? fullName[0].toUpperCase() : '?',
                        style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Text('ATHLETE PROFILE',
                        style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold, fontSize: 12)),
                    Text(fullName.toUpperCase(),
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(_formatMemberSince(createdAt),
                              style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Bio tiles row 1 — height & weight (unit-aware)
                    Row(
                      children: [
                        _buildBioTile('HEIGHT', unitService.formatHeight(heightCm), Icons.height),
                        const SizedBox(width: 15),
                        _buildBioTile('WEIGHT', unitService.formatWeight(weightKg), Icons.monitor_weight_outlined),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // Bio tiles row 2 — gender & DOB
                    Row(
                      children: [
                        _buildBioTile('GENDER',
                            gender != null ? gender[0].toUpperCase() + gender.substring(1) : 'N/A',
                            Icons.wc_outlined),
                        const SizedBox(width: 15),
                        _buildBioTile('D.O.B', _formatDob(dob), Icons.cake_outlined),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // Daily target card
                    Container(
                      padding: const EdgeInsets.all(25),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1C19),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('DAILY TARGET',
                              style: TextStyle(color: Colors.white60, fontWeight: FontWeight.bold, fontSize: 10)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Diet Calories',
                                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                              Text(
                                goal != null ? goal.toUpperCase() : '2,400 kcal',
                                style: TextStyle(
                                    color: AppColors.lightGreen, fontSize: 20, fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Stats at a Glance', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                        Text('LAST 30 DAYS',
                            style: TextStyle(color: AppColors.teal, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 20),

                    _buildStatCard('MEALS LOGGED', '$totalLogs', 'Entries', Icons.restaurant_menu,
                        Colors.white, Colors.black, totalLogs > 0 ? '+$totalLogs' : null),
                    const SizedBox(height: 15),
                    _buildStatCard('ACTIVE DAYS', '$activeDays', 'Days', Icons.emoji_events,
                        AppColors.darkGreen, Colors.white, null),
                    const SizedBox(height: 15),
                    _buildStatCard('CURRENT STREAK', '$streak', 'Days', Icons.bolt,
                        Colors.blue.shade100, Colors.black, null),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBioTile(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppColors.teal),
            const SizedBox(height: 12),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, String unit, IconData icon, Color bg, Color textCol,
      String? badge) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
        boxShadow: bg == Colors.white
            ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                backgroundColor: textCol.withValues(alpha: 0.1),
                child: Icon(icon, color: textCol, size: 20),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(badge,
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(label,
              style: TextStyle(color: textCol.withValues(alpha: 0.6), fontSize: 12, fontWeight: FontWeight.bold)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: TextStyle(color: textCol, fontSize: 40, fontWeight: FontWeight.w900)),
              const SizedBox(width: 8),
              Text(unit, style: TextStyle(color: textCol.withValues(alpha: 0.6), fontSize: 16)),
            ],
          ),
        ],
      ),
    );
  }
}