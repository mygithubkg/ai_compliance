import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../models/app_models.dart';
import '../services/api_service.dart';

// -- THEME CONSTANTS --
const Color _bgDark = Color(0xFF02040A);
const Color _accentCyan = Color(0xFF00F0FF);
const Color _accentPurple = Color(0xFFBC13FE);
const Color _accentRed = Color(0xFFFF2A6D);

class AuditorScreen extends StatefulWidget {
  const AuditorScreen({Key? key}) : super(key: key);

  @override
  State<AuditorScreen> createState() => _AuditorScreenState();
}

class _AuditorScreenState extends State<AuditorScreen> with TickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  bool _isUploading = false;
  late final AnimationController _scanController;
  late final Animation<double> _scanPosition;
  late final AnimationController _gridController;

  @override
  void initState() {
    super.initState();
    // Laser Animation
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _scanPosition = Tween<double>(begin: 0.0, end: 1.0)
        .chain(CurveTween(curve: Curves.easeInOutSine))
        .animate(_scanController);

    // Background Grid Animation
    _gridController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _scanController.dispose();
    _gridController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: Stack(
        children: [
          // 1. ANIMATED GRID BACKGROUND
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _gridController,
              builder: (context, _) => CustomPaint(
                painter: _RetroGridPainter(offset: _gridController.value),
              ),
            ),
          ),

          // 2. MAIN INTERFACE
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 30),
                  _buildHUDStats(),
                  const SizedBox(height: 30),
                  Expanded(
                    child: GestureDetector(
                      onTap: _selectDocument,
                      child: _buildScannerBed(),
                    ),
                  ),
                  if (_isUploading) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: const [
                        SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: _accentCyan),
                        ),
                        SizedBox(width: 8),
                        Text('Uploading & analyzing...', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ],
                  const SizedBox(height: 30),
                  _buildDataLog(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- HEADER SECTION ---
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "COMPLIANCE SCANNER",
              style: GoogleFonts.exo2(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            Row(
              children: [
                const Icon(LucideIcons.activity, size: 12, color: _accentCyan),
                const SizedBox(width: 6),
                Text(
                  "LEGAL ANALYSIS PROTOCOL // V.4.0.2",
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10,
                    color: _accentCyan.withValues(alpha: 0.8),
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _accentCyan.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: _accentCyan.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 6, height: 6,
                decoration: const BoxDecoration(color: _accentCyan, shape: BoxShape.circle),
              ).animate(onPlay: (c)=>c.repeat()).fadeIn(duration: 500.ms).fadeOut(duration: 500.ms),
              const SizedBox(width: 8),
              Text(
                "SYSTEM READY",
                style: GoogleFonts.jetBrainsMono(color: _accentCyan, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- HUD STATS ---
  Widget _buildHUDStats() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStat("DOCS PROCESSED", "1,024", _accentCyan),
          _buildDivider(),
          _buildStat("THREAT LEVEL", "MINIMAL", _accentRed),
          _buildDivider(),
          _buildStat("ACCURACY", "99.9%", const Color(0xFF00FF94)),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildStat(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.jetBrainsMono(fontSize: 9, color: Colors.white38)),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.exo2(fontSize: 16, fontWeight: FontWeight.bold, color: valueColor)),
      ],
    );
  }

  Widget _buildDivider() => Container(width: 1, height: 30, color: Colors.white10);

  // --- SCANNER BED (THE HERO) ---
  Widget _buildScannerBed() {
    return Stack(
      children: [
        // The Container Frame
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0A0F1E).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Grid Pattern inside the bed
                CustomPaint(painter: _ScannerGridPainter()),
                
                // 2. Corner Brackets (Tech Look)
                CustomPaint(painter: _CornerBracketPainter(color: _accentCyan)),

                // 3. Central Drop Icon
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _accentCyan.withValues(alpha: 0.05),
                          border: Border.all(color: _accentCyan.withValues(alpha: 0.2)),
                        ),
                        child: const Icon(LucideIcons.fileScan, size: 40, color: _accentCyan),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "INITIATE UPLOAD SEQUENCE",
                        style: GoogleFonts.exo2(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "DRAG .PDF OR .DOCX TO TERMINAL",
                        style: GoogleFonts.jetBrainsMono(color: Colors.white38, fontSize: 10),
                      ),
                    ],
                  ),
                ),

                // 4. The Laser Beam
                AnimatedBuilder(
                  animation: _scanPosition,
                  builder: (context, _) {
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final pos = constraints.maxHeight * _scanPosition.value;
                        return Positioned(
                          top: pos,
                          left: 0, right: 0,
                          child: Column(
                            children: [
                              // The Glowing Line
                              Container(
                                height: 2,
                                decoration: BoxDecoration(
                                  color: _accentCyan,
                                  boxShadow: [
                                    BoxShadow(color: _accentCyan, blurRadius: 10, spreadRadius: 1),
                                    BoxShadow(color: Colors.white, blurRadius: 5),
                                  ],
                                ),
                              ),
                              // The "Curtain" trailing effect
                              Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      _accentCyan.withValues(alpha: 0.3),
                                      Colors.transparent
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms).scale();
  }

  // --- RECENT UPLOADS ---
  Widget _buildDataLog() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("DATA LOG", style: GoogleFonts.exo2(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) => _buildDataChip(index),
          ),
        ),
      ],
    );
  }

  Widget _buildDataChip(int index) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(LucideIcons.fileLock, size: 16, color: _accentPurple),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "EVIDENCE_LOG_00${index+1}.PDF",
                  style: GoogleFonts.jetBrainsMono(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            height: 4,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 0.7, // Mock progress
              child: Container(color: _accentPurple),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "ENCRYPTING... 78%",
            style: GoogleFonts.jetBrainsMono(color: _accentPurple, fontSize: 8),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (500 + (index * 100)).ms).slideX();
  }

  Future<void> _selectDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx'],
    );

    if (result == null || result.files.single.path == null) return;

    setState(() => _isUploading = true);

    try {
      final file = File(result.files.single.path!);
      final AuditResult audit = await _apiService.uploadDocument(file);
      if (!mounted) return;

      setState(() => _isUploading = false);
      await showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: const Color(0xFF0A0F1E),
            title: Text('Analysis Complete', style: GoogleFonts.exo2(color: Colors.white)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Risk Score: ${audit.riskScore.toStringAsFixed(2)}', style: GoogleFonts.jetBrainsMono(color: Colors.white70)),
                const SizedBox(height: 12),
                Text('Red Flags', style: GoogleFonts.exo2(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...audit.redFlags.map((flag) => Text('• $flag', style: GoogleFonts.jetBrainsMono(color: Colors.white70, fontSize: 12))),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Document analysis failed: $e')),
      );
    }
  }
}

// --- PAINTERS ---

class _RetroGridPainter extends CustomPainter {
  final double offset;
  _RetroGridPainter({required this.offset});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _accentCyan.withValues(alpha: 0.05)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final centerX = size.width / 2;
    for (double i = -1; i <= 1; i += 0.2) {
      final x = centerX + (i * size.width);
      canvas.drawLine(Offset(centerX, -100), Offset(x, size.height), paint);
    }

    final spacing = 40.0;
    for (int i = 0; i < 20; i++) {
      final y = ((i * spacing) + (offset * spacing * 4)) % (size.height + 100);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }
  @override
  bool shouldRepaint(covariant _RetroGridPainter old) => old.offset != offset;
}

class _ScannerGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 1;

    // Draw a fine grid inside
    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _CornerBracketPainter extends CustomPainter {
  final Color color;
  _CornerBracketPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const length = 20.0;
    final w = size.width;
    final h = size.height;

    // Top Left
    canvas.drawPath(Path()..moveTo(0, length)..lineTo(0, 0)..lineTo(length, 0), paint);
    // Top Right
    canvas.drawPath(Path()..moveTo(w - length, 0)..lineTo(w, 0)..lineTo(w, length), paint);
    // Bottom Left
    canvas.drawPath(Path()..moveTo(0, h - length)..lineTo(0, h)..lineTo(length, h), paint);
    // Bottom Right
    canvas.drawPath(Path()..moveTo(w - length, h)..lineTo(w, h)..lineTo(w, h - length), paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}