import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../widgets/glass_card.dart';
import 'package:lucide_icons/lucide_icons.dart';

enum Severity { high, medium, low }

class NewsItem {
  final String id;
  final String title;
  final String description;
  final Severity severity;
  final DateTime timestamp;
  final String category;

  NewsItem({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.timestamp,
    required this.category,
  });
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  // Mock news feed data
  static final List<NewsItem> _newsItems = [
    NewsItem(
      id: '1',
      title: 'New GDPR Regulation Update',
      description:
          'European Union announces new data protection requirements affecting AI systems. Companies must update compliance protocols by Q2 2026.',
      severity: Severity.high,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      category: 'Regulation',
    ),
    NewsItem(
      id: '2',
      title: 'AI Bias Detection Tool Released',
      description:
          'New open-source tool helps identify and mitigate bias in machine learning models. Recommended for all compliance teams.',
      severity: Severity.medium,
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      category: 'Tool',
    ),
    NewsItem(
      id: '3',
      title: 'Industry Best Practices Update',
      description:
          'Updated guidelines for AI transparency and explainability. Review recommended for all stakeholders.',
      severity: Severity.low,
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      category: 'Guidelines',
    ),
    NewsItem(
      id: '4',
      title: 'Security Vulnerability Patched',
      description:
          'Critical security update available for AI compliance frameworks. Immediate action required.',
      severity: Severity.high,
      timestamp: DateTime.now().subtract(const Duration(hours: 8)),
      category: 'Security',
    ),
    NewsItem(
      id: '5',
      title: 'Quarterly Compliance Report Due',
      description:
          'Reminder: Quarterly compliance reports are due next week. Ensure all documentation is up to date.',
      severity: Severity.medium,
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      category: 'Reminder',
    ),
  ];

  Color _getSeverityColor(Severity severity) {
    switch (severity) {
      case Severity.high:
        return AppTheme.error; // Red
      case Severity.medium:
        return Colors.amber; // Yellow
      case Severity.low:
        return Colors.green; // Green
    }
  }

  String _getSeverityLabel(Severity severity) {
    switch (severity) {
      case Severity.high:
        return 'High';
      case Severity.medium:
        return 'Medium';
      case Severity.low:
        return 'Low';
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Generate timestamps for mock data
    final now = DateTime.now();
    final newsWithTimestamps = _newsItems.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      return NewsItem(
        id: item.id,
        title: item.title,
        description: item.description,
        severity: item.severity,
        timestamp: now.subtract(Duration(hours: index * 2)),
        category: item.category,
      );
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Command Center',
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Security Overview',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: newsWithTimestamps.length,
                itemBuilder: (context, index) {
                  final item = newsWithTimestamps[index];
                  final severityColor = _getSeverityColor(item.severity);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Row
                          Row(
                            children: [
                              // Severity Badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: severityColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: severityColor.withOpacity(0.5),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: severityColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _getSeverityLabel(item.severity),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: severityColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              // Category & Time
                              Row(
                                children: [
                                  Icon(
                                    LucideIcons.tag,
                                    size: 14,
                                    color: AppTheme.textBody.withOpacity(0.5),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    item.category,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AppTheme.textBody.withOpacity(
                                            0.5,
                                          ),
                                        ),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(
                                    LucideIcons.clock,
                                    size: 14,
                                    color: AppTheme.textBody.withOpacity(0.5),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatTimeAgo(item.timestamp),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AppTheme.textBody.withOpacity(
                                            0.5,
                                          ),
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Title
                          Text(
                            item.title,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          // Description
                          Text(
                            item.description,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppTheme.textBody.withOpacity(0.8),
                                  height: 1.5,
                                ),
                          ),
                          const SizedBox(height: 16),
                          // Action Button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () {
                                  // Handle action
                                },
                                icon: Icon(
                                  LucideIcons.arrowRight,
                                  size: 16,
                                  color: AppTheme.primaryAccent,
                                ),
                                label: Text(
                                  'Learn More',
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(color: AppTheme.primaryAccent),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
