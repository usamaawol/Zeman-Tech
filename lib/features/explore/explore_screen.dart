import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/app_card.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/search_field.dart';
import '../../routes/app_routes.dart';
import '../../data/app_repository.dart';
import '../../data/i_app_repository.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final IAppRepository _repository = AppRepository();
  int _selectedCategoryIndex = 0;
  final List<String> _categories = [
    'All',
    'Utilities',
    'AI Tools',
    'Security',
    'Productivity',
    'Development',
  ];
  String _sortBy = 'Rating'; // 'Rating' or 'Name'

  @override
  void initState() {
    super.initState();
    _repository.addListener(_onRepoChanged);
    _syncCategory();
  }

  @override
  void dispose() {
    _repository.removeListener(_onRepoChanged);
    super.dispose();
  }

  void _syncCategory() {
    final cat = _repository.selectedExploreCategory;
    final index = _categories.indexOf(cat);
    if (index != -1) {
      _selectedCategoryIndex = index;
    }
  }

  void _onRepoChanged() {
    if (mounted) {
      setState(() {
        _syncCategory();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = _categories[_selectedCategoryIndex];
    var apps = _repository.getAppsByCategory(selectedCategory);

    // Sorting logic
    if (_sortBy == 'Rating') {
      apps.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_sortBy == 'Name') {
      apps.sort((a, b) => a.name.compareTo(b.name));
    }

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text('Explore Apps', style: AppTypography.h1),
        const SizedBox(height: 4),
        const Text(
          'Discover curated technology applications',
          style: AppTypography.bodyMedium,
        ),
        const SizedBox(height: 16),
        SearchField(
          readOnly: true,
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.search);
          },
        ),
        const SizedBox(height: 16),
        // Categories horizontal scroll
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: CategoryChip(
                  label: _categories[index],
                  isSelected: _selectedCategoryIndex == index,
                  onTap: () {
                    setState(() {
                      _selectedCategoryIndex = index;
                      _repository.selectCategoryForExplore(_categories[index]);
                    });
                  },
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        // Sort & count row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${apps.length} Applications', style: AppTypography.caption),
            Row(
              children: [
                const Text('Sort by: ', style: AppTypography.caption),
                DropdownButton<String>(
                  value: _sortBy,
                  dropdownColor: AppColors.cardSurface,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  underline: const SizedBox(),
                  items: ['Rating', 'Name'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    if (newValue != null) {
                      setState(() {
                        _sortBy = newValue;
                      });
                    }
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        // App feed
        apps.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 40.0),
                child: Center(
                  child: Text(
                    'No applications found in this category.',
                    style: AppTypography.bodyMedium,
                  ),
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: apps.length,
                itemBuilder: (context, index) {
                  final app = apps[index];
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
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.secondaryAccent.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.secondaryAccent.withOpacity(0.3),
                            ),
                          ),
                          child: const Icon(
                            Icons.rocket_launch_rounded,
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
                              Text(
                                app.description,
                                style: AppTypography.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: AppColors.highlight,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${app.rating}',
                                    style: AppTypography.caption,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Code: ${app.discoveryCode}',
                                    style: AppTypography.caption,
                                  ),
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
