import 'package:flutter/foundation.dart';

import '../models/app_model.dart';
import 'i_app_repository.dart';
import 'local_storage_service.dart';

class AppRepository extends ChangeNotifier implements IAppRepository {
  static AppRepository _instance = AppRepository._internal();
  factory AppRepository() => _instance;

  Future<void>? _initFuture;

  AppRepository._internal() {
    _rebuildDiscoveryIndex();
    _initFuture = _initStorage();
  }

  @override
  Future<void> get storageReady => _initFuture ?? Future.value();

  @visibleForTesting
  static void resetForTesting() {
    _instance = AppRepository._internal();
  }

  LocalStorageService? _storage;
  Set<String> _savedAppIds = {'app-1', 'app-3'};
  List<String> _searchHistory = [];

  @override
  String selectedExploreCategory = 'All';

  @override
  int targetTabIndex = 0;

  bool _isStorageLoaded = false;
  bool get isStorageLoaded => _isStorageLoaded;

  Future<void> _initStorage() async {
    _storage = await LocalStorageService.getInstance();
    _savedAppIds = _storage!.loadSavedBookmarks(_savedAppIds);
    _searchHistory = _storage!.loadSearchHistory();
    _isStorageLoaded = true;
    notifyListeners();
  }

  List<AppModel> _apps = [
    const AppModel(
      id: 'app-1',
      name: 'Zeman Cloud Sync',
      description: 'High-performance encrypted cloud storage and file synchronization built for developer workflows.',
      category: 'Utilities',
      discoveryCode: 'ZT-001',
      rating: 4.8,
      reviewCount: 1240,
      fileSize: '24 MB',
      version: '2.1.0',
      publisher: 'Zeman Tech Labs',
      features: [
        'End-to-end zero-knowledge encryption',
        'Instant multi-device file sync',
        'Automated local backups',
        'Developer CLI support',
      ],
      screenshots: ['screenshot_1.png', 'screenshot_2.png'],
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.zemantech.cloudsync',
      isFeatured: true,
      isTrending: true,
    ),
    const AppModel(
      id: 'app-2',
      name: 'DevPulse AI Assistant',
      description: 'An advanced on-device AI coding companion providing real-time linting, refactoring, and code generation.',
      category: 'AI Tools',
      discoveryCode: 'ZT-002',
      rating: 4.9,
      reviewCount: 3420,
      fileSize: '45 MB',
      version: '1.4.2',
      publisher: 'Zeman AI Corp',
      features: [
        'Offline AI model execution',
        'Smart context-aware code completion',
        'Automated unit test generation',
        'Multi-language support',
      ],
      screenshots: ['screenshot_1.png', 'screenshot_2.png'],
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.zemantech.devpulse',
      isFeatured: true,
      isTrending: true,
    ),
    const AppModel(
      id: 'app-3',
      name: 'SecureGuard Vault',
      description: 'Military-grade password manager and secure authenticator with hardware security key integration.',
      category: 'Security',
      discoveryCode: 'ZT-003',
      rating: 4.7,
      reviewCount: 980,
      fileSize: '18 MB',
      version: '3.0.1',
      publisher: 'Zeman Security',
      features: [
        'Biometric authentication lock',
        'Encrypted vault backup',
        'TOTP authenticator generator',
        'Security breach audit alerts',
      ],
      screenshots: ['screenshot_1.png', 'screenshot_2.png'],
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.zemantech.secureguard',
      isFeatured: false,
      isTrending: true,
    ),
    const AppModel(
      id: 'app-4',
      name: 'TaskFlow Pro',
      description: 'Streamlined Kanban task management and agile sprint tracker designed for remote engineering teams.',
      category: 'Productivity',
      discoveryCode: 'ZT-004',
      rating: 4.6,
      reviewCount: 2150,
      fileSize: '32 MB',
      version: '4.2.0',
      publisher: 'Zeman Productivity',
      features: [
        'Real-time team collaboration',
        'Customizable sprint boards',
        'Burn-down analytics charts',
        'GitHub & GitLab webhooks',
      ],
      screenshots: ['screenshot_1.png', 'screenshot_2.png'],
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.zemantech.taskflow',
      isFeatured: true,
      isTrending: false,
    ),
    const AppModel(
      id: 'app-5',
      name: 'FlutterCraft Studio',
      description: 'Visual UI builder and widget inspector for crafting modern cross-platform Flutter applications.',
      category: 'Development',
      discoveryCode: 'ZT-005',
      rating: 4.9,
      reviewCount: 4100,
      fileSize: '58 MB',
      version: '1.8.5',
      publisher: 'Zeman Tech Labs',
      features: [
        'Live hot-reload preview canvas',
        'Custom theme & token generator',
        'Material 3 design system exporter',
        'Performance profiler integration',
      ],
      screenshots: ['screenshot_1.png', 'screenshot_2.png'],
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.zemantech.fluttercraft',
      isFeatured: true,
      isTrending: true,
    ),
    const AppModel(
      id: 'app-6',
      name: 'CodeMetrics Analyzer',
      description: 'Deep static code analysis tool that tracks cyclomatic complexity, code duplication, and technical debt.',
      category: 'Development',
      discoveryCode: 'ZT-006',
      rating: 4.5,
      reviewCount: 620,
      fileSize: '15 MB',
      version: '1.1.0',
      publisher: 'Zeman Developer Tools',
      features: [
        'Automated CI/CD report generation',
        'Custom lint rule builder',
        'Technical debt estimator',
        'Exportable HTML & JSON reports',
      ],
      screenshots: ['screenshot_1.png', 'screenshot_2.png'],
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.zemantech.codemetrics',
      isFeatured: false,
      isTrending: false,
    ),
  ];

  Map<String, AppModel> _discoveryCodeIndex = {};

  void _rebuildDiscoveryIndex() {
    _discoveryCodeIndex = {
      for (final app in _apps) app.discoveryCode.trim().toUpperCase(): app,
    };
  }

  void updateCatalog(List<AppModel> newApps) {
    if (newApps.isEmpty) return;
    _apps = List.from(newApps);
    _rebuildDiscoveryIndex();
    notifyListeners();
  }

  @override
  List<AppModel> get allApps => List.unmodifiable(_apps);

  @override
  Set<String> get savedAppIds => Set.unmodifiable(_savedAppIds);

  @override
  List<String> get searchHistory => List.unmodifiable(_searchHistory);

  @override
  bool isSaved(String appId) => _savedAppIds.contains(appId);

  @override
  Future<void> toggleSaved(String appId) async {
    if (_savedAppIds.contains(appId)) {
      _savedAppIds.remove(appId);
    } else {
      _savedAppIds.add(appId);
    }
    final snapshot = Set<String>.of(_savedAppIds);
    if (_storage != null) {
      await _storage!.saveBookmarks(snapshot);
    }
    notifyListeners();
  }

  @override
  Future<void> addSearchQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    _searchHistory.removeWhere(
      (item) => item.toLowerCase() == trimmed.toLowerCase(),
    );
    _searchHistory.insert(0, trimmed);

    if (_searchHistory.length > LocalStorageService.maxSearchHistoryLimit) {
      _searchHistory = _searchHistory.sublist(
        0,
        LocalStorageService.maxSearchHistoryLimit,
      );
    }

    if (_storage != null) {
      await _storage!.addSearchQuery(trimmed);
    }
    notifyListeners();
  }

  @override
  Future<void> clearSearchHistory() async {
    _searchHistory.clear();
    if (_storage != null) {
      await _storage!.clearSearchHistory();
    }
    notifyListeners();
  }

  @override
  void selectCategoryForExplore(String category) {
    selectedExploreCategory = category;
    notifyListeners();
  }

  @override
  void navigateToTab(int index) {
    targetTabIndex = index;
    notifyListeners();
  }

  @override
  List<AppModel> getFeaturedApps() {
    return _apps.where((app) => app.isFeatured).toList();
  }

  @override
  List<AppModel> getTrendingApps() {
    return _apps.where((app) => app.isTrending).toList();
  }

  @override
  List<AppModel> getRecommendedApps() {
    return _apps.take(4).toList();
  }

  @override
  List<AppModel> getAppsByCategory(String category) {
    if (category.toLowerCase() == 'all') {
      return _apps;
    }
    return _apps
        .where((app) => app.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  @override
  List<AppModel> searchApps(String query) {
    if (query.trim().isEmpty) {
      return _apps;
    }
    final q = query.toLowerCase();
    return _apps.where((app) {
      return app.name.toLowerCase().contains(q) ||
          app.description.toLowerCase().contains(q) ||
          app.category.toLowerCase().contains(q) ||
          app.discoveryCode.toLowerCase().contains(q);
    }).toList();
  }

  @override
  AppModel? getAppById(String id) {
    try {
      return _apps.firstWhere((app) => app.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  AppModel? getAppByDiscoveryCode(String code) {
    if (code.trim().isEmpty) return null;
    final key = code.trim().toUpperCase();
    return _discoveryCodeIndex[key];
  }
}
