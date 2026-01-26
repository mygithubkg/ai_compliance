import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/app_models.dart';
import '../services/api_service.dart';
import '../widgets/visual_components.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final Color _accentCyan = const Color(0xFF00F0FF);
  final ApiService _apiService = ApiService();
  late Future<List<NewsArticle>> _newsFuture;

  @override
  void initState() {
    super.initState();
    _newsFuture = _apiService.fetchNews(1); // TODO: wire company id from auth/onboarding
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Allows content behind bottom nav
      body: MeshGradientBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _buildTopBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 100),
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          // THE HERO: 3D GLOBE
                          const SizedBox(
                            height: 300,
                            child: GlobeVisualizer(),
                          ).animate().fadeIn(duration: 1.seconds).scale(),
                          
                          // STATUS METRICS
                          _buildStatusTicker(),
                          
                          const SizedBox(height: 30),
                          
                          // FEED SECTION
                          _buildFeedHeader(),
                          _buildNewsFeed(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              
              // FLOATING BOTTOM NAV (Command Deck)
              Align(
                alignment: Alignment.bottomCenter,
                child: _buildFloatingNav(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _accentCyan.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _accentCyan.withOpacity(0.3)),
                ),
                child: Icon(LucideIcons.shield, color: _accentCyan, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("SENTINEL", style: GoogleFonts.exo2(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18, letterSpacing: 1)),
                  Text("ONLINE // SECURE", style: GoogleFonts.jetBrainsMono(color: _accentCyan, fontSize: 10)),
                ],
              ),
            ],
          ),
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: const DecorationImage(
                image: NetworkImage("https://i.pravatar.cc/150?img=33"), // Placeholder
                fit: BoxFit.cover,
              ),
              border: Border.all(color: Colors.white24, width: 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTicker() {
    return SizedBox(
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _buildMetric("GLOBAL THREAT", "LOW", const Color(0xFF00FF94)),
          _buildMetric("ACTIVE NODES", "428", Colors.white),
          _buildMetric("AI LATENCY", "12ms", _accentCyan),
          _buildMetric("ENCRYPTION", "AES-256", Colors.purpleAccent),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: GoogleFonts.jetBrainsMono(fontSize: 9, color: Colors.white54)),
          Text(value, style: GoogleFonts.exo2(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildFeedHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Text("LIVE INTELLIGENCE", style: GoogleFonts.exo2(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const Spacer(),
          Icon(LucideIcons.wifi, size: 16, color: _accentCyan.withOpacity(0.7)),
          const SizedBox(width: 8),
          Text("LIVE", style: GoogleFonts.jetBrainsMono(color: _accentCyan, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildNewsFeed() {
    return FutureBuilder<List<NewsArticle>>(
      future: _newsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Text(
              'Unable to load news: ${snapshot.error}',
              style: GoogleFonts.jetBrainsMono(color: Colors.redAccent, fontSize: 11),
            ),
          );
        }

        final articles = snapshot.data ?? [];
        if (articles.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Text(
              'No live intelligence yet. Check back shortly.',
              style: GoogleFonts.jetBrainsMono(color: Colors.white60, fontSize: 11),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: articles.length,
          itemBuilder: (context, index) => _buildNewsCard(articles[index], index),
        );
      },
    );
  }

  Widget _buildNewsCard(NewsArticle article, int index) {
    final Color badgeColor = _riskColor(article.riskScore);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.02),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.05),
                Colors.transparent,
              ],
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_riskIcon(article.riskScore), color: badgeColor, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(article.title, style: GoogleFonts.exo2(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                        const SizedBox(width: 8),
                        Text('${article.riskScore.toStringAsFixed(0)}%', style: GoogleFonts.jetBrainsMono(color: badgeColor, fontSize: 10)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(article.description, style: GoogleFonts.jetBrainsMono(color: Colors.white70, fontSize: 11)),
                    const SizedBox(height: 6),
                    Text('Source: ${article.source}', style: GoogleFonts.jetBrainsMono(color: Colors.white38, fontSize: 9)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (100 * index).ms).slideX();
  }

  Color _riskColor(double score) {
    if (score >= 75) return const Color(0xFFFF2A6D);
    if (score >= 50) return Colors.amber;
    return const Color(0xFF00FF94);
  }

  IconData _riskIcon(double score) {
    if (score >= 75) return LucideIcons.alertTriangle;
    if (score >= 50) return LucideIcons.shieldAlert;
    return LucideIcons.checkCircle;
  }

  Widget _buildFloatingNav() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 70,
          margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A).withOpacity(0.8),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _navItem(LucideIcons.layoutDashboard, true),
              _navItem(LucideIcons.fileSearch, false),
              _navItem(LucideIcons.shieldCheck, false),
              _navItem(LucideIcons.settings, false),
            ],
          ),
        ),
      ),
    ).animate().slideY(begin: 1.0, end: 0);
  }

  Widget _navItem(IconData icon, bool isActive) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: isActive ? BoxDecoration(
        color: _accentCyan.withOpacity(0.2),
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: _accentCyan.withOpacity(0.2), blurRadius: 10)]
      ) : null,
      child: Icon(icon, color: isActive ? _accentCyan : Colors.white54, size: 22),
    );
  }
}