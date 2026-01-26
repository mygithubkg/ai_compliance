import 'package:flutter/material.dart';
import '../app_theme.dart';
import 'glass_card.dart';

class ScanResultCard extends StatelessWidget {
  final double score;
  final bool isFake;

  const ScanResultCard({Key? key, required this.score, required this.isFake})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progressColor = isFake ? AppTheme.error : AppTheme.primaryAccent;
    final verdictColor = isFake ? AppTheme.error : AppTheme.primaryAccent;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Verdict Banner
        _buildVerdictBanner(verdictColor),
        const SizedBox(height: 32),

        // Score Reactor (Circular Progress)
        _buildScoreReactor(progressColor),
        const SizedBox(height: 40),

        // Breakdown Grid
        _buildBreakdownGrid(),
      ],
    );
  }

  Widget _buildVerdictBanner(Color verdictColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: verdictColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: verdictColor, width: 2),
      ),
      child: Text(
        isFake ? '⚠️ ANOMALY DETECTED' : '✅ VERIFIED AUTHENTIC',
        style: TextStyle(
          fontFamily: 'JetBrains Mono',
          fontWeight: FontWeight.bold,
          fontSize: 14,
          letterSpacing: 1.5,
          color: verdictColor,
        ),
      ),
    );
  }

  Widget _buildScoreReactor(Color progressColor) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(begin: 0, end: score / 100),
      builder: (context, value, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Background Circle (Track)
            SizedBox(
              width: 200,
              height: 200,
              child: CircularProgressIndicator(
                value: 1.0,
                strokeWidth: 12,
                color: AppTheme.surface,
                backgroundColor: Colors.transparent,
              ),
            ),
            // Progress Circle (Value)
            SizedBox(
              width: 200,
              height: 200,
              child: CircularProgressIndicator(
                value: value,
                strokeWidth: 12,
                strokeCap: StrokeCap.round,
                color: progressColor,
                backgroundColor: Colors.transparent,
              ),
            ),
            // Center Text
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(value * 100).toInt()}%',
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontWeight: FontWeight.bold,
                    fontSize: 48,
                    color: AppTheme.textHeadline,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'CONFIDENCE',
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    letterSpacing: 2,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildBreakdownGrid() {
    return Row(
      children: [
        Expanded(
          child: _buildDataCard('Visual Artifacts', 'High', AppTheme.error),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildDataCard('Audio Jitter', '0.02ms', AppTheme.secondary),
        ),
        const SizedBox(width: 12),
        Expanded(child: _buildDataCard('Metadata', 'Spoofed', AppTheme.error)),
      ],
    );
  }

  Widget _buildDataCard(String label, String value, Color accentColor) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
