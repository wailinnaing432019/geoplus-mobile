import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_config.dart';
import 'core/l10n/app_strings.dart';
import 'core/providers/locale_provider.dart';
import 'core/services/app_update_service.dart';
import 'core/services/push_notification_service.dart';
import 'core/widgets/update_dialog.dart';
import 'features/attendance/presentation/screens/attendance_history_screen.dart';
import 'features/attendance/presentation/screens/attendance_home_screen.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/guide/presentation/screens/onboarding_walkthrough_screen.dart';
import 'features/leave/presentation/providers/leave_provider.dart';
import 'features/leave/presentation/screens/leave_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (_) {}
  runApp(const ProviderScope(child: GeoPlusApp()));
}

class GeoPlusApp extends ConsumerStatefulWidget {
  const GeoPlusApp({super.key});

  @override
  ConsumerState<GeoPlusApp> createState() => _GeoPlusAppState();
}

class _GeoPlusAppState extends ConsumerState<GeoPlusApp>
    with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  DateTime? _lastUpdateCheckAt;
  bool _isUpdateDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAppVersion();
      ref.read(pushNotificationServiceProvider).initialize().then((_) {
        if (ref.read(authProvider).asData?.value.isAuthenticated == true) {
          ref.read(pushNotificationServiceProvider).syncTokenWithBackend();
        }
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (ref.read(authProvider).asData?.value.isAuthenticated == true) {
        ref.invalidate(leaveProvider);
        ref.read(authProvider.notifier).refreshProfile();
      }
      final shouldRecheck = _lastUpdateCheckAt == null ||
          DateTime.now().difference(_lastUpdateCheckAt!) >
              const Duration(minutes: 15);
      if (shouldRecheck) {
        _checkAppVersion();
      }
    }
  }

  Future<void> _checkAppVersion() async {
    if (_isUpdateDialogOpen) return;
    _lastUpdateCheckAt = DateTime.now();

    final info = await ref.read(appUpdateServiceProvider).checkForUpdate();
    if (!mounted || info == null || !info.hasUpdate || _isUpdateDialogOpen) {
      return;
    }

    final dialogContext = _navigatorKey.currentContext;
    if (dialogContext == null || !dialogContext.mounted) return;

    _isUpdateDialogOpen = true;
    try {
      await showDialog<void>(
        context: dialogContext,
        barrierDismissible: !info.isRequired,
        builder: (_) => UpdateDialog(updateInfo: info),
      );
    } finally {
      _isUpdateDialogOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<AuthState>>(authProvider, (prev, next) {
      final prevUser = prev?.asData?.value.user;
      final nextUser = next.asData?.value.user;
      if (nextUser != null && prevUser?.uuid != nextUser.uuid) {
        ref.read(pushNotificationServiceProvider).syncTokenWithBackend();
      }
    });

    final authAsync = ref.watch(authProvider);
    final onboardingAsync = ref.watch(onboardingSeenProvider);

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'NotoSansMyanmar',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF059669)),
        useMaterial3: true,
      ),
      home: onboardingAsync.when(
        loading: () => const _BrandedSplashScreen(),
        error: (_, _) => _buildAuthGate(authAsync),
        data: (seen) {
          if (!seen) {
            return const OnboardingWalkthroughScreen();
          }
          return _buildAuthGate(authAsync);
        },
      ),
    );
  }

  Widget _buildAuthGate(AsyncValue<AuthState> authAsync) {
    return authAsync.when(
      loading: () => const _BrandedSplashScreen(),
      error: (_, _) => const LoginScreen(),
      data: (state) => state.isAuthenticated && state.user != null
          ? MainShellScreen(key: ValueKey(state.user!.uuid))
          : const LoginScreen(),
    );
  }
}

class _BrandedSplashScreen extends StatelessWidget {
  const _BrandedSplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/images/logo.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              AppConfig.appName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              AppConfig.poweredBy,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF059669),
              ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: Color(0xFF059669)),
          ],
        ),
      ),
    );
  }
}

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  int _selectedIndex = 0;

  static const _screens = <Widget>[
    AttendanceHomeScreen(),
    AttendanceHistoryScreen(),
    LeaveScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        indicatorColor: const Color(0xFFECFDF5),
        onDestinationSelected: (idx) {
          setState(() => _selectedIndex = idx);
          if (idx == 2) {
            ref.invalidate(leaveProvider);
            ref.read(authProvider.notifier).refreshProfile();
          } else if (idx == 3) {
            ref.read(authProvider.notifier).refreshProfile();
          }
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.fingerprint_rounded),
            selectedIcon: const Icon(
              Icons.fingerprint_rounded,
              color: Color(0xFF059669),
            ),
            label: s.tabHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_rounded),
            selectedIcon: const Icon(
              Icons.history_rounded,
              color: Color(0xFF059669),
            ),
            label: s.tabHistory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.event_note_rounded),
            selectedIcon: const Icon(
              Icons.event_note_rounded,
              color: Color(0xFF059669),
            ),
            label: s.tabLeaves,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(
              Icons.person_rounded,
              color: Color(0xFF059669),
            ),
            label: s.tabProfile,
          ),
        ],
      ),
    );
  }
}
