import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_card.dart';
import '../../routes/app_routes.dart';
import '../../data/app_repository.dart';
import '../../data/i_app_repository.dart';
import '../../models/app_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final IAppRepository _repository = AppRepository();
  final TextEditingController _searchController = TextEditingController();
  List<AppModel> _searchResults = [];

  @override
  void initState() {
    super.initState();
    _repository.addListener(_onRepoChanged);
    _searchResults = _repository.allApps;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _repository.removeListener(_onRepoChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onRepoChanged() {
    if (mounted) setState(() {});
  }

  void _onSearchChanged() {
    final query = _searchController.text;
    setState(() {
      _searchResults = _repository.searchApps(query);
    });
  }

  void _onSubmitted(String query) {
    if (query.trim().isNotEmpty) {
      _repository.addSearchQuery(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchHistory = _repository.searchHistory;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.cardSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primaryAccent.withOpacity(0.2),
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          onSubmitted: _onSubmitted,
                          style: AppTypography.bodyLarge.copyWith(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Search by name, category, or code...',
                            hintStyle: AppTypography.bodyMedium,
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.primaryAccent,
                              size: 20,
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.clear_rounded,
                                      color: AppColors.textSecondary,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Search History Chips Header when query is empty and history exists
              if (_searchController.text.isEmpty && searchHistory.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Recent Searches',
                            style: AppTypography.caption,
                          ),
                          InkWell(
                            onTap: () {
                              _repository.clearSearchHistory();
                            },
                            child: Text(
                              'Clear All',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.primaryAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: searchHistory.map((query) {
                          return GestureDetector(
                            onTap: () {
                              _searchController.text = query;
                              _searchController.selection =
                                  TextSelection.fromPosition(
                                    TextPosition(offset: query.length),
                                  );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cardSurface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.primaryAccent.withOpacity(
                                    0.2,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.history_rounded,
                                    size: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    query,
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              Expanded(
                child: _searchResults.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.search_off_rounded,
                                size: 56,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No Applications Found',
                                style: AppTypography.h3,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Try searching with a different keyword or discovery code.',
                                style: AppTypography.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        itemCount: _searchResults.length,
                        itemBuilder: (context, index) {
                          final app = _searchResults[index];
                          final isSaved = _repository.isSaved(app.id);
                          return AppCard(
                            onTap: () {
                              if (_searchController.text.isNotEmpty) {
                                _repository.addSearchQuery(
                                  _searchController.text,
                                );
                              }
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
                                    color: AppColors.primaryAccent.withOpacity(
                                      0.2,
                                    ),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(app.name, style: AppTypography.h3),
                                      const SizedBox(height: 4),
                                      Text(
                                        app.description,
                                        style: AppTypography.bodyMedium,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Text(
                                            app.category,
                                            style: AppTypography.caption,
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            'Code: ${app.discoveryCode}',
                                            style: AppTypography.caption
                                                .copyWith(
                                                  color:
                                                      AppColors.primaryAccent,
                                                ),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
