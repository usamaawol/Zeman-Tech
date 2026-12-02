import 'package:flutter/material.dart';

import '../features/shell/app_shell.dart';
import '../features/search/search_screen.dart';
import '../features/discover/discover_code_screen.dart';
import '../features/details/app_details_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/info/about_screen.dart';
import '../features/info/privacy_policy_screen.dart';
import '../features/info/terms_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_background.dart';
import '../widgets/app_button.dart';
import '../models/app_model.dart';

class AppRoutes {
  static const String home = '/';
  static const String search = '/search';
  static const String discoverCode = '/discover-code';
  static const String appDetails = '/app-details';
  static const String settings = '/settings';
  static const String about = '/about';
  static const String privacyPolicy = '/privacy-policy';
  static const String terms = '/terms';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    final name = routeSettings.name;
    if (name == home) {
      return MaterialPageRoute(
        builder: (_) => const AppShell(),
        settings: routeSettings,
      );
    } else if (name == search) {
      return MaterialPageRoute(
        builder: (_) => const SearchScreen(),
        settings: routeSettings,
      );
    } else if (name == discoverCode) {
      return MaterialPageRoute(
        builder: (_) => const DiscoverCodeScreen(),
        settings: routeSettings,
      );
    } else if (name == appDetails) {
      final app = routeSettings.arguments as AppModel?;
      return MaterialPageRoute(
        builder: (_) => AppDetailsScreen(app: app),
        settings: routeSettings,
      );
    } else if (name == settings) {
      return MaterialPageRoute(
        builder: (_) => const SettingsScreen(),
        settings: routeSettings,
      );
    } else if (name == about) {
      return MaterialPageRoute(
        builder: (_) => const AboutScreen(),
        settings: routeSettings,
      );
    } else if (name == privacyPolicy) {
      return MaterialPageRoute(
        builder: (_) => const PrivacyPolicyScreen(),
        settings: routeSettings,
      );
    } else if (name == terms) {
      return MaterialPageRoute(
        builder: (_) => const TermsScreen(),
        settings: routeSettings,
      );
    } else {
      return onUnknownRoute(routeSettings);
    }
  }

  static Route<dynamic> onUnknownRoute(RouteSettings routeSettings) {
    return MaterialPageRoute(
      builder: (_) => const UnknownRouteScreen(),
      settings: routeSettings,
    );
  }
}

class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 64,
                  color: AppColors.primaryAccent,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Page Not Found',
                  style: AppTypography.h1,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'The requested route could not be found.',
                  style: AppTypography.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                AppButton(
                  text: 'Return Home',
                  icon: Icons.home_rounded,
                  isFullWidth: true,
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.home,
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
