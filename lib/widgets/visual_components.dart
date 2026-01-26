import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

// --- 1. ANIMATED MESH GRADIENT BACKGROUND ---
class MeshGradientBackground extends StatefulWidget {
  final Widget child;
  const MeshGradientBackground({super.key, required this.child});

  @override
  State<MeshGradientBackground> createState() => _MeshGradientBackgroundState();
}

class _MeshGradientBackgroundState extends State<MeshGradientBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // The moving gradient mesh
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(
                    0.5 * math.cos(_controller.value * math.pi), 
                    0.5 * math.sin(_controller.value * math.pi)
                  ),
                  radius: 1.5,
                  colors: const [
                    Color(0xFF0F172A), // Deep Blue
                    Color(0xFF02040A), // Black
                  ],
                  stops: const [0.0, 1.0],
                ),
              ),
            );
          },
        ),
        // Ambient "Nebula" Orbs
        Positioned(
          top: -100, left: -50,
          child: _buildOrb(const Color(0xFF00F0FF), 0.15),
        ),
        Positioned(
          bottom: -100, right: -50,
          child: _buildOrb(const Color(0xFF7B61FF), 0.1),
        ),
        
        // Scanline/Noise Overlay for Texture
        Opacity(
          opacity: 0.03,
          child: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage("https://www.transparenttextures.com/patterns/stardust.png"), // Or local asset
                repeat: ImageRepeat.repeat,
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }

  Widget _buildOrb(Color color, double opacity) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          width: 400 + (_controller.value * 50),
          height: 400 + (_controller.value * 50),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(opacity),
            boxShadow: [
              BoxShadow(color: color.withOpacity(opacity), blurRadius: 100, spreadRadius: 50),
            ],
          ),
        );
      },
    );
  }
}

// --- 2. 3D WIREFRAME GLOBE PAINTER ---
class GlobeVisualizer extends StatefulWidget {
  const GlobeVisualizer({super.key});

  @override
  State<GlobeVisualizer> createState() => _GlobeVisualizerState();
}

class _GlobeVisualizerState extends State<GlobeVisualizer> with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _rotationController,
      builder: (context, _) {
        return CustomPaint(
          size: const Size(300, 300),
          painter: _GlobePainter(rotation: _rotationController.value * 2 * math.pi),
        );
      },
    );
  }
}

class _GlobePainter extends CustomPainter {
  final double rotation;
  _GlobePainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2.2;
    final paint = Paint()
      ..color = const Color(0xFF00F0FF).withOpacity(0.3)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Draw Latitude Lines (Ellipses)
    for (int i = -4; i <= 4; i++) {
      final lat = i * (math.pi / 10);
      final r = radius * math.cos(lat);
      final y = center.dy + radius * math.sin(lat) * 0.3; // Tilt factor
      
      // We simulate 3D by only drawing the "front"
      // Simple approximation: Draw full ellipses but fade the back
      canvas.drawOval(
        Rect.fromCenter(center: Offset(center.dx, center.dy + radius * math.sin(lat) * 0.4), width: r * 2, height: r * 0.4),
        paint..color = const Color(0xFF00F0FF).withOpacity(0.15),
      );
    }

    // Draw Longitude Points (Rotating)
    for (int i = 0; i < 12; i++) {
      final long = (i * (math.pi / 6)) + rotation;
      
      // Calculate points along a longitude line
      for (int j = -5; j <= 5; j++) {
        final lat = j * (math.pi / 12);
        
        // 3D Projection Math
        final x3d = radius * math.cos(lat) * math.cos(long);
        final y3d = radius * math.sin(lat);
        final z3d = radius * math.cos(lat) * math.sin(long);

        // Perspective projection
        if (z3d > 0) { // Only draw points in front
          final x2d = center.dx + x3d;
          final y2d = center.dy + y3d;
          
          final scale = (z3d / radius + 1) / 2; // Scale based on depth
          final opacity = scale.clamp(0.2, 1.0);

          canvas.drawCircle(
            Offset(x2d, y2d), 
            2 * scale, 
            dotPaint..color = const Color(0xFF00F0FF).withOpacity(opacity)
          );
        }
      }
    }
    
    // Glowing Halo
    canvas.drawCircle(center, radius, Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 20)
      ..color = const Color(0xFF00F0FF).withOpacity(0.3));
  }

  @override
  bool shouldRepaint(covariant _GlobePainter oldDelegate) => oldDelegate.rotation != rotation;
}