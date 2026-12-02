import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_button.dart';
import '../../widgets/search_field.dart';
import '../../routes/app_routes.dart';
import '../../data/app_repository.dart';
import '../../data/i_app_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
    final featuredApps = _repository.getFeaturedApps();
    final trendingApps = _repository.getTrendingApps();

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Greeting Banner
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hello, Developer 👋',
                  style: AppTypography.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text('Discover Top Apps', style: AppTypography.h1),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primaryAccent.withOpacity(0.3),
                ),
              ),
              child: const Icon(
                Icons.notifications_outlined,
                color: AppColors.primaryAccent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Search trigger
        SearchField(
          readOnly: true,
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.search);
          },
        ),
        const SizedBox(height: 20),

        // Discover by Code Hero Card
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.qr_code_rounded,
                      color: AppColors.primaryAccent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('Have a Discovery Code?', style: AppTypography.h3),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Enter the unique administrator-managed discovery code to instantly access any application.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 16),
              AppButton(
                text: 'Enter Discovery Code',
                icon: Icons.bolt_rounded,
                isFullWidth: true,
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.discoverCode);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Section: Featured Applications
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Featured Applications', style: AppTypography.h2),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.search);
              },
              child: const Text(
                'See All',
                style: TextStyle(color: AppColors.primaryAccent),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        SizedBox(
          height: 195,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: featuredApps.length,
            itemBuilder: (context, index) {
              final app = featuredApps[index];
              final isSaved = _repository.isSaved(app.id);
              return Container(
                width: 280,
                margin: const EdgeInsets.only(right: 16),
                child: AppCard(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.appDetails,
                      arguments: app,
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.primaryAccent.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.rocket_launch_rounded,
                              color: AppColors.primaryAccent,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  app.name,
                                  style: AppTypography.h3,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  app.category,
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: isSaved
                                  ? AppColors.primaryAccent
                                  : AppColors.textSecondary,
                              size: 20,
                            ),
                            onPressed: () {
                              _repository.toggleSaved(app.id);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        app.description,
                        style: AppTypography.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: AppColors.highlight,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${app.rating}',
                                style: AppTypography.caption.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Code: ${app.discoveryCode}',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),

        // Section: Trending & Popular Apps
        const Text('Trending Applications', style: AppTypography.h2),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: trendingApps.length,
          itemBuilder: (context, index) {
            final app = trendingApps[index];
            final isSaved = _repository.isSaved(app.id);
            return AppCard(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.appDetails,
                  arguments: app,
                );
              },
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.secondaryAccent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.apps_rounded,
                      color: AppColors.primaryAccent,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(app.name, style: AppTypography.h3),
                        const SizedBox(height: 2),
                        Text(
                          app.description,
                          style: AppTypography.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppColors.highlight,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text('${app.rating}', style: AppTypography.caption),
                            const SizedBox(width: 12),
                            Text(app.category, style: AppTypography.caption),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: isSaved
                          ? AppColors.primaryAccent
                          : AppColors.textSecondary,
                    ),
                    onPressed: () {
                      _repository.toggleSaved(app.id);
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
