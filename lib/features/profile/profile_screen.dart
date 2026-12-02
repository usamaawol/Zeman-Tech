import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/app_card.dart';
import '../../routes/app_routes.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text('User Profile', style: AppTypography.h1),
        const SizedBox(height: 4),
        const Text(
          'Manage your preferences and account',
          style: AppTypography.bodyMedium,
        ),
        const SizedBox(height: 24),
        AppCard(
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.primaryAccent,
                      AppColors.secondaryAccent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 32,
                  color: AppColors.primaryBackground,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Zeman Tech User', style: AppTypography.h3),
                    const SizedBox(height: 4),
                    const Text(
                      'Standard Explorer',
                      style: AppTypography.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.settings);
          },
          child: const Row(
            children: [
              Icon(Icons.settings_rounded, color: AppColors.primaryAccent),
              SizedBox(width: 16),
              Expanded(child: Text('Settings', style: AppTypography.bodyLarge)),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
        AppCard(
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.about);
          },
          child: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.primaryAccent),
              SizedBox(width: 16),
              Expanded(
                child: Text('About Zeman Tech', style: AppTypography.bodyLarge),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
        AppCard(
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.privacyPolicy);
          },
          child: const Row(
            children: [
              Icon(Icons.privacy_tip_outlined, color: AppColors.primaryAccent),
              SizedBox(width: 16),
              Expanded(
                child: Text('Privacy Policy', style: AppTypography.bodyLarge),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
        AppCard(
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.terms);
          },
          child: const Row(
            children: [
              Icon(Icons.description_outlined, color: AppColors.primaryAccent),
              SizedBox(width: 16),
              Expanded(
                child: Text('Terms of Service', style: AppTypography.bodyLarge),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
