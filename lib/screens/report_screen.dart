import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../widgets/visual_components.dart'; 

// -- THEME CONSTANTS --
const Color _bgDark = Color(0xFF02040A);
const Color _accentCyan = Color(0xFF00F0FF);
const Color _accentRed = Color(0xFFFF2A6D);
const Color _accentPurple = Color(0xFFBC13FE);

class ReportScreen extends StatefulWidget {
  const ReportScreen({Key? key}) : super(key: key);

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  // Mock Data
  final List<Map<String, dynamic>> _logs = [
    {
      'fileName': 'ceo_voice_msg.mp3',
      'fileType': 'audio',
      'date': '14:02',
      'status': 'threat',
      'id': 'LOG_8922',
    },
    {
      'fileName': 'marketing_video.mp4',
      'fileType': 'video',
      'date': '09:15',
      'status': 'clean',
      'id': 'LOG_8921',
    },
    {
      'fileName': 'profile_image.jpg',
      'fileType': 'image',
      'date': 'YESTERDAY',
      'status': 'clean',
      'id': 'LOG_8920',
    },
    {
      'fileName': 'interview_audio.wav',
      'fileType': 'audio',
      'date': 'OCT 21',
      'status': 'threat',
      'id': 'LOG_8919',
    },
    {
      'fileName': 'presentation_clip.mov',
      'fileType': 'video',
      'date': 'OCT 20',
      'status': 'clean',
      'id': 'LOG_8918',
    },
    {
      'fileName': 'suspicious_deepfake.mp4',
      'fileType': 'video',
      'date': 'OCT 19',
      'status': 'threat',
      'id': 'LOG_8917',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.5,
            colors: [
              _accentPurple.withOpacity(0.1),
              _bgDark,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildStatsRow(),
              const SizedBox(height: 20),
              _buildSearchTerminal(),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  itemCount: _logs.length,
                  itemBuilder: (context, index) {
                    return _buildTimelineItem(_logs[index], index, index == _logs.length - 1);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- HEADER ---
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "SECURITY LEDGER",
                style: GoogleFonts.exo2(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              Row(
                children: [
                  const Icon(LucideIcons.database, size: 12, color: _accentPurple),
                  const SizedBox(width: 6),
                  Text(
                    "ENCRYPTED DATABASE // ACCESS GRANTED",
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: _accentPurple.withOpacity(0.8),
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: const Icon(LucideIcons.slidersHorizontal, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }

  // --- STATS ROW ---
  Widget _buildStatsRow() {
    return Container(
      height: 80,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          _buildStatItem("TOTAL SCANS", "1,240", Colors.white),
          _buildVerticalDivider(),
          _buildStatItem("THREATS DETECTED", "42", _accentRed),
          _buildVerticalDivider(),
          _buildStatItem("SAFE FILES", "1,198", _accentCyan),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: GoogleFonts.exo2(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: GoogleFonts.jetBrainsMono(fontSize: 8, color: Colors.white38)),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(width: 1, height: 40, color: Colors.white.withOpacity(0.1));
  }

  // --- SEARCH TERMINAL ---
  Widget _buildSearchTerminal() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        height: 50,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _accentCyan.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Text(">", style: GoogleFonts.jetBrainsMono(color: _accentCyan, fontWeight: FontWeight.bold)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "QUERY_LOG_DATABASE...",
                style: GoogleFonts.jetBrainsMono(color: _accentCyan.withOpacity(0.5)),
              ).animate(onPlay: (c) => c.repeat()).fadeIn(duration: 1.seconds).fadeOut(duration: 1.seconds),
            ),
            const Icon(LucideIcons.search, size: 18, color: _accentCyan),
          ],
        ),
      ),
    );
  }

  // --- TIMELINE ITEM ---
  Widget _buildTimelineItem(Map<String, dynamic> log, int index, bool isLast) {
    final isThreat = log['status'] == 'threat';
    final color = isThreat ? _accentRed : _accentCyan;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Timeline Graphic
          SizedBox(
            width: 50,
            child: Column(
              children: [
                Text(
                  log['date'],
                  style: GoogleFonts.jetBrainsMono(fontSize: 10, color: Colors.white38, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Container(
                  width: 12, height: 12,
                  decoration: BoxDecoration(
                    color: _bgDark,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                    boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8)],
                  ),
                ),
                Expanded(
                  child: isLast 
                    ? const SizedBox.shrink() 
                    : Container(width: 2, color: color.withOpacity(0.2)),
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 12),

          // 2. The Card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _getFileIcon(log['fileType']),
                            color: color,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                log['fileName'],
                                style: GoogleFonts.exo2(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    log['id'],
                                    style: GoogleFonts.jetBrainsMono(color: Colors.white38, fontSize: 10),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: color.withOpacity(0.3)),
                                    ),
                                    child: Text(
                                      log['status'].toString().toUpperCase(),
                                      style: GoogleFonts.jetBrainsMono(color: color, fontSize: 8, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Icon(LucideIcons.chevronRight, color: Colors.white24, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.1, end: 0);
  }

  IconData _getFileIcon(String type) {
    switch (type) {
      case 'audio': return LucideIcons.mic;
      case 'video': return LucideIcons.video;
      case 'image': return LucideIcons.image;
      default: return LucideIcons.file;
    }
  }
}