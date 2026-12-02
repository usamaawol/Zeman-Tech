import 'package:flutter_test/flutter_test.dart';
import 'package:zeman_tech/data/app_repository.dart';
import 'package:zeman_tech/main.dart';

void main() {
  group('AppRepository State Management Tests', () {
    test('Initial repository has apps and default saved items', () {
      final repo = AppRepository();
      expect(repo.allApps.isNotEmpty, true);
      expect(repo.savedAppIds.contains('app-1'), true);
    });

    test('Category filtering works correctly', () {
      final repo = AppRepository();
      final utilitiesApps = repo.getAppsByCategory('Utilities');
      expect(utilitiesApps.every((app) => app.category == 'Utilities'), true);

      final allApps = repo.getAppsByCategory('All');
      expect(allApps.length, repo.allApps.length);
    });

    test('Search filtering works correctly', () {
      final repo = AppRepository();
      final results = repo.searchApps('Cloud');
      expect(results.any((app) => app.name.contains('Cloud')), true);

      final codeResults = repo.searchApps('ZT-002');
      expect(codeResults.length, 1);
      expect(codeResults.first.discoveryCode, 'ZT-002');
    });

    test('Discovery code lookup works for valid and invalid codes', () {
      final repo = AppRepository();
      final validApp = repo.getAppByDiscoveryCode('ZT-001');
      expect(validApp, isNotNull);
      expect(validApp?.discoveryCode, 'ZT-001');

      final invalidApp = repo.getAppByDiscoveryCode('INVALID-999');
      expect(invalidApp, isNull);
    });

    test('Category selection and tab navigation work correctly', () {
      final repo = AppRepository();
      repo.selectCategoryForExplore('Security');
      expect(repo.selectedExploreCategory, 'Security');

      repo.navigateToTab(1);
      expect(repo.targetTabIndex, 1);
    });

    test('Toggle saved state updates repository correctly', () {
      final repo = AppRepository();
      const targetId = 'app-5';
      final initialSaved = repo.isSaved(targetId);

      repo.toggleSaved(targetId);
      expect(repo.isSaved(targetId), !initialSaved);

      repo.toggleSaved(targetId); // restore
      expect(repo.isSaved(targetId), initialSaved);
    });
  });

  group('ZemanTechApp Widget Smoke Test', () {
    testWidgets('App launches successfully and displays Home navigation', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const ZemanTechApp());
      await tester.pumpAndSettle();

      expect(find.text('Zeman Tech'), findsWidgets);
      expect(find.text('Discover Top Apps'), findsOneWidget);
    });
  });
}
