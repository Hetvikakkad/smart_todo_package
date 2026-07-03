import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/todo_theme_data.dart';

/// Animated loading indicator with pulsing rings.
class LoadingWidget extends StatefulWidget {
  const LoadingWidget({
    super.key,
    this.message,
    this.theme,
  });

  final String? message;
  final TodoThemeData? theme;

  @override
  State<LoadingWidget> createState() => _LoadingWidgetState();
}

class _LoadingWidgetState extends State<LoadingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary =
        widget.theme?.primaryColor ?? AppPalette.primary;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _PulsePainter(
                    progress: _controller.value,
                    color: primary,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Text(
            widget.message ?? 'Loading tasks...',
            style: widget.theme?.subtitleTextStyle ??
                Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppPalette.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
          ),
        ],
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  _PulsePainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width * 0.18;

    final corePaint = Paint()..color = color;
    canvas.drawCircle(center, baseRadius, corePaint);

    for (var i = 0; i < 3; i++) {
      final t = (progress + i * 0.33) % 1.0;
      final radius = baseRadius + t * size.width * 0.35;
      final opacity = (1 - t).clamp(0.0, 1.0);
      final ringPaint = Paint()
        ..color = color.withValues(alpha: opacity * 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawCircle(center, radius, ringPaint);
    }
  }

  @override
  bool shouldRepaint(_PulsePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
