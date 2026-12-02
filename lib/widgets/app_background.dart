import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Color(0xFF073B35)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Provided background image asset with BoxFit.cover matching user request
          Image.asset(
            'assets/images/app_background.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              // Fallback rich teal doodle-inspired gradient matching the provided background image
              return Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF0F524A), // Rich Teal
                      Color(0xFF0A3A35), // Dark Teal
                      Color(0xFF04231F), // Deep Teal
                    ],
                  ),
                ),
              );
            },
          ),
          // Subtle dark overlay to preserve text readability across screens
          Container(color: Colors.black.withOpacity(0.45)),
          // Subtle top-left cyan accent lighting
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryAccent.withOpacity(0.06),
              ),
            ),
          ),
          // Subtle bottom-right accent lighting
          Positioned(
            bottom: -150,
            right: -150,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondaryAccent.withOpacity(0.08),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
