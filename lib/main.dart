import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:fitness_app/screens/login.dart';
import 'package:fitness_app/screens/signup.dart';
import 'screens/get_started.dart';
import 'utilities/themes.dart';

import 'package:fitness_app/screens/dashboard.dart';
import 'package:fitness_app/screens/profile.dart';
import 'package:fitness_app/screens/settings_screen.dart';
import 'package:fitness_app/screens/nutrition.dart';
import 'package:fitness_app/screens/log_meal.dart';
import 'package:fitness_app/screens/workouts.dart';
import 'package:fitness_app/screens/notifications_screen.dart';
import 'package:fitness_app/screens/reset_password_screen.dart';

import 'package:fitness_app/services/unit_preference_service.dart';
import 'package:fitness_app/services/step_counter_service.dart';
import 'package:fitness_app/services/notification_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  await Permission.activityRecognition.request();
  await Permission.camera.request();
  await Permission.photos.request();

  await NotificationService().init();
  await NotificationService().requestPermission();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
      final event = data.event;
      final session = data.session;

      // Handle password recovery deep link
      if (event == AuthChangeEvent.passwordRecovery) {
        _navigatorKey.currentState?.pushNamedAndRemoveUntil(
          '/reset-password',
          (route) => false,
        );
      }

      // After email verification or normal login, write profile if needed and navigate
      if (event == AuthChangeEvent.signedIn && session != null) {
        final user = session.user;

        // Only create profile if it doesn't already exist
        final existing = await Supabase.instance.client
            .from('profiles')
            .select('id')
            .eq('id', user.id)
            .maybeSingle();

        if (existing == null) {
          final fullName = user.userMetadata?['full_name'] ?? '';
          await Supabase.instance.client.from('profiles').insert({
            'id': user.id,
            'full_name': fullName,
          });
        }

        // Redirect to dashboard
        _navigatorKey.currentState?.pushNamedAndRemoveUntil(
          '/dashboard',
          (route) => false,
        );
      }

      // Handle sign out — send back to get started screen
      if (event == AuthChangeEvent.signedOut) {
        _navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const GetStartedScreen()),
          (route) => false,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UnitPreferenceService()),
        ChangeNotifierProvider(create: (_) => StepCounterService()),
      ],
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        title: 'Kinetic Fitness',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: getStartScreen(),
        routes: {
          '/signup': (context) => const SignupScreen(),
          '/login': (context) => const LoginScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/settings': (context) => const SettingsScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/nutrition': (context) => const NutritionScreen(),
          '/logMeal': (context) => const LogMealScreen(mealType: 'Breakfast'),
          '/workouts': (context) => const WorkoutScreen(),
          '/notifications': (context) => const NotificationsScreen(),
          '/reset-password': (context) => const ResetPasswordScreen(),
        },
      ),
    );
  }

  Widget getStartScreen() {
    final session = Supabase.instance.client.auth.currentSession;
    return session != null ? const DashboardScreen() : const GetStartedScreen();
  }
}