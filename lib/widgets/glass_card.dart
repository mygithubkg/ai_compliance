import 'dart:ui';
import 'package:flutter/material.dart';
import '../app_theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;

  const GlassCard({
    Key? key,
    required this.child,
    this.padding,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.2),
            Colors.white.withOpacity(0.05),
          ],
        ),
      ),
      child: Container(
        margin: const EdgeInsets.all(1.5), // Border width
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22.5),
          color: AppTheme.surfaceGlass,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22.5),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: padding ?? const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22.5),
                color: AppTheme.surface.withOpacity(0.3),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
