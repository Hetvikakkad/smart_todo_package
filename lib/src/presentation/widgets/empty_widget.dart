import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/todo_theme_data.dart';

/// Animated empty state when no tasks are available.
class EmptyWidget extends StatefulWidget {
  const EmptyWidget({
    super.key,
    this.title = 'Nothing here yet',
    this.subtitle = 'Create your first task and start flowing',
    this.icon = Icons.auto_awesome_rounded,
    this.theme,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final TodoThemeData? theme;

  @override
  State<EmptyWidget> createState() => _EmptyWidgetState();
}

class _EmptyWidgetState extends State<EmptyWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scale = Tween<double>(begin: 0.6, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = widget.theme?.primaryColor ?? AppPalette.primary;

    return FadeTransition(
      opacity: _fade,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scale,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        primary.withValues(alpha: 0.25),
                        AppPalette.accent.withValues(alpha: 0.12),
                      ],
                    ),
                    border: Border.all(color: primary.withValues(alpha: 0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: primary.withValues(alpha: 0.2),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: Icon(widget.icon, size: 48, color: primary),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                widget.title,
                style: widget.theme?.titleTextStyle ??
                    const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      color: AppPalette.textPrimary,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                widget.subtitle,
                style: widget.theme?.subtitleTextStyle ??
                    const TextStyle(
                      color: AppPalette.textSecondary,
                      height: 1.5,
                      fontSize: 14,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
