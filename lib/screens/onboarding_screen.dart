import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'dart:ui'; // For ImageFilter

import '../providers/auth_provider.dart';

// Copying the Grid Painter from AuthScreen to maintain continuity
// In a real app, move this to a 'widgets/backgrounds.dart' file
class RetroGridPainter extends CustomPainter {
  final double offset;
  RetroGridPainter({required this.offset});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00F0FF).withOpacity(0.15)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final centerX = size.width / 2;
    for (double i = -1; i <= 1; i += 0.1) {
      final x = centerX + (i * size.width);
      canvas.drawLine(Offset(centerX, 0), Offset(x, size.height), paint);
    }

    final spacing = 40.0;
    final totalLines = size.height / spacing;
    
    for (int i = 0; i < totalLines * 2; i++) {
      final y = ((i * spacing) + (offset * spacing * 4)) % (size.height * 1.5);
      if (y < size.height) {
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

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _companyNameController = TextEditingController();
  final _businessDescriptionController = TextEditingController();
  
  String? _selectedIndustry;
  bool _isLoading = false;
  late AnimationController _gridController;

  // Theme Colors
  final Color _bgDark = const Color(0xFF02040A);
  final Color _accentCyan = const Color(0xFF00F0FF);
  final Color _accentPurple = const Color(0xFFBC13FE);

  final List<String> _industries = [
    'Technology & AI',
    'DeFi / Finance',
    'Bio-Healthcare',
    'Cyber-Retail',
    'Manufacturing',
    'EdTech',
    'Real Estate',
    'Logistics',
    'Energy Grid',
    'Media Stream',
    'Classified',
  ];

  @override
  void initState() {
    super.initState();
    _gridController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _gridController.dispose();
    _companyNameController.dispose();
    _businessDescriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedIndustry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("ERROR: SECTOR UNDEFINED", style: GoogleFonts.jetBrainsMono()),
          backgroundColor: const Color(0xFFFF2A6D),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Cinematic Delay
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.completeOnboarding(
      companyName: _companyNameController.text.trim(),
      industry: _selectedIndustry!,
      businessDescription: _businessDescriptionController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: Stack(
        children: [
          // 1. Background Grid (Matches AuthScreen)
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
          
          // 2. Ambient Glows (Purple heavy for "Setup" phase)
          Positioned(
            top: -150,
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
             .scale(duration: 6.seconds, begin: const Offset(1,1), end: const Offset(1.3, 1.3)),
          ),

          // 3. Main Interface
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(LucideIcons.arrowLeft, color: Colors.white70),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "SYSTEM CONFIGURATION",
                            style: GoogleFonts.exo2(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 2,
                            ),
                          ),
                          Text(
                            "DEFINE OPERATIONAL PARAMETERS",
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10,
                              color: _accentCyan,
                            ),
                          ),
                        ],
                      ).animate().fadeIn().slideX(begin: -0.2, end: 0),
                    ],
                  ),
                ),

                // Form Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: _buildHoloCard(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildNeonInput(
                                controller: _companyNameController,
                                label: "ENTITY DESIGNATION",
                                icon: LucideIcons.building,
                                hint: "e.g. CyberDyne Systems",
                              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),

                              const SizedBox(height: 24),

                              _buildNeonDropdown()
                                  .animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),

                              const SizedBox(height: 24),

                              _buildNeonInput(
                                controller: _businessDescriptionController,
                                label: "MISSION OBJECTIVES",
                                icon: LucideIcons.fileCode,
                                hint: "Describe operational protocols...",
                                maxLines: 5,
                                isTextArea: true,
                              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),

                              const SizedBox(height: 40),

                              // Submit Button
                              SizedBox(
                                height: 55,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _handleSubmit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _accentCyan,
                                    foregroundColor: Colors.black,
                                    elevation: 20,
                                    shadowColor: _accentCyan.withOpacity(0.5),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  child: _isLoading
                                      ? Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const SizedBox(
                                              height: 20, width: 20,
                                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                                            ),
                                            const SizedBox(width: 12),
                                            Text("PROCESSING...", style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold)),
                                          ],
                                        )
                                      : Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "INITIALIZE PROTOCOL",
                                              style: GoogleFonts.exo2(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 2,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(LucideIcons.chevronRight),
                                          ],
                                        ),
                                ),
                              ).animate().fadeIn(delay: 500.ms).shimmer(delay: 1.seconds, duration: 1.5.seconds),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- REUSABLE COMPONENTS (Specific to this screen) ---

  Widget _buildHoloCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: _accentPurple.withOpacity(0.1),
                blurRadius: 40,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Stack(
            children: [
              // Decorative Corner Lines
              Positioned(top: 0, left: 0, child: _cornerLine()),
              Positioned(top: 0, right: 0, child: _cornerLine()),
              Positioned(bottom: 0, left: 0, child: _cornerLine()),
              Positioned(bottom: 0, right: 0, child: _cornerLine()),
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _cornerLine() {
    return Container(
      width: 20, height: 20,
      decoration: BoxDecoration(
        border: Border.all(color: _accentCyan.withOpacity(0.5), width: 1),
      ),
    );
  }

  Widget _buildNeonInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    int maxLines = 1,
    bool isTextArea = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.jetBrainsMono(color: _accentCyan, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          style: GoogleFonts.jetBrainsMono(color: Colors.white),
          validator: (val) => (val == null || val.length < (isTextArea ? 20 : 3)) 
              ? "Invalid Parameter Input" : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.jetBrainsMono(color: Colors.white12),
            prefixIcon: isTextArea 
                ? Padding(padding: const EdgeInsets.only(bottom: 80), child: Icon(icon, color: Colors.white38)) 
                : Icon(icon, color: Colors.white38),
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
          ),
        ),
      ],
    );
  }

  Widget _buildNeonDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("OPERATIONAL SECTOR", style: GoogleFonts.jetBrainsMono(color: _accentCyan, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedIndustry,
          dropdownColor: const Color(0xFF1A1F2B), // Dark menu background
          style: GoogleFonts.jetBrainsMono(color: Colors.white),
          icon: Icon(LucideIcons.chevronDown, color: _accentCyan),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
            prefixIcon: const Icon(LucideIcons.briefcase, color: Colors.white38),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4), 
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1))
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4), 
              borderSide: BorderSide(color: _accentCyan, width: 1)
            ),
          ),
          items: _industries.map((industry) {
            return DropdownMenuItem(
              value: industry,
              child: Text(industry),
            );
          }).toList(),
          onChanged: (val) => setState(() => _selectedIndustry = val),
          validator: (val) => val == null ? "Sector Required" : null,
        ),
      ],
    );
  }
}