import 'package:flutter/foundation.dart';

import '../models/app_model.dart';

abstract class IAppRepository extends ChangeNotifier {
  List<AppModel> get allApps;
  Set<String> get savedAppIds;
  List<String> get searchHistory;
  String get selectedExploreCategory;
  int get targetTabIndex;
  Future<void> get storageReady;

  bool isSaved(String appId);
  Future<void> toggleSaved(String appId);
  Future<void> addSearchQuery(String query);
  Future<void> clearSearchHistory();

  void selectCategoryForExplore(String category);
  void navigateToTab(int index);

  List<AppModel> getFeaturedApps();
  List<AppModel> getTrendingApps();
  List<AppModel> getRecommendedApps();
  List<AppModel> getAppsByCategory(String category);
  List<AppModel> searchApps(String query);
  AppModel? getAppById(String id);
  AppModel? getAppByDiscoveryCode(String code);
}
