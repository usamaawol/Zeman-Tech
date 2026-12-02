import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../data/app_repository.dart';
import '../../data/i_app_repository.dart';
import '../../models/app_model.dart';

class AppDetailsScreen extends StatefulWidget {
  final AppModel? app;

  const AppDetailsScreen({Key? key, this.app}) : super(key: key);

  @override
  State<AppDetailsScreen> createState() => _AppDetailsScreenState();
}

class _AppDetailsScreenState extends State<AppDetailsScreen> {
  final IAppRepository _repository = AppRepository();

  @override
  void initState() {
    super.initState();
    _repository.addListener(_onRepoChanged);
  }

  @override
  void dispose() {
    _repository.removeListener(_onRepoChanged);
    super.dispose();
  }

  void _onRepoChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Fallback default app if route arguments weren't passed
    final AppModel app = widget.app ?? _repository.allApps.first;
    final bool isSaved = _repository.isSaved(app.id);

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              AppBar(
                title: const Text('Application Details'),
                leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: isSaved
                          ? AppColors.primaryAccent
                          : AppColors.textPrimary,
                    ),
                    onPressed: () {
                      _repository.toggleSaved(app.id);
                    },
                  ),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.primaryAccent,
                                AppColors.secondaryAccent,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.rocket_launch_rounded,
                            size: 40,
                            color: AppColors.primaryBackground,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(app.name, style: AppTypography.h2),
                              const SizedBox(height: 4),
                              Text(
                                'Discovery Code: ${app.discoveryCode}',
                                style: const TextStyle(
                                  color: AppColors.primaryAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Category: ${app.category}',
                                style: AppTypography.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Metadata badges
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildMetadataBadge(
                          'Rating',
                          '${app.rating} ★',
                          '${app.reviewCount} reviews',
                        ),
                        _buildMetadataBadge('Size', app.fileSize, 'Package'),
                        _buildMetadataBadge('Version', app.version, 'Stable'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'About Application',
                            style: AppTypography.h3,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            app.description,
                            style: AppTypography.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Publisher: ${app.publisher}',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Key Features', style: AppTypography.h3),
                          const SizedBox(height: 12),
                          ...app.features.map(
                            (feature) => _buildFeatureItem(feature),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Sticky Bottom Download Action
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.secondaryBackground,
                  border: Border(
                    top: BorderSide(
                      color: AppColors.primaryAccent.withOpacity(0.15),
                    ),
                  ),
                ),
                child: AppButton(
                  text: 'Download on Google Play',
                  icon: Icons.shop_rounded,
                  isFullWidth: true,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Opening Play Store URL: ${app.playStoreUrl} (Demo action)',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetadataBadge(String title, String value, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryAccent.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Text(title, style: AppTypography.caption),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.bodyLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryAccent,
            ),
          ),
          const SizedBox(height: 2),
          Text(subtitle, style: AppTypography.caption),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.success,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppTypography.bodyMedium)),
        ],
      ),
    );
  }
}
