import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../models/app_models.dart';
import '../services/api_service.dart';

// -- THEME CONSTANTS --
const Color _bgDark = Color(0xFF02040A);
const Color _accentPurple = Color(0xFFBC13FE);
const Color _accentRed = Color(0xFFFF2A6D);

class DeepfakeScreen extends StatefulWidget {
  const DeepfakeScreen({Key? key}) : super(key: key);

  @override
  State<DeepfakeScreen> createState() => _DeepfakeScreenState();
}

class _DeepfakeScreenState extends State<DeepfakeScreen> with TickerProviderStateMixin {
  String selectedFileType = 'Video';
  bool _showResults = false;
  bool _isDecoding = false;
  double _score = 0;
  bool _isFake = false;
  File? _selectedFile;
  String? _selectedFileName;
  final ApiService _apiService = ApiService();

  late AnimationController _pulseController;
  late AnimationController _scannerController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _scannerController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_bgDark, const Color(0xFF0A0F1E)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 30),
                    Expanded(
                      child: _showResults 
                        ? _buildResultsView() 
                        : _buildUploadInterface(),
                    ),
                  ],
                ),
              ),
              if (_isDecoding) _buildDecodingOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "MEDIA VERIFICATION",
              style: GoogleFonts.exo2(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            Row(
              children: [
                const Icon(LucideIcons.fingerprint, size: 12, color: _accentPurple),
                const SizedBox(width: 6),
                Text(
                  "DEEPFAKE DETECTION ENGINE",
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10,
                    color: _accentPurple.withValues(alpha: 0.8),
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: const Icon(LucideIcons.history, color: Colors.white54, size: 20),
        ),
      ],
    );
  }

  Widget _buildUploadInterface() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFileTypeSelector(),
        const SizedBox(height: 30),
        Expanded(child: _buildDropZone()),
        const SizedBox(height: 30),
        _buildActionButton(),
      ],
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildFileTypeSelector() {
    final types = ['Video', 'Audio', 'Image'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: types.map((type) {
          final isSelected = selectedFileType == type;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedFileType = type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? _accentPurple.withValues(alpha: 0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: isSelected 
                    ? Border.all(color: _accentPurple.withValues(alpha: 0.5)) 
                    : null,
                ),
                child: Center(
                  child: Text(
                    type.toUpperCase(),
                    style: GoogleFonts.jetBrainsMono(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 12,
                      color: isSelected ? _accentPurple : Colors.white54,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDropZone() {
    return GestureDetector(
      onTap: _pickFile,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _accentPurple.withValues(alpha: 0.1 + (_pulseController.value * 0.1)),
                      blurRadius: 40,
                      spreadRadius: -10,
                    ),
                  ],
                ),
              ),
              CustomPaint(
                painter: _TechBorderPainter(color: _accentPurple.withValues(alpha: 0.5)),
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0F1E).withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _accentPurple.withValues(alpha: 0.05),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            RotationTransition(
                              turns: _scannerController,
                              child: const Icon(LucideIcons.scan, size: 50, color: Colors.white10),
                            ),
                            Icon(LucideIcons.cloud, size: 40, color: _accentPurple),
                          ],
                        ),
                      ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05)),
                      const SizedBox(height: 24),
                      Text(
                        _selectedFileName ?? "UPLOAD SOURCE MEDIA",
                        style: GoogleFonts.exo2(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedFileName ?? "SUPPORTED: ${selectedFileType == 'Video' ? 'MP4, MOV, MKV' : selectedFileType == 'Audio' ? 'MP3, WAV, FLAC' : 'JPG, PNG, RAW'}",
                        style: GoogleFonts.jetBrainsMono(color: Colors.white38, fontSize: 10),
                        textAlign: TextAlign.center,
                      ),
                      if (_selectedFileName != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Tap to replace',
                          style: GoogleFonts.jetBrainsMono(color: _accentPurple, fontSize: 9),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActionButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _handleScan,
        style: ElevatedButton.styleFrom(
          backgroundColor: _accentPurple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 20,
          shadowColor: _accentPurple.withValues(alpha: 0.4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.scanLine, size: 20),
            const SizedBox(width: 12),
            Text(
              "INITIATE ANALYSIS",
              style: GoogleFonts.exo2(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
            ),
          ],
        ),
      ),
    );
  }

  // --- RESULTS VIEW ---
  Widget _buildResultsView() {
    return Column(
      children: [
        // Top Bar
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("ANALYSIS COMPLETE", style: GoogleFonts.exo2(color: Colors.white, fontSize: 18)),
            IconButton(
              icon: const Icon(LucideIcons.x, color: Colors.white),
              onPressed: () => setState(() => _showResults = false),
            ),
          ],
        ),
        const SizedBox(height: 20),
        
        // Result Card (Assuming you have this widget, styled it to fit)
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildHoloResultCard(), // Custom wrapper around your result
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: () => setState(() => _showResults = false),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      "SCAN NEXT FILE",
                      style: GoogleFonts.jetBrainsMono(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildHoloResultCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _isFake ? _accentRed.withValues(alpha: 0.5) : const Color(0xFF00FF94).withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              // Use your existing ScanResultCard here, or rebuild it
              // For demo, I'll put a placeholder that matches style
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      _isFake ? LucideIcons.alertTriangle : LucideIcons.checkCircle,
                      size: 64,
                      color: _isFake ? _accentRed : const Color(0xFF00FF94),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _isFake ? "DEEPFAKE DETECTED" : "MEDIA AUTHENTIC",
                      style: GoogleFonts.exo2(
                        fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "CONFIDENCE SCORE: ${_score.toInt()}%",
                      style: GoogleFonts.jetBrainsMono(
                        color: _isFake ? _accentRed : const Color(0xFF00FF94),
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- DECODING OVERLAY ---
  Widget _buildDecodingOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.85),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Center(
            child: Container(
              width: 300,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0F1E),
                border: Border.all(color: _accentPurple.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: _accentPurple.withValues(alpha: 0.2), blurRadius: 30)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: _accentPurple),
                  const SizedBox(height: 24),
                  Text(
                    "Analyzing media...",
                    style: GoogleFonts.exo2(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (_selectedFileName != null)
                    Text(
                      _selectedFileName!,
                      style: GoogleFonts.jetBrainsMono(color: Colors.white70, fontSize: 11),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- LOGIC ---
  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _allowedExtensions(),
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _selectedFileName = result.files.single.name;
      });
    }
  }

  List<String> _allowedExtensions() {
    switch (selectedFileType) {
      case 'Audio':
        return ['mp3', 'wav', 'flac'];
      case 'Image':
        return ['jpg', 'jpeg', 'png'];
      default:
        return ['mp4', 'mov', 'mkv'];
    }
  }

  Future<void> _handleScan() async {
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a file before initiating analysis.')),
      );
      return;
    }

    setState(() {
      _isDecoding = true;
      _showResults = false;
    });

    try {
      final ScanLog log = await _apiService.uploadMedia(_selectedFile!, selectedFileType.toLowerCase());
      if (!mounted) return;

      setState(() {
        _score = log.deepfakeScore;
        _isFake = log.isDeepfake;
        _isDecoding = false;
        _showResults = true;
      });

      if (_isFake) HapticFeedback.heavyImpact();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDecoding = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Scan failed: $e')),
      );
    }
  }
}

// --- PAINTERS ---
class _TechBorderPainter extends CustomPainter {
  final Color color;
  _TechBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();
    final r = 24.0; // Radius matches container
    final w = size.width;
    final h = size.height;
    final dash = 20.0;

    // Corners
    // Top Left
    path.moveTo(0, dash);
    path.lineTo(0, r);
    path.arcToPoint(Offset(r, 0), radius: Radius.circular(r), clockwise: true);
    path.lineTo(dash + r, 0);

    // Top Right
    path.moveTo(w - dash - r, 0);
    path.lineTo(w - r, 0);
    path.arcToPoint(Offset(w, r), radius: Radius.circular(r), clockwise: true);
    path.lineTo(w, dash + r);

    // Bottom Right
    path.moveTo(w, h - dash - r);
    path.lineTo(w, h - r);
    path.arcToPoint(Offset(w - r, h), radius: Radius.circular(r), clockwise: true);
    path.lineTo(w - dash - r, h);

    // Bottom Left
    path.moveTo(dash + r, h);
    path.lineTo(r, h);
    path.arcToPoint(Offset(0, h - r), radius: Radius.circular(r), clockwise: true);
    path.lineTo(0, h - dash - r);

    canvas.drawPath(path, paint);

    // Dashed lines in between
    final dashPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    // Simple dash logic for spaces
    canvas.drawLine(Offset(dash + r + 10, 0), Offset(w - dash - r - 10, 0), dashPaint);
    canvas.drawLine(Offset(0, dash + r + 10), Offset(0, h - dash - r - 10), dashPaint);
    canvas.drawLine(Offset(w, dash + r + 10), Offset(w, h - dash - r - 10), dashPaint);
    canvas.drawLine(Offset(dash + r + 10, h), Offset(w - dash - r - 10, h), dashPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}