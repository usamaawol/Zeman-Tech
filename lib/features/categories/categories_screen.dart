import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/app_card.dart';
import '../../data/app_repository.dart';
import '../../data/i_app_repository.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final IAppRepository repository = AppRepository();

    final List<Map<String, dynamic>> categories = [
      {
        'name': 'Utilities',
        'icon': Icons.build_rounded,
        'count': '${repository.getAppsByCategory('Utilities').length} apps',
      },
      {
        'name': 'AI Tools',
        'icon': Icons.psychology_rounded,
        'count': '${repository.getAppsByCategory('AI Tools').length} apps',
      },
      {
        'name': 'Security',
        'icon': Icons.security_rounded,
        'count': '${repository.getAppsByCategory('Security').length} apps',
      },
      {
        'name': 'Productivity',
        'icon': Icons.task_alt_rounded,
        'count': '${repository.getAppsByCategory('Productivity').length} apps',
      },
      {
        'name': 'Development',
        'icon': Icons.code_rounded,
        'count': '${repository.getAppsByCategory('Development').length} apps',
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text('Categories', style: AppTypography.h1),
        const SizedBox(height: 4),
        const Text(
          'Browse applications by category',
          style: AppTypography.bodyMedium,
        ),
        const SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.3,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final cat = categories[index];
            return AppCard(
              onTap: () {
                final categoryName = cat['name'] as String;
                repository.selectCategoryForExplore(categoryName);
                repository.navigateToTab(1); // Switch to Explore tab
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    cat['icon'] as IconData,
                    color: AppColors.primaryAccent,
                    size: 32,
                  ),
                  const SizedBox(height: 12),
                  Text(cat['name'] as String, style: AppTypography.h3),
                  const SizedBox(height: 4),
                  Text(cat['count'] as String, style: AppTypography.caption),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
