import 'package:flutter/material.dart';
import 'state/app_state.dart';
import 'state/state_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/custom_bottom_nav.dart';
import 'screens/home_screen.dart';
import 'screens/gt_mode_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/onboarding_screens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}
class _MyAppState extends State<MyApp> {
  final AppState _appState = AppState();

  @override
  Widget build(BuildContext context) {
    return AppStateProvider(
      notifier: _appState,
      child: MaterialApp(
        title: 'Sinus Core Medical Prep',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AppEntryWrapper(),
      ),
    );
  }
}

class AppEntryWrapper extends StatelessWidget {
  const AppEntryWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    
    // Validate onboarding requirements
    if (appState.isRegistered &&
        appState.isPhoneVerified &&
        appState.isLoggedIn &&
        appState.isMedicalIdUploaded &&
        appState.medicalIdVerificationStatus == 'approved' &&
        appState.isSubscriptionPaid) {
      return const MainLayoutScreen();
    } else {
      return const OnboardingWizardScreen();
    }
  }
}

class MainLayoutScreen extends StatelessWidget {
  const MainLayoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    
    // Choose active screen body based on bottom nav index
    Widget bodyWidget;
    switch (appState.currentIndex) {
      case 0:
        bodyWidget = const GTModeScreen();
        break;
      case 2:
        bodyWidget = const ProfileScreen();
        break;
      case 1:
      default:
        bodyWidget = const HomeScreen();
        break;
    }

    return Scaffold(
      // Smooth PageTransition wrapper
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(appState.currentIndex),
          child: bodyWidget,
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(),
    );
  }
}
