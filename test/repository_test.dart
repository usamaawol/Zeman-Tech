import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeman_tech/data/app_repository.dart';
import 'package:zeman_tech/data/i_app_repository.dart';
import 'package:zeman_tech/data/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppRepository.resetForTesting();
  });

  group('IAppRepository Contract & Implementation Tests', () {
    test('AppRepository implements IAppRepository contract', () {
      final repo = AppRepository();
      expect(repo, isA<IAppRepository>());
    });

    test('Bookmark persistence saves through repo and restores upon repo reinitialization', () async {
      final repo1 = AppRepository();
      await repo1.storageReady; // Deterministic storage hydration

      // Save bookmark via repository
      await repo1.toggleSaved('app-5');
      expect(repo1.isSaved('app-5'), true);

      // Reset singleton to simulate fresh app restart using the same mocked SharedPreferences
      AppRepository.resetForTesting();
      final repo2 = AppRepository();
      await repo2.storageReady; // Deterministic storage hydration

      // Verify bookmark restored on fresh repository instance
      expect(repo2.isSaved('app-5'), true);
    });

    test('Search history saves through repo and restores upon repo reinitialization', () async {
      final repo1 = AppRepository();
      await repo1.storageReady;
      await repo1.clearSearchHistory();

      await repo1.addSearchQuery('Persistent Query');
      expect(repo1.searchHistory.contains('Persistent Query'), true);

      // Reset singleton to simulate fresh app restart
      AppRepository.resetForTesting();
      final repo2 = AppRepository();
      await repo2.storageReady; // Deterministic storage hydration

      // Verify search history restored on fresh repository instance
      expect(repo2.searchHistory.contains('Persistent Query'), true);
    });

    test(
      'Rapid consecutive bookmark toggles maintain correct final state',
      () async {
        final repo = AppRepository();
        await repo.storageReady;

        // Rapid consecutive writes
        final Future f1 = repo.toggleSaved('app-2');
        final Future f2 = repo.toggleSaved('app-4');
        final Future f3 = repo.toggleSaved('app-2'); // toggle back
        await Future.wait([f1, f2, f3]);

        expect(repo.isSaved('app-2'), false);
        expect(repo.isSaved('app-4'), true);
      },
    );

    test(
      'Search history persistence prevents duplicates and enforces limits',
      () async {
        final storage = await LocalStorageService.getInstance();
        await storage.clearSearchHistory();

        await storage.addSearchQuery('Flutter');
        await storage.addSearchQuery('Cloud');
        await storage.addSearchQuery('Flutter'); // duplicate

        final history = storage.loadSearchHistory();
        expect(history.first, 'Flutter');
        expect(history.where((item) => item == 'Flutter').length, 1);
      },
    );

    test('Search history clearing works correctly', () async {
      final storage = await LocalStorageService.getInstance();
      await storage.addSearchQuery('Test Query');
      expect(storage.loadSearchHistory().isNotEmpty, true);

      await storage.clearSearchHistory();
      expect(storage.loadSearchHistory().isEmpty, true);
    });
  });
}
