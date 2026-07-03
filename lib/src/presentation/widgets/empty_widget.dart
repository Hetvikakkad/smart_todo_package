import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/todo_theme_data.dart';

/// Animated empty state when no tasks are available.
class EmptyWidget extends StatefulWidget {
  const EmptyWidget({
    super.key,
    this.title = 'No tasks yet',
    this.subtitle = 'Tap + to add your first task',
    this.icon = Icons.task_alt_rounded,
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
    final primary =
        widget.theme?.primaryColor ?? AppPalette.primary;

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
                        primary.withValues(alpha: 0.15),
                        AppPalette.accent.withValues(alpha: 0.08),
                      ],
                    ),
                  ),
                  child: Icon(
                    widget.icon,
                    size: 56,
                    color: primary.withValues(alpha: 0.7),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                widget.title,
                style: widget.theme?.titleTextStyle ??
                    Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppPalette.textPrimary,
                        ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                widget.subtitle,
                style: widget.theme?.subtitleTextStyle ??
                    Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppPalette.textSecondary,
                          height: 1.5,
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
