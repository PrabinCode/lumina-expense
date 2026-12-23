import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/services/app_log_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/sonner_toast.dart';

import 'features/analytics/presentation/screens/analytics_screen.dart';
import 'features/app_lock/data/app_lock_service.dart';
import 'features/app_lock/presentation/screens/app_lock_screen.dart';
import 'features/app_lock/presentation/widgets/privacy_shield_widget.dart';
import 'features/budgets/presentation/screens/budgets_screen.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/onboarding/presentation/screens/onboarding_screen.dart';
import 'core/services/app_update_service.dart';
import 'core/services/quick_shortcut_service.dart';
import 'core/services/receipt_storage_service.dart';
import 'features/backup/services/backup_restore_service.dart';
import 'features/settings/presentation/screens/settings_screen.dart';
import 'features/transactions/presentation/screens/add_transaction_sheet.dart';

import 'features/subscriptions/data/subscription_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _lockPhonesToPortrait();
  AppLogService.initialize();
  QuickShortcutService.initialize();
  runApp(
    const ProviderScope(
      child: LuminaExpenseApp(),
    ),
  );
}

/// Phones stay portrait; tablets/foldables (shortest side >= 600dp) may rotate.
/// Android 16+ ignores orientation locks on large screens anyway.
void _lockPhonesToPortrait() {
  final views = WidgetsBinding.instance.platformDispatcher.views;
  if (views.isNotEmpty) {
    final view = views.first;
    final shortestSide = view.physicalSize.shortestSide / view.devicePixelRatio;
    if (shortestSide >= 600) return;
  }
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
}

class LuminaExpenseApp extends ConsumerWidget {
  const LuminaExpenseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeStateProvider);
    final themeMode = themeState.mode;
    final palette = themeState.palette;

    final lightTheme = AppTheme.buildTheme(
      palette: palette,
      isDark: false,
    );

    final darkTheme = AppTheme.buildTheme(
      palette: palette,
      isDark: true,
      isAmoled: themeMode == AppThemeMode.amoled,
    );

    ThemeMode flutterThemeMode;
    switch (themeMode) {
      case AppThemeMode.light:
        flutterThemeMode = ThemeMode.light;
        break;
      case AppThemeMode.dark:
      case AppThemeMode.amoled:
        flutterThemeMode = ThemeMode.dark;
        break;
      case AppThemeMode.system:
        flutterThemeMode = ThemeMode.system;
        break;
    }

    return MaterialApp(
      title: 'Lumina Expense',
      navigatorKey: QuickShortcutService.navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: flutterThemeMode,
      builder: (context, child) => SonnerToastHost(child: child ?? const SizedBox.shrink()),
      home: const _AppLockGate(),
    );
  }


}

/// Gate widget that shows onboarding, lock screen, or main content based on state.
class _AppLockGate extends ConsumerStatefulWidget {
  const _AppLockGate();

  @override
  ConsumerState<_AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<_AppLockGate> with WidgetsBindingObserver {
  bool _isInBackground = false;
  bool _isOnboarded = true;
  bool _checkedOnboarding = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkOnboardingStatus();
    _checkAutoBackup();
    _checkAppUpdateSilently();
    _checkLegacyReceiptMigration();
  }

  void _checkLegacyReceiptMigration() {
    Future.microtask(() async {
      try {
        await ref.read(receiptStorageServiceProvider).migrateLegacyReceiptsIfNeeded();
      } catch (_) {}
    });
  }

  void _checkAutoBackup() {
    Future.microtask(() async {
      try {
        await ref.read(backupRestoreServiceProvider).checkAndPerformAutoBackup();
      } catch (_) {}
    });
  }

  void _checkAppUpdateSilently() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(appUpdateServiceProvider).checkSilentlyOnStartup(context);
      }
    });
  }

  Future<void> _checkOnboardingStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final onboarded = prefs.getBool('is_onboarded') ?? false;
      if (mounted) {
        setState(() {
          _isOnboarded = onboarded;
          _checkedOnboarding = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _checkedOnboarding = true);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lockService = ref.read(appLockServiceProvider);

    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        lockService.onAppPaused();
        if (lockService.privacyShieldEnabled && lockService.isEnabled && !lockService.isAuthenticating) {
          setState(() => _isInBackground = true);
        }
        break;
      case AppLifecycleState.resumed:
        setState(() => _isInBackground = false);
        lockService.onAppResumed();
        _checkAutoBackup();
        break;
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lockService = ref.watch(appLockServiceProvider);

    // Show loading while lock service or onboarding initializes
    if (!lockService.initialized || !_checkedOnboarding) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // First-time user onboarding
    if (!_isOnboarded) {
      return const OnboardingScreen();
    }

    // Show lock screen if locked
    if (lockService.isEnabled && lockService.isLocked) {
      return const AppLockScreen();
    }

    // Show main content with optional privacy shield overlay
    return PrivacyShieldWidget(
      isActive: _isInBackground,
      child: const MainNavigationShell(),
    );
  }
}

class MainNavigationShell extends ConsumerStatefulWidget {
  const MainNavigationShell({super.key});

  @override
  ConsumerState<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;

  late final AnimationController _tabController =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 200), value: 1);
  late final Animation<double> _tabFade = CurvedAnimation(parent: _tabController, curve: Curves.easeOut);

  void _selectTab(int index) {
    if (index == _currentIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
    _tabController.forward(from: 0);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  final List<Widget> _screens = const [
    DashboardScreen(),
    AnalyticsScreen(),
    BudgetsScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Catch-up on any past-due subscriptions with auto-log enabled
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(subscriptionRepositoryProvider).processAutoLogCatchUp();
    });
  }

  void _openAddTransaction(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      enableDrag: false, // drag-dismiss skips the unsaved-changes prompt
      builder: (context) => const AddTransactionSheet(initialType: 'expense'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keep content clear of side system bars / cutouts in landscape
      body: SafeArea(
        top: false,
        bottom: false,
        child: AnimatedBuilder(
          animation: _tabFade,
          builder: (context, child) => Opacity(
            opacity: _tabFade.value,
            child: Transform.translate(offset: Offset(0, 8 * (1 - _tabFade.value)), child: child),
          ),
          child: IndexedStack(
            index: _currentIndex,
            children: [
              // Hidden tabs pause, so their changes animate when you open them.
              for (int i = 0; i < _screens.length; i++)
                TickerMode(enabled: i == _currentIndex, child: _screens[i]),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddTransaction(context),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 30),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.insert_chart_outlined_rounded),
            selectedIcon: Icon(Icons.insert_chart_rounded),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.track_changes_outlined),
            selectedIcon: Icon(Icons.track_changes_rounded),
            label: 'Budgets',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
