import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/app_background.dart';
import '../../widgets/logo_placeholder.dart';
import '../../routes/app_routes.dart';
import '../../data/app_repository.dart';
import '../../data/i_app_repository.dart';
import '../home/home_screen.dart';
import '../explore/explore_screen.dart';
import '../categories/categories_screen.dart';
import '../saved/saved_screen.dart';
import '../profile/profile_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({Key? key}) : super(key: key);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final IAppRepository _repository = AppRepository();
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    ExploreScreen(),
    CategoriesScreen(),
    SavedScreen(),
    ProfileScreen(),
  ];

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
    if (mounted && _currentIndex != _repository.targetTabIndex) {
      setState(() {
        _currentIndex = _repository.targetTabIndex;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentIndex != 0) {
          setState(() {
            _currentIndex = 0;
            _repository.navigateToTab(0);
          });
        }
      },
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            child: Column(
              children: [
                // Global App Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const LogoPlaceholder(height: 32),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.textPrimary,
                            ),
                            onPressed: () {
                              Navigator.pushNamed(context, AppRoutes.search);
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.qr_code_scanner_rounded,
                              color: AppColors.primaryAccent,
                            ),
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.discoverCode,
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Body Content with IndexedStack to preserve tab states
                Expanded(
                  child: IndexedStack(index: _currentIndex, children: _screens),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.secondaryBackground,
            border: Border(
              top: BorderSide(color: AppColors.primaryAccent.withOpacity(0.15)),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
                _repository.navigateToTab(index);
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.explore_rounded),
                label: 'Explore',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.category_rounded),
                label: 'Categories',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bookmark_rounded),
                label: 'Saved',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
