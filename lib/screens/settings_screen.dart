import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../widgets/visual_components.dart'; // Ensure mesh background is available
import '../providers/auth_provider.dart'; // To hook up logout

// -- THEME CONSTANTS --
const Color _bgDark = Color(0xFF02040A);
const Color _accentCyan = Color(0xFF00F0FF);
const Color _accentPurple = Color(0xFFBC13FE);
const Color _accentRed = Color(0xFFFF2A6D);

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Mock State for Toggles
  bool _biometricsEnabled = true;
  bool _notificationsEnabled = true;
  bool _hapticsEnabled = true;
  bool _auditLogSharing = false;
  double _sensitivity = 0.8;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: _bgDark,
      body: MeshGradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    children: [
                      // Profile Section
                      _buildProfileCard(authProvider),
                      const SizedBox(height: 30),

                      // Settings Modules
                      _buildSectionTitle("SECURITY PROTOCOLS"),
                      _buildSettingsGroup([
                        _buildToggle("BIOMETRIC ACCESS", "Require fingerprint for entry", _biometricsEnabled, (v) => setState(() => _biometricsEnabled = v)),
                        _buildToggle("2FA AUTHENTICATION", "Hardware key verification", true, (v) {}), 
                        _buildToggle("AUDIT LOG SHARING", "Auto-transmit logs to central", _auditLogSharing, (v) => setState(() => _auditLogSharing = v)),
                      ]),

                      _buildSectionTitle("NEURAL INTERFACE"),
                      _buildSettingsGroup([
                        _buildToggle("HAPTIC FEEDBACK", "Tactile response on interaction", _hapticsEnabled, (v) => setState(() => _hapticsEnabled = v)),
                        _buildSlider("AI SENSITIVITY", "Deepfake detection threshold", _sensitivity, (v) => setState(() => _sensitivity = v)),
                      ]),
                      
                      _buildSectionTitle("SYSTEM"),
                      _buildSettingsGroup([
                        _buildActionRow("ENCRYPTED BACKUP", "Last sync: 14m ago", LucideIcons.cloud),
                        _buildActionRow("FIRMWARE VERSION", "v.4.0.2 (Stable)", LucideIcons.cpu),
                      ]),

                      const SizedBox(height: 40),

                      // Logout Button
                      _buildLogoutButton(context, authProvider),
                      const SizedBox(height: 100), // Bottom padding for floating nav
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGETS ---

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "SYSTEM CONFIG",
            style: GoogleFonts.exo2(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.shieldCheck, size: 14, color: _accentCyan),
                const SizedBox(width: 6),
                Text(
                  "PROTECTED",
                  style: GoogleFonts.jetBrainsMono(color: _accentCyan, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(AuthProvider auth) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _accentPurple.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              // Avatar with rotating ring
              Container(
                width: 70, height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _accentPurple.withOpacity(0.5), width: 2),
                  image: const DecorationImage(
                    image: NetworkImage("https://i.pravatar.cc/150?img=11"), // Mock Avatar
                    fit: BoxFit.cover,
                  ),
                ),
              ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 3.seconds, delay: 5.seconds),
              
              const SizedBox(width: 20),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "AGENT ${auth.companyName?.toUpperCase() ?? 'UNKNOWN'}",
                      style: GoogleFonts.exo2(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      auth.userEmail ?? "NO_ID_FOUND",
                      style: GoogleFonts.jetBrainsMono(color: Colors.white54, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildBadge("LEVEL 5 CLEARANCE", _accentPurple),
                        const SizedBox(width: 8),
                        _buildBadge("ADMIN", _accentCyan),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: GoogleFonts.jetBrainsMono(color: color, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          const Icon(LucideIcons.hash, size: 14, color: _accentCyan),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.jetBrainsMono(
              color: _accentCyan, 
              fontSize: 12, 
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Container(height: 1, color: _accentCyan.withOpacity(0.2))),
        ],
      ),
    );
  }

  Widget _buildSettingsGroup(List<Widget> children) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(children: children),
        ),
      ),
    );
  }

  Widget _buildToggle(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.exo2(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: GoogleFonts.jetBrainsMono(color: Colors.white38, fontSize: 10)),
              ],
            ),
          ),
          
          // Custom Neon Switch
          GestureDetector(
            onTap: () => onChanged(!value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 50, height: 26,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: value ? _accentCyan.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                border: Border.all(
                  color: value ? _accentCyan : Colors.white.withOpacity(0.2),
                ),
                boxShadow: value ? [BoxShadow(color: _accentCyan.withOpacity(0.3), blurRadius: 8)] : [],
              ),
              child: Stack(
                children: [
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      width: 20, height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: value ? _accentCyan : Colors.white38,
                        boxShadow: value ? [BoxShadow(color: _accentCyan, blurRadius: 4)] : [],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider(String title, String subtitle, double value, Function(double) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: GoogleFonts.exo2(color: Colors.white, fontWeight: FontWeight.bold)),
              Text("${(value * 100).toInt()}%", style: GoogleFonts.jetBrainsMono(color: _accentCyan)),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _accentCyan,
              inactiveTrackColor: Colors.white10,
              thumbColor: Colors.white,
              overlayColor: _accentCyan.withOpacity(0.2),
              trackHeight: 2,
            ),
            child: Slider(
              value: value,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow(String title, String subtitle, IconData icon) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 20),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.exo2(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text(subtitle, style: GoogleFonts.jetBrainsMono(color: Colors.white38, fontSize: 10)),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, color: Colors.white24, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, AuthProvider auth) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: () {
          // Add a cool dialog later
          auth.logout();
          Navigator.of(context).pushReplacementNamed('/auth');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: _accentRed,
          side: const BorderSide(color: _accentRed),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.power, size: 20),
            const SizedBox(width: 12),
            Text(
              "TERMINATE SESSION",
              style: GoogleFonts.exo2(fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
          ],
        ),
      ),
    );
  }
}