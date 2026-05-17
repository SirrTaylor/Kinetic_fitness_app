import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fitness_app/services/notification_preferences_service.dart';
import '../utilities/themes.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NotificationPreferencesService(),
      child: Consumer<NotificationPreferencesService>(
        builder: (context, service, _) {
          return Scaffold(
            backgroundColor: AppColors.offWhite,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.black),
              title: const Text('NOTIFICATIONS',
                  style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1)),
            ),
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Choose which notifications you want and customise when they fire.',
                  style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 24),

                _buildSectionLabel('ACTIVITY'),
                _buildStepCard(context, service),
                _buildWorkoutCard(context, service),
                _buildInactivityCard(context, service),

                const SizedBox(height: 8),
                _buildSectionLabel('HEALTH'),
                _buildHydrationCard(context, service),

                const SizedBox(height: 8),
                _buildSectionLabel('MILESTONES'),
                _buildGoalCard(context, service),

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionLabel(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(label,
            style: const TextStyle(
                color: AppColors.teal,
                fontWeight: FontWeight.bold,
                fontSize: 11,
                letterSpacing: 1)),
      );

  // ── Step reminder card ─────────────────────────────────────
  Widget _buildStepCard(BuildContext context, NotificationPreferencesService s) {
    return _NotifCard(
      icon: Icons.directions_walk,
      title: 'Daily Step Reminder',
      subtitle: 'A daily nudge to hit your step goal',
      enabled: s.stepEnabled,
      onToggle: (v) => s.setStepEnabled(v),
      children: s.stepEnabled
          ? [
              _TimeTile(
                label: 'Reminder time',
                time: s.stepTime,
                onTap: () async {
                  final picked = await showTimePicker(
                      context: context, initialTime: s.stepTime);
                  if (picked != null) s.setStepTime(picked);
                },
                formatted: s.formatTime(s.stepTime),
              ),
            ]
          : [],
    );
  }

  // ── Workout reminder card ──────────────────────────────────
  Widget _buildWorkoutCard(BuildContext context, NotificationPreferencesService s) {
    return _NotifCard(
      icon: Icons.fitness_center,
      title: 'Workout Reminder',
      subtitle: 'Daily reminder to complete your workout',
      enabled: s.workoutEnabled,
      onToggle: (v) => s.setWorkoutEnabled(v),
      children: s.workoutEnabled
          ? [
              _TimeTile(
                label: 'Reminder time',
                time: s.workoutTime,
                onTap: () async {
                  final picked = await showTimePicker(
                      context: context, initialTime: s.workoutTime);
                  if (picked != null) s.setWorkoutTime(picked);
                },
                formatted: s.formatTime(s.workoutTime),
              ),
            ]
          : [],
    );
  }

  // ── Inactivity nudge card ──────────────────────────────────
  Widget _buildInactivityCard(BuildContext context, NotificationPreferencesService s) {
    return _NotifCard(
      icon: Icons.airline_seat_recline_normal,
      title: 'Inactivity Nudge',
      subtitle: 'Alert you when you\'ve been still too long',
      enabled: s.inactivityEnabled,
      onToggle: (v) => s.setInactivityEnabled(v),
      children: s.inactivityEnabled
          ? [
              _IntervalTile(
                label: 'Nudge after',
                value: s.inactivityHours,
                unit: 'hours inactive',
                options: const [1, 2, 3, 4],
                onChanged: (v) => s.setInactivityHours(v),
              ),
            ]
          : [],
    );
  }

  // ── Hydration card ─────────────────────────────────────────
  Widget _buildHydrationCard(BuildContext context, NotificationPreferencesService s) {
    return _NotifCard(
      icon: Icons.water_drop_outlined,
      title: 'Hydration Reminders',
      subtitle: 'Regular reminders to drink water throughout the day',
      enabled: s.hydrationEnabled,
      onToggle: (v) => s.setHydrationEnabled(v),
      children: s.hydrationEnabled
          ? [
              _TimeTile(
                label: 'Starting from',
                time: s.hydrationTime,
                onTap: () async {
                  final picked = await showTimePicker(
                      context: context, initialTime: s.hydrationTime);
                  if (picked != null) s.setHydrationTime(picked);
                },
                formatted: s.formatTime(s.hydrationTime),
              ),
              _IntervalTile(
                label: 'Remind every',
                value: s.hydrationIntervalHours,
                unit: 'hours',
                options: const [1, 2, 3, 4],
                onChanged: (v) => s.setHydrationInterval(v),
              ),
            ]
          : [],
    );
  }

  // ── Goal achieved card ─────────────────────────────────────
  Widget _buildGoalCard(BuildContext context, NotificationPreferencesService s) {
    return _NotifCard(
      icon: Icons.emoji_events_outlined,
      title: 'Goal Achieved',
      subtitle: 'Celebrate when you hit your daily step goal',
      enabled: s.goalEnabled,
      onToggle: (v) => s.setGoalEnabled(v),
      children: [],
    );
  }
}

// ── Reusable card shell ────────────────────────────────────────
class _NotifCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final ValueChanged<bool> onToggle;
  final List<Widget> children;

  const _NotifCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onToggle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: enabled
            ? Border.all(color: AppColors.teal.withValues(alpha: 0.4), width: 1.5)
            : Border.all(color: Colors.transparent),
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            leading: CircleAvatar(
              backgroundColor: (enabled ? AppColors.teal : Colors.grey)
                  .withValues(alpha: 0.1),
              child: Icon(icon,
                  color: enabled ? AppColors.teal : Colors.grey, size: 20),
            ),
            title: Text(title,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: enabled ? Colors.black : Colors.grey.shade500)),
            subtitle: Text(subtitle,
                style: const TextStyle(fontSize: 12)),
            trailing: Switch(
              value: enabled,
              onChanged: onToggle,
              activeColor: AppColors.teal,
            ),
          ),
          if (children.isNotEmpty) ...[
            Divider(height: 1, color: Colors.grey.shade100),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Column(children: children),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Time row ───────────────────────────────────────────────────
class _TimeTile extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;
  final String formatted;

  const _TimeTile({
    required this.label,
    required this.time,
    required this.onTap,
    required this.formatted,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 13, color: Colors.black87)),
            Row(
              children: [
                Text(formatted,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.teal)),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Interval selector row ──────────────────────────────────────
class _IntervalTile extends StatelessWidget {
  final String label;
  final int value;
  final String unit;
  final List<int> options;
  final ValueChanged<int> onChanged;

  const _IntervalTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.black87)),
          Row(
            children: options.map((o) {
              final selected = o == value;
              return GestureDetector(
                onTap: () => onChanged(o),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.teal : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${o}h',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: selected ? Colors.white : Colors.grey,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}