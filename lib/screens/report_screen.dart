import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../widgets/glass_card.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({Key? key}) : super(key: key);

  // Mock data for audit logs
  static final List<Map<String, dynamic>> _mockLogs = [
    {
      'fileName': 'ceo_voice_msg.mp3',
      'fileType': 'audio',
      'date': 'Oct 24 • 14:02',
      'status': 'threat',
    },
    {
      'fileName': 'marketing_video.mp4',
      'fileType': 'video',
      'date': 'Oct 23 • 09:15',
      'status': 'clean',
    },
    {
      'fileName': 'profile_image.jpg',
      'fileType': 'image',
      'date': 'Oct 22 • 16:44',
      'status': 'clean',
    },
    {
      'fileName': 'interview_audio.wav',
      'fileType': 'audio',
      'date': 'Oct 21 • 11:30',
      'status': 'threat',
    },
    {
      'fileName': 'presentation_clip.mov',
      'fileType': 'video',
      'date': 'Oct 20 • 08:22',
      'status': 'clean',
    },
    {
      'fileName': 'suspicious_deepfake.mp4',
      'fileType': 'video',
      'date': 'Oct 19 • 19:51',
      'status': 'threat',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(context),
            const SizedBox(height: 24),

            // Log List
            Expanded(child: _buildLogList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Audit Logs', style: Theme.of(context).textTheme.displayMedium),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.surface.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.surface, width: 1),
            ),
            child: IconButton(
              icon: Icon(Icons.filter_list, color: AppTheme.textBody, size: 20),
              onPressed: () {
                // TODO: Implement filter functionality
              },
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _mockLogs.length,
      itemBuilder: (context, index) {
        final log = _mockLogs[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: _buildLogItem(log),
        );
      },
    );
  }

  Widget _buildLogItem(Map<String, dynamic> log) {
    final isThreat = log['status'] == 'threat';
    final statusColor = isThreat ? AppTheme.error : AppTheme.primaryAccent;
    final statusText = isThreat ? 'THREAT' : 'CLEAN';

    return GlassCard(
      padding: const EdgeInsets.all(16),
      height: 80,
      child: Row(
        children: [
          // Leading Icon
          _buildLeadingIcon(log['fileType']),
          const SizedBox(width: 16),

          // Title and Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  log['fileName'],
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppTheme.textHeadline,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  log['date'],
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Trailing Status Badge
          _buildStatusBadge(statusText, statusColor),
        ],
      ),
    );
  }

  Widget _buildLeadingIcon(String fileType) {
    IconData icon;
    switch (fileType) {
      case 'audio':
        icon = Icons.mic;
        break;
      case 'video':
        icon = Icons.videocam;
        break;
      case 'image':
        icon = Icons.image;
        break;
      default:
        icon = Icons.insert_drive_file;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppTheme.surface.withOpacity(0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: Colors.white.withOpacity(0.5), size: 20),
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'JetBrains Mono',
          fontWeight: FontWeight.bold,
          fontSize: 10,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
