import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'dart:ui';

import '../providers/auth_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // -- THEME PALETTE --
  final Color _bgDark = const Color(0xFF02040A); // Deepest Blue-Black (not flat black)
  final Color _accentCyan = const Color(0xFF00F0FF);
  final Color _accentPurple = const Color(0xFFBC13FE);
  
  late AnimationController _gridController;

  @override
  void initState() {
    super.initState();
    // Continual movement for the grid background
    _gridController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _gridController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Trigger logic
    bool success;
    if (_isLogin) {
      success = await authProvider.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } else {
      success = await authProvider.signup(
        _emailController.text.trim(),
        _passwordController.text,
        _confirmPasswordController.text,
      );
    }

    if (success && mounted) {
      if (authProvider.isOnboardingComplete) {
        Navigator.of(context).pushReplacementNamed('/dashboard');
      } else {
        Navigator.of(context).pushReplacementNamed('/onboarding');
      }
    } else if (mounted && authProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("ERROR: ${authProvider.errorMessage}",
              style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold)),
          backgroundColor: const Color(0xFFFF2A6D),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isLoading = authProvider.isLoading;

    return Scaffold(
      backgroundColor: _bgDark,
      body: Stack(
        children: [
          // 1. DYNAMIC BACKGROUND LAYERS
          // A. The Moving Perspective Grid (Floor)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _gridController,
              builder: (context, child) {
                return CustomPaint(
                  painter: RetroGridPainter(offset: _gridController.value),
                  size: Size.infinite,
                );
              },
            ),
          ),

          // B. Ambient Glowing Orbs (The "Aurora")
          // Cyan Orb
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 600,
              height: 600,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [_accentCyan.withOpacity(0.2), Colors.transparent],
                  stops: const [0.0, 0.7],
                ),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
             .scale(duration: 4.seconds, begin: const Offset(1,1), end: const Offset(1.2, 1.2)),
          ),
          
          // Purple Orb (Bottom Right)
          Positioned(
            bottom: -150,
            right: -100,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [_accentPurple.withOpacity(0.15), Colors.transparent],
                  stops: const [0.0, 0.7],
                ),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
             .scale(duration: 5.seconds, delay: 1.seconds, begin: const Offset(1,1), end: const Offset(1.3, 1.3)),
          ),

          // 2. MAIN INTERFACE
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon Glitch Effect
                  Icon(LucideIcons.shieldCheck, size: 72, color: _accentCyan)
                      .animate(onPlay: (c) => c.repeat(period: 3.seconds))
                      .shimmer(duration: 1.seconds, color: Colors.white)
                      .then(delay: 2.seconds), // Pause between shimmers
                  
                  const SizedBox(height: 20),
                  
                  // Title with Spacing
                  Text(
                    'SENTINEL',
                    style: GoogleFonts.exo2(
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 8,
                      color: Colors.white,
                      shadows: [
                        BoxShadow(color: _accentCyan.withOpacity(0.6), blurRadius: 20, spreadRadius: 0),
                      ],
                    ),
                  ),
                  Text(
                    'AI INTEGRITY PROTOCOL',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      color: _accentCyan.withOpacity(0.7),
                      letterSpacing: 4,
                    ),
                  ),

                  const SizedBox(height: 50),

                  // 3. THE "HOLO-GLASS" CONTAINER
                  _buildHoloCard(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isLoading)
                             _buildTerminalLoader(authProvider.loadingMessage)
                          else
                             _buildFormContent(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. SCANLINES OVERLAY (Retro Monitor Effect)
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.1),
                    Colors.transparent
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -- WIDGETS --

  Widget _buildFormContent() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Header Switcher
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _isLogin ? "USER AUTHENTICATION" : "AGENT REGISTRATION",
                style: GoogleFonts.exo2(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 30),

          // Inputs
          _buildNeonInput(
            controller: _emailController,
            label: "IDENTITY",
            icon: LucideIcons.scanLine,
            hint: "Enter Agent ID (Email)",
          ),
          const SizedBox(height: 20),
          _buildNeonInput(
            controller: _passwordController,
            label: "PASSKEY",
            icon: LucideIcons.lock,
            isPassword: true,
            obscureText: _obscurePassword,
            onToggle: () => setState(() => _obscurePassword = !_obscurePassword),
          ),

          AnimatedSize(
            duration: 300.ms,
            child: !_isLogin 
              ? Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: _buildNeonInput(
                    controller: _confirmPasswordController,
                    label: "CONFIRM PASSKEY",
                    icon: LucideIcons.checkCircle,
                    isPassword: true,
                    obscureText: _obscureConfirmPassword,
                    onToggle: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                    validator: (v) => v != _passwordController.text ? "Passkeys do not match" : null,
                  ),
                )
              : const SizedBox.shrink(),
          ),

          const SizedBox(height: 40),

          // Action Button
          Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(color: _accentCyan.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 5))
              ]
            ),
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentCyan,
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), // Sharp corners for tech feel
              ),
              child: Text(
                _isLogin ? "INITIATE SESSION" : "ESTABLISH LINK",
                style: GoogleFonts.exo2(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1),
              ),
            ),
          ).animate().shimmer(duration: 2.seconds, delay: 1.seconds),

          const SizedBox(height: 20),

          // Footer Toggle
          TextButton(
            onPressed: () {
              setState(() {
                _isLogin = !_isLogin;
                _formKey.currentState?.reset();
              });
            },
            child: Text(
              _isLogin ? "[ CREATE NEW PROFILE ]" : "[ BACK TO LOGIN ]",
              style: GoogleFonts.jetBrainsMono(color: Colors.white54, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  // The Holographic Glass Container
  Widget _buildHoloCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.4), // Darker base for contrast
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
            boxShadow: [
              // Subtle Inner Glow via BoxShadow hack not possible easily in flutter, 
              // using Outer shadow to simulate depth
              BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, spreadRadius: 5),
            ],
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.1),
                Colors.white.withOpacity(0.05),
                Colors.transparent,
              ],
            ),
          ),
          child: Stack(
            children: [
              // Top Highlight Line
              Positioned(top: 0, left: 0, right: 0, height: 1, 
                child: Container(color: Colors.white.withOpacity(0.3))),
              child,
            ],
          ),
        ),
      ),
    );
  }

  // Styled Input Field
  Widget _buildNeonInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggle,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.jetBrainsMono(color: _accentCyan, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          style: GoogleFonts.exo2(color: Colors.white, fontSize: 16),
          validator: validator ?? (val) => (val == null || val.isEmpty) ? "Required" : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.exo2(color: Colors.white24),
            prefixIcon: Icon(icon, color: Colors.white54, size: 20),
            suffixIcon: isPassword 
              ? IconButton(icon: Icon(obscureText ? LucideIcons.eyeOff : LucideIcons.eye, color: Colors.white38), onPressed: onToggle) 
              : null,
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4), 
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1))
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4), 
              borderSide: BorderSide(color: _accentCyan, width: 1)
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: const Color(0xFFFF2A6D)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTerminalLoader(String msg) {
    return Column(
      children: [
        SizedBox(
          height: 100, width: 100,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const CircularProgressIndicator(color: Color(0xFF00F0FF)),
              Icon(LucideIcons.cpu, color: _accentCyan, size: 40).animate(onPlay: (c)=>c.repeat()).fadeIn().fadeOut(),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(msg, style: GoogleFonts.jetBrainsMono(color: _accentCyan)),
      ],
    );
  }
}

// -- CUSTOM PAINTERS FOR BACKGROUND --

class RetroGridPainter extends CustomPainter {
  final double offset;
  RetroGridPainter({required this.offset});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00F0FF).withOpacity(0.15)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Draw Vertical Lines (Perspective)
    final centerX = size.width / 2;
    for (double i = -1; i <= 1; i += 0.1) {
      // Simple perspective simulation
      final x = centerX + (i * size.width);
      canvas.drawLine(Offset(centerX, 0), Offset(x, size.height), paint);
    }

    // Draw Horizontal Lines (Moving down)
    final spacing = 40.0;
    final totalLines = size.height / spacing;
    
    for (int i = 0; i < totalLines * 2; i++) {
      final y = ((i * spacing) + (offset * spacing * 4)) % (size.height * 1.5);
      if (y < size.height) {
        // Fade out near top (horizon)
        paint.color = const Color(0xFF00F0FF).withOpacity(
          0.15 * (y / size.height).clamp(0.0, 1.0)
        );
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant RetroGridPainter oldDelegate) => oldDelegate.offset != offset;
}
