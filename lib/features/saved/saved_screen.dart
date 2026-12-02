import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/app_card.dart';
import '../../routes/app_routes.dart';
import '../../data/app_repository.dart';
import '../../data/i_app_repository.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({Key? key}) : super(key: key);

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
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
    final savedIds = _repository.savedAppIds;
    final savedApps = _repository.allApps
        .where((app) => savedIds.contains(app.id))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text('Saved Applications', style: AppTypography.h1),
        const SizedBox(height: 4),
        const Text(
          'Your bookmarked discovery items',
          style: AppTypography.bodyMedium,
        ),
        const SizedBox(height: 20),
        savedApps.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bookmark_border_rounded,
                        size: 64,
                        color: AppTypography.caption.color,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No Saved Applications Yet',
                        style: AppTypography.h3,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Bookmark applications while exploring to access them quickly here.',
                        style: AppTypography.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: savedApps.length,
                itemBuilder: (context, index) {
                  final app = savedApps[index];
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
                            color: AppColors.primaryAccent.withOpacity(0.2),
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
                              const SizedBox(height: 4),
                              Text(app.category, style: AppTypography.caption),
                              const SizedBox(height: 4),
                              Text(
                                'Code: ${app.discoveryCode}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.primaryAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.bookmark_rounded,
                            color: AppColors.primaryAccent,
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
