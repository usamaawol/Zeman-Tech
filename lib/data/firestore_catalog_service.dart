import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/app_model.dart';
import 'app_repository.dart';

class FirestoreCatalogService {
  static final FirestoreCatalogService _instance =
      FirestoreCatalogService._internal();
  factory FirestoreCatalogService() => _instance;
  FirestoreCatalogService._internal();

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  bool _isSubscribed = false;
  bool _isCancelling = false;
  int _subscriptionToken = 0;

  bool get isSubscribed => _isSubscribed;
  bool get isCancelling => _isCancelling;

  @visibleForTesting
  static Future<void> resetForTesting() async {
    await _instance.stop();
  }

  Future<void> initialize(
    AppRepository repository, {
    FirebaseFirestore? firestore,
    Stream<QuerySnapshot<Map<String, dynamic>>>? customStream,
  }) async {
    if (_isSubscribed || _isCancelling) return;

    final currentToken = ++_subscriptionToken;
    _isSubscribed = true;

    try {
      final Stream<QuerySnapshot<Map<String, dynamic>>> stream =
          customStream ??
          (firestore ?? FirebaseFirestore.instance)
              .collection('applications')
              .snapshots();

      final sub = stream.listen(
        (snapshot) {
          _processSnapshot(snapshot, repository, currentToken);
        },
        onError: (error) {
          debugPrint('Firestore stream listener error: $error');
          // Retain last accepted valid catalog
        },
      );
      _subscription = sub;
    } catch (e) {
      debugPrint('Failed to initialize Firestore subscription: $e');
      _isSubscribed = false;
      _subscription = null;
      _subscriptionToken++; // Invalidate failed subscription token
    }
  }

  void _processSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    AppRepository repository,
    int token,
  ) {
    // Stale subscription event safeguard: ignore event if token doesn't match current active token
    if (token != _subscriptionToken || !_isSubscribed) {
      return;
    }

    // Rule 1: Empty snapshot -> retain previous catalog
    if (snapshot.docs.isEmpty) {
      debugPrint('Firestore snapshot is empty. Retaining previous catalog.');
      return;
    }

    final List<AppModel> validApps = [];
    final Set<String> codeSet = {};

    try {
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final app = AppModel.fromMap(doc.id, data);

        // Rule 2: Check for duplicate discovery codes
        final codeKey = app.discoveryCode.trim().toUpperCase();
        if (codeSet.contains(codeKey)) {
          throw FormatException(
            'Duplicate discovery code detected in snapshot: $codeKey',
          );
        }
        codeSet.add(codeKey);
        validApps.add(app);
      }

      // Rule 3: All documents passed validation & codes are unique -> update catalog
      if (token == _subscriptionToken && _isSubscribed) {
        repository.updateCatalog(validApps);
      }
    } catch (e) {
      debugPrint(
        'Snapshot validation failed: $e. Rejecting snapshot and retaining previous catalog.',
      );
    }
  }

  Future<void> stop() async {
    if (_subscription == null && !_isSubscribed) return;

    _isCancelling = true;
    _isSubscribed = false;
    _subscriptionToken++; // Invalidate active token immediately

    final subToCancel = _subscription;
    _subscription = null; // Detach subscription reference

    try {
      await subToCancel?.cancel();
    } catch (e) {
      debugPrint('Error cancelling Firestore subscription: $e');
    } finally {
      _isCancelling = false;
    }
  }
}
