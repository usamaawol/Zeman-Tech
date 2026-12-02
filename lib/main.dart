import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'data/app_repository.dart';
import 'data/firestore_catalog_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize repository singleton and await local storage hydration
  final repository = AppRepository();
  await repository.storageReady;

  // 2. Initialize Firebase and Firestore catalog subscription with fallback protection
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirestoreCatalogService().initialize(repository);
  } catch (e) {
    debugPrint('Firebase initialization fallback: $e');
  }

  runApp(const ZemanTechApp());
}

class ZemanTechApp extends StatelessWidget {
  const ZemanTechApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zeman Tech',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      onUnknownRoute: AppRoutes.onUnknownRoute,
    );
  }
}
