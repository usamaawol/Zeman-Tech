import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'routes/app_routes.dart';

void main() {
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
