import 'package:flutter/material.dart';
import 'app_theme.dart';

class TechBackground extends StatelessWidget {
  final Widget child;
  
  const TechBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.backgroundStart,
            AppTheme.backgroundEnd,
          ],
        ),
      ),
      child: SafeArea(
        child: child,
      ),
    );
  }
}
