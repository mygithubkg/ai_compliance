import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../widgets/scan_result_card.dart';

class DeepfakeScreen extends StatefulWidget {
  const DeepfakeScreen({Key? key}) : super(key: key);

  @override
  State<DeepfakeScreen> createState() => _DeepfakeScreenState();
}

class _DeepfakeScreenState extends State<DeepfakeScreen>
    with SingleTickerProviderStateMixin {
  String selectedFileType = 'Video'; // Default selection
  bool _showResults = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    // Setup breathing/pulsing animation
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.3, end: 0.8).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: _showResults ? _buildResultsView() : _buildUploadView(),
        ),
      ),
    );
  }

  Widget _buildUploadView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Text(
          'Media Verification',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Upload Audio, Video, or Images for Deepfake analysis',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
        ),
        const SizedBox(height: 24),

        // File Type Selector
        _buildFileTypeSelector(),

        const SizedBox(height: 24),

        // Drop Zone (Centerpiece)
        Expanded(child: _buildDropZone()),

        const SizedBox(height: 24),

        // Action Button
        _buildActionButton(),
      ],
    );
  }

  Widget _buildResultsView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Scan Results',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () {
                setState(() {
                  _showResults = false;
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Results Card
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const ScanResultCard(score: 98.5, isFake: false),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _showResults = false;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.surface,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'SCAN ANOTHER FILE',
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFileTypeSelector() {
    return Row(
      children: ['Audio', 'Video', 'Image'].map((type) {
        final isSelected = selectedFileType == type;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedFileType = type;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.secondary.withOpacity(0.2)
                      : AppTheme.surface.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppTheme.secondary : AppTheme.surface,
                    width: 2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppTheme.secondary.withOpacity(0.5),
                            blurRadius: 12,
                            spreadRadius: 0,
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    type,
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: isSelected ? AppTheme.secondary : Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDropZone() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Center(
          child: CustomPaint(
            painter: DottedBorderPainter(
              color: AppTheme.primaryAccent.withOpacity(_pulseAnimation.value),
              strokeWidth: 3,
              dashPattern: [12, 8],
              borderRadius: 24,
            ),
            child: Container(
              margin: const EdgeInsets.all(40),
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 300),
              decoration: BoxDecoration(
                color: AppTheme.primaryAccent.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 80,
                    color: AppTheme.primaryAccent.withOpacity(0.8),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Drag & drop or click to upload',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textBody,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Supported: ${_getSupportedFormats()}',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          // Show the results view
          setState(() {
            _showResults = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Analyzing $selectedFileType...'),
              backgroundColor: AppTheme.primaryAccent.withOpacity(0.9),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        },
        style:
            ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryAccent,
              foregroundColor: Colors.black,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              shadowColor: AppTheme.primaryAccent.withOpacity(0.6),
            ).copyWith(
              elevation: MaterialStateProperty.all(8),
              shadowColor: MaterialStateProperty.all(
                AppTheme.primaryAccent.withOpacity(0.6),
              ),
            ),
        child: Text(
          'INITIATE DEEP SCAN',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  String _getSupportedFormats() {
    switch (selectedFileType) {
      case 'Audio':
        return 'MP3, WAV, AAC, FLAC';
      case 'Video':
        return 'MP4, AVI, MOV, MKV';
      case 'Image':
        return 'JPG, PNG, WEBP, GIF';
      default:
        return 'Multiple formats';
    }
  }
}

// Custom painter for dotted border
class DottedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final List<double> dashPattern;
  final double borderRadius;

  DottedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashPattern,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(borderRadius),
        ),
      );

    _drawDashedPath(canvas, path, paint);
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    final dashWidth = dashPattern[0];
    final dashSpace = dashPattern[1];
    var distance = 0.0;

    for (final metric in path.computeMetrics()) {
      while (distance < metric.length) {
        final start = metric.getTangentForOffset(distance);
        final end = metric.getTangentForOffset(distance + dashWidth);
        if (start != null && end != null) {
          canvas.drawLine(start.position, end.position, paint);
        }
        distance += dashWidth + dashSpace;
      }
      distance = 0.0;
    }
  }

  @override
  bool shouldRepaint(DottedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.borderRadius != borderRadius;
  }
}
