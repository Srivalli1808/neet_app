import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';

class ExamCountdown extends StatelessWidget {
  final String name;
  final DateTime examDate;
  final Color color;
  final int totalDays;

  const ExamCountdown({
    super.key,
    required this.name,
    required this.examDate,
    required this.color,
    required this.totalDays,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(examDate.year, examDate.month, examDate.day);
    final remainingDays = targetDate.difference(today).inDays;
    
    // Calculate percentage of preparation window passed
    // If remainingDays <= 0, exam has arrived or passed
    final daysLeft = remainingDays < 0 ? 0 : remainingDays;
    final percentageLeft = (daysLeft / totalDays).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppTheme.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF2E303F),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          // Radial Progress Indicator
          SizedBox(
            width: 54,
            height: 54,
            child: Stack(
              children: [
                Center(
                  child: CustomPaint(
                    size: const Size(54, 54),
                    painter: RadialProgressPainter(
                      percentage: percentageLeft,
                      progressColor: color,
                      backgroundColor: Colors.white.withOpacity(0.06),
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$daysLeft',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      const Text(
                        'DAYS',
                        style: TextStyle(
                          fontSize: 7,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.silverGray,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Exam Information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(examDate),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.silverGray,
                  ),
                ),
              ],
            ),
          ),
          // Chevron/Action indicator
          Icon(
            Icons.chevron_right_rounded,
            color: color.withOpacity(0.8),
            size: 20,
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return "${date.day} ${months[date.month - 1]}, ${date.year}";
  }
}

class RadialProgressPainter extends CustomPainter {
  final double percentage;
  final Color progressColor;
  final Color backgroundColor;

  RadialProgressPainter({
    required this.percentage,
    required this.progressColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke;

    final Paint progressPaint = Paint()
      ..color = progressColor
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width / 2, size.height / 2) - 2;

    // Draw background circle
    canvas.drawCircle(center, radius, backgroundPaint);

    // Draw active arc
    double angle = 2 * math.pi * percentage;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Start at the top (12 o'clock)
      angle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant RadialProgressPainter oldDelegate) {
    return oldDelegate.percentage != percentage ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
