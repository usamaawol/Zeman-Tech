import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppBar(
                title: const Text('Settings'),
                leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12.0),
                      child: Text(
                        'Preferences (Demo Placeholders)',
                        style: AppTypography.caption,
                      ),
                    ),
                    AppCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dark Mode (Default)',
                                style: AppTypography.bodyLarge,
                              ),
                              SizedBox(height: 2),
                              Text(
                                'UI Placeholder',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                          Switch(
                            value: true,
                            onChanged: (val) {},
                            activeThumbColor: AppColors.primaryAccent,
                          ),
                        ],
                      ),
                    ),
                    AppCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Push Notifications',
                                style: AppTypography.bodyLarge,
                              ),
                              SizedBox(height: 2),
                              Text(
                                'UI Placeholder',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                          Switch(
                            value: false,
                            onChanged: (val) {},
                            activeThumbColor: AppColors.primaryAccent,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
