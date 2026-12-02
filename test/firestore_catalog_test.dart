import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeman_tech/data/app_repository.dart';
import 'package:zeman_tech/data/firestore_catalog_service.dart';
import 'package:zeman_tech/models/app_model.dart';

// Mock implementations for QueryDocumentSnapshot and QuerySnapshot
// ignore: subtype_of_sealed_class
class FakeQueryDocumentSnapshot
    implements QueryDocumentSnapshot<Map<String, dynamic>> {
  final String _id;
  final Map<String, dynamic> _data;

  FakeQueryDocumentSnapshot(this._id, this._data);

  @override
  String get id => _id;

  @override
  Map<String, dynamic> data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class FakeQuerySnapshot implements QuerySnapshot<Map<String, dynamic>> {
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> _docs;

  FakeQuerySnapshot(this._docs);

  @override
  List<QueryDocumentSnapshot<Map<String, dynamic>>> get docs => _docs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Custom stream that throws an exception during listen()
class ThrowingStream extends Stream<QuerySnapshot<Map<String, dynamic>>> {
  @override
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>> listen(
    void Function(QuerySnapshot<Map<String, dynamic>> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    throw Exception('Stream listen failed setup');
  }
}

// Custom stream that emits synchronously then throws during listen()
class SyncEmitThenThrowStream
    extends Stream<QuerySnapshot<Map<String, dynamic>>> {
  final QuerySnapshot<Map<String, dynamic>> snapshot;
  SyncEmitThenThrowStream(this.snapshot);

  @override
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>> listen(
    void Function(QuerySnapshot<Map<String, dynamic>> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    if (onData != null) {
      onData(snapshot);
    }
    throw Exception('Failed after synchronous emission');
  }
}

// Custom stream that captures the onData callback, emits synchronously, then throws
class SyncEmitThrowAndCaptureStream
    extends Stream<QuerySnapshot<Map<String, dynamic>>> {
  final QuerySnapshot<Map<String, dynamic>> initialSnapshot;
  void Function(QuerySnapshot<Map<String, dynamic>> event)? capturedOnData;

  SyncEmitThrowAndCaptureStream(this.initialSnapshot);

  @override
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>> listen(
    void Function(QuerySnapshot<Map<String, dynamic>> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    capturedOnData = onData;
    if (onData != null) {
      onData(initialSnapshot);
    }
    throw Exception('Failed during subscription setup after initial sync emit');
  }
}

// Custom stream that returns a subscription whose cancel() throws
class ThrowingCancelStream extends Stream<QuerySnapshot<Map<String, dynamic>>> {
  @override
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>> listen(
    void Function(QuerySnapshot<Map<String, dynamic>> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return ThrowingCancelSubscription();
  }
}

class ThrowingCancelSubscription
    implements StreamSubscription<QuerySnapshot<Map<String, dynamic>>> {
  @override
  Future<void> cancel() async {
    throw Exception('Subscription cancel failed');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AppRepository.resetForTesting();
    await FirestoreCatalogService.resetForTesting();
  });

  group('AppModel Firestore Serialization & Validation Tests', () {
    test('Valid Map deserializes correctly into AppModel', () {
      final data = {
        'name': 'Cloud Vault',
        'description': 'Encrypted storage app',
        'category': 'Utilities',
        'discoveryCode': 'ZT-100',
        'rating': 4.9,
        'reviewCount': 500,
        'fileSize': '30 MB',
        'version': '1.0.0',
        'publisher': 'Zeman Tech',
        'features': ['Encryption', 'Cloud Sync'],
        'screenshots': ['shot1.png'],
        'playStoreUrl': 'https://play.google.com/store',
        'isFeatured': true,
        'isTrending': false,
      };

      final app = AppModel.fromMap('doc-100', data);
      expect(app.id, 'doc-100');
      expect(app.name, 'Cloud Vault');
      expect(app.discoveryCode, 'ZT-100');
      expect(app.rating, 4.9);
      expect(app.features, ['Encryption', 'Cloud Sync']);
    });

    test('Missing required field "name" throws FormatException', () {
      final data = {
        'description': 'Missing name app',
        'category': 'Utilities',
        'discoveryCode': 'ZT-101',
      };

      expect(() => AppModel.fromMap('doc-101', data), throwsFormatException);
    });

    test('Missing required field "discoveryCode" throws FormatException', () {
      final data = {
        'name': 'App Name',
        'description': 'Description text',
        'category': 'Utilities',
      };

      expect(() => AppModel.fromMap('doc-102', data), throwsFormatException);
    });

    test('Non-string element in "features" List throws FormatException', () {
      final data = {
        'name': 'App Name',
        'description': 'Description text',
        'category': 'Utilities',
        'discoveryCode': 'ZT-103',
        'features': ['Valid string', 12345], // Invalid element type
      };

      expect(() => AppModel.fromMap('doc-103', data), throwsFormatException);
    });

    test('Non-string element in "screenshots" List throws FormatException', () {
      final data = {
        'name': 'App Name',
        'description': 'Description text',
        'category': 'Utilities',
        'discoveryCode': 'ZT-103B',
        'screenshots': ['shot1.png', true], // Invalid element type
      };

      expect(() => AppModel.fromMap('doc-103B', data), throwsFormatException);
    });

    test('Missing optional fields fall back to documented defaults', () {
      final data = {
        'name': 'Minimal App',
        'description': 'Minimal description',
        'category': 'Utilities',
        'discoveryCode': 'ZT-104',
      };

      final app = AppModel.fromMap('doc-104', data);
      expect(app.rating, 0.0);
      expect(app.reviewCount, 0);
      expect(app.fileSize, '-- MB');
      expect(app.version, '1.0.0');
      expect(app.publisher, 'Zeman Tech');
      expect(app.features, isEmpty);
      expect(app.screenshots, isEmpty);
      expect(app.isFeatured, false);
      expect(app.isTrending, false);
    });
  });

  group('Firestore Catalog Stream & Lifecycle Tests', () {
    test('1. Complete valid snapshot updates catalog', () async {
      final repo = AppRepository();
      final service = FirestoreCatalogService();
      final controller =
          StreamController<QuerySnapshot<Map<String, dynamic>>>();

      await service.initialize(repo, customStream: controller.stream);

      final validData = {
        'name': 'Cloud App',
        'description': 'Valid Cloud Description',
        'category': 'Utilities',
        'discoveryCode': 'ZT-200',
      };
      final snapshot = FakeQuerySnapshot([
        FakeQueryDocumentSnapshot('doc-200', validData),
      ]);

      controller.add(snapshot);
      await Future.delayed(Duration.zero);

      expect(repo.allApps.length, 1);
      expect(repo.allApps.first.name, 'Cloud App');

      await service.stop();
      await controller.close();
    });

    test('2. Empty snapshot preserves existing catalog', () async {
      final repo = AppRepository();
      final initialCount = repo.allApps.length;
      final service = FirestoreCatalogService();
      final controller =
          StreamController<QuerySnapshot<Map<String, dynamic>>>();

      await service.initialize(repo, customStream: controller.stream);

      final emptySnapshot = FakeQuerySnapshot([]);
      controller.add(emptySnapshot);
      await Future.delayed(Duration.zero);

      expect(repo.allApps.length, initialCount);

      await service.stop();
      await controller.close();
    });

    test('3. Malformed document rejects entire snapshot', () async {
      final repo = AppRepository();
      final initialCount = repo.allApps.length;
      final service = FirestoreCatalogService();
      final controller =
          StreamController<QuerySnapshot<Map<String, dynamic>>>();

      await service.initialize(repo, customStream: controller.stream);

      final malformedData = {
        'name': 'Bad App',
        // missing required 'description', 'category', 'discoveryCode'
      };
      final snapshot = FakeQuerySnapshot([
        FakeQueryDocumentSnapshot('bad-doc', malformedData),
      ]);

      controller.add(snapshot);
      await Future.delayed(Duration.zero);

      expect(repo.allApps.length, initialCount);

      await service.stop();
      await controller.close();
    });

    test(
      '4. Duplicate normalized discovery codes reject entire snapshot',
      () async {
        final repo = AppRepository();
        final initialCount = repo.allApps.length;
        final service = FirestoreCatalogService();
        final controller =
            StreamController<QuerySnapshot<Map<String, dynamic>>>();

        await service.initialize(repo, customStream: controller.stream);

        final doc1 = {
          'name': 'App 1',
          'description': 'Desc 1',
          'category': 'Utilities',
          'discoveryCode': 'ZT-300',
        };
        final doc2 = {
          'name': 'App 2',
          'description': 'Desc 2',
          'category': 'Security',
          'discoveryCode': 'zt-300', // Duplicate code normalized
        };
        final snapshot = FakeQuerySnapshot([
          FakeQueryDocumentSnapshot('doc-1', doc1),
          FakeQueryDocumentSnapshot('doc-2', doc2),
        ]);

        controller.add(snapshot);
        await Future.delayed(Duration.zero);

        expect(repo.allApps.length, initialCount);

        await service.stop();
        await controller.close();
      },
    );

    test('5. Listener error preserves last accepted catalog', () async {
      final repo = AppRepository();
      final initialCount = repo.allApps.length;
      final service = FirestoreCatalogService();
      final controller =
          StreamController<QuerySnapshot<Map<String, dynamic>>>();

      await service.initialize(repo, customStream: controller.stream);

      controller.addError(Exception('Firestore stream failed'));
      await Future.delayed(Duration.zero);

      expect(repo.allApps.length, initialCount);

      await service.stop();
      await controller.close();
    });

    test(
      '6. Later valid snapshot can recover after an invalid snapshot',
      () async {
        final repo = AppRepository();
        final service = FirestoreCatalogService();
        final controller =
            StreamController<QuerySnapshot<Map<String, dynamic>>>();

        await service.initialize(repo, customStream: controller.stream);

        // 1. Invalid snapshot
        final badSnapshot = FakeQuerySnapshot([
          FakeQueryDocumentSnapshot('bad', {'name': 'Bad App'}),
        ]);
        controller.add(badSnapshot);
        await Future.delayed(Duration.zero);

        // 2. Valid snapshot
        final validData = {
          'name': 'Recovered App',
          'description': 'Recovered Description',
          'category': 'Utilities',
          'discoveryCode': 'ZT-400',
        };
        final goodSnapshot = FakeQuerySnapshot([
          FakeQueryDocumentSnapshot('good', validData),
        ]);
        controller.add(goodSnapshot);
        await Future.delayed(Duration.zero);

        expect(repo.allApps.length, 1);
        expect(repo.allApps.first.name, 'Recovered App');

        await service.stop();
        await controller.close();
      },
    );

    test('7. Demo catalog data remains available until valid cloud snapshot is accepted', () {
      final repo = AppRepository();
      expect(repo.allApps.isNotEmpty, true);
      expect(repo.allApps.any((app) => app.discoveryCode == 'ZT-001'), true);
    });

    test('8. Bookmarks remain intact after catalog replacement', () async {
      final repo = AppRepository();
      await repo.storageReady;

      await repo.toggleSaved('app-2');
      expect(repo.isSaved('app-2'), true);

      const cloudApp = AppModel(
        id: 'app-2',
        name: 'Updated App 2',
        description: 'Updated desc',
        category: 'AI Tools',
        discoveryCode: 'ZT-002',
        rating: 4.9,
        reviewCount: 100,
        fileSize: '20 MB',
        version: '2.0.0',
        publisher: 'Zeman',
        features: [],
        screenshots: [],
        playStoreUrl: '',
      );

      repo.updateCatalog([cloudApp]);

      expect(repo.isSaved('app-2'), true);
    });

    test(
      '9. Search history remains intact after catalog replacement',
      () async {
        final repo = AppRepository();
        await repo.storageReady;
        await repo.addSearchQuery('Flutter Search');

        expect(repo.searchHistory.contains('Flutter Search'), true);

        const cloudApp = AppModel(
          id: 'app-3',
          name: 'Updated App 3',
          description: 'Updated desc',
          category: 'Security',
          discoveryCode: 'ZT-003',
          rating: 4.5,
          reviewCount: 50,
          fileSize: '10 MB',
          version: '1.0.0',
          publisher: 'Zeman',
          features: [],
          screenshots: [],
          playStoreUrl: '',
        );

        repo.updateCatalog([cloudApp]);

        expect(repo.searchHistory.contains('Flutter Search'), true);
      },
    );

    test('10. Duplicate initialization does not create multiple active subscriptions', () async {
      final repo = AppRepository();
      final service = FirestoreCatalogService();
      final controller =
          StreamController<QuerySnapshot<Map<String, dynamic>>>();

      await service.initialize(repo, customStream: controller.stream);
      expect(service.isSubscribed, true);

      // Second initialization attempt should return early
      await service.initialize(repo, customStream: controller.stream);
      expect(service.isSubscribed, true);

      await service.stop();
      await controller.close();
    });

    test('11. Stopped subscriptions cannot update repository', () async {
      final repo = AppRepository();
      final service = FirestoreCatalogService();
      final controller =
          StreamController<QuerySnapshot<Map<String, dynamic>>>();

      await service.initialize(repo, customStream: controller.stream);
      await service.stop();

      final validData = {
        'name': 'Post Stop App',
        'description': 'Description',
        'category': 'Utilities',
        'discoveryCode': 'ZT-500',
      };
      final snapshot = FakeQuerySnapshot([
        FakeQueryDocumentSnapshot('doc-500', validData),
      ]);

      controller.add(snapshot);
      await Future.delayed(Duration.zero);

      // Verify post-stop stream event was ignored
      expect(repo.allApps.any((app) => app.id == 'doc-500'), false);

      await controller.close();
    });

    test('12. Old subscription events cannot update repository after reinitialization', () async {
      final repo = AppRepository();
      final service = FirestoreCatalogService();
      final controller1 =
          StreamController<QuerySnapshot<Map<String, dynamic>>>();
      final controller2 =
          StreamController<QuerySnapshot<Map<String, dynamic>>>();

      // Initialize Stream 1
      await service.initialize(repo, customStream: controller1.stream);
      await service.stop();

      // Initialize Stream 2
      await service.initialize(repo, customStream: controller2.stream);

      // Event arrives on Stream 1 (old subscription token)
      final oldData = {
        'name': 'Stale App',
        'description': 'Stale Description',
        'category': 'Utilities',
        'discoveryCode': 'ZT-OLD',
      };
      controller1.add(
        FakeQuerySnapshot([FakeQueryDocumentSnapshot('stale-doc', oldData)]),
      );
      await Future.delayed(Duration.zero);

      // Verify old event was rejected
      expect(repo.allApps.any((app) => app.id == 'stale-doc'), false);

      await service.stop();
      await controller1.close();
      await controller2.close();
    });

    test(
      '14. Synchronous stream initial emission updates catalog correctly',
      () async {
        final repo = AppRepository();
        final service = FirestoreCatalogService();
        final controller =
            StreamController<QuerySnapshot<Map<String, dynamic>>>(sync: true);

        final validData = {
          'name': 'Sync App',
          'description': 'Sync Description',
          'category': 'Utilities',
          'discoveryCode': 'ZT-SYNC',
        };
        final snapshot = FakeQuerySnapshot([
          FakeQueryDocumentSnapshot('sync-doc', validData),
        ]);

        controller.onListen = () {
          controller.add(snapshot);
        };

        await service.initialize(repo, customStream: controller.stream);

        expect(repo.allApps.length, 1);
        expect(repo.allApps.first.name, 'Sync App');

        await service.stop();
        await controller.close();
      },
    );

    test('15. Failed stream listen setup resets subscription state and invalidates token', () async {
      final repo = AppRepository();
      final service = FirestoreCatalogService();

      // Initialize with throwing stream
      await service.initialize(repo, customStream: ThrowingStream());

      expect(service.isSubscribed, false);
      expect(service.isCancelling, false);

      // Reinitialization after failure succeeds with a new valid stream
      final controller =
          StreamController<QuerySnapshot<Map<String, dynamic>>>();
      await service.initialize(repo, customStream: controller.stream);
      expect(service.isSubscribed, true);

      await service.stop();
      await controller.close();
    });

    test('16. Synchronous emission followed by listen exception leaves catalog intact and service unsubscribed', () async {
      final repo = AppRepository();
      final service = FirestoreCatalogService();

      final validData = {
        'name': 'Sync Pre-Throw App',
        'description': 'Description',
        'category': 'Utilities',
        'discoveryCode': 'ZT-PRETHROW',
      };
      final snapshot = FakeQuerySnapshot([
        FakeQueryDocumentSnapshot('prethrow-doc', validData),
      ]);

      // Initialize with stream that emits synchronously then throws
      await service.initialize(
        repo,
        customStream: SyncEmitThenThrowStream(snapshot),
      );

      // Synchronous event was accepted prior to exception
      expect(repo.allApps.any((app) => app.id == 'prethrow-doc'), true);

      // Service state was safely reset to unsubscribed
      expect(service.isSubscribed, false);
      expect(service.isCancelling, false);
    });

    test(
      '17. Subscription cancel failure is handled safely in stop()',
      () async {
        final repo = AppRepository();
        final service = FirestoreCatalogService();

        await service.initialize(repo, customStream: ThrowingCancelStream());
        expect(service.isSubscribed, true);

        // stop() handles cancel exception in finally block
        await service.stop();

        expect(service.isSubscribed, false);
        expect(service.isCancelling, false);

        // Reinitialization after cancel failure succeeds
        final controller =
            StreamController<QuerySnapshot<Map<String, dynamic>>>();
        await service.initialize(repo, customStream: controller.stream);
        expect(service.isSubscribed, true);

        await service.stop();
        await controller.close();
      },
    );

    test('18. Late callback invocation after synchronous setup failure is rejected due to token invalidation', () async {
      final repo = AppRepository();
      final service = FirestoreCatalogService();

      final initialData = {
        'name': 'Sync Initial App',
        'description': 'Description',
        'category': 'Utilities',
        'discoveryCode': 'ZT-INIT',
      };
      final initialSnapshot = FakeQuerySnapshot([
        FakeQueryDocumentSnapshot('init-doc', initialData),
      ]);

      final throwingStream = SyncEmitThrowAndCaptureStream(initialSnapshot);

      // Initialize with custom stream that captures onData, emits sync, then throws
      await service.initialize(repo, customStream: throwingStream);

      // Verify initial sync event was accepted before exception
      expect(repo.allApps.any((app) => app.id == 'init-doc'), true);
      expect(service.isSubscribed, false);

      // Now attempt to invoke old captured onData callback with a new valid snapshot
      final staleData = {
        'name': 'Stale Late App',
        'description': 'Stale Description',
        'category': 'Utilities',
        'discoveryCode': 'ZT-STALE',
      };
      final staleSnapshot = FakeQuerySnapshot([
        FakeQueryDocumentSnapshot('stale-doc-after-fail', staleData),
      ]);

      // Invoke the captured callback from the failed subscription token
      throwingStream.capturedOnData!(staleSnapshot);

      // Verify stale event was rejected and repo was NOT updated with stale document
      expect(
        repo.allApps.any((app) => app.id == 'stale-doc-after-fail'),
        false,
      );
      expect(service.isSubscribed, false);
    });
  });
}
