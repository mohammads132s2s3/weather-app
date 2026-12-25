import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_text.dart';
import 'aria_controls.dart';
import 'bento_card.dart';

/// Pulsing placeholder bar used by loading states.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.width, required this.height});

  final double? width;
  final double height;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: .4).animate(_c),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(color: context.pal.line, borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

/// Loading placeholder shaped like the dashboard hero + detail tiles.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading weather',
      child: Column(children: [
        const BentoCard(
          padding: EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Skeleton(width: 120, height: 20),
            SizedBox(height: 14),
            Skeleton(width: 150, height: 64),
            SizedBox(height: 14),
            Skeleton(width: 200, height: 16),
          ]),
        ),
        const SizedBox(height: 10),
        const BentoCard(child: Skeleton(height: 70)),
        const SizedBox(height: 10),
        Row(children: const [
          Expanded(child: BentoCard(child: Skeleton(height: 60))),
          SizedBox(width: 10),
          Expanded(child: BentoCard(child: Skeleton(height: 60))),
        ]),
      ]),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.icon, required this.iconColor, required this.title, required this.message, this.actionLabel, this.onAction});

  final IconData icon;
  final Color iconColor;
  final String title, message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return BentoCard(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 32, color: iconColor),
        const SizedBox(height: 8),
        Text(title, textAlign: TextAlign.center, style: AppText.body(p, size: 17, weight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(message, textAlign: TextAlign.center, style: AppText.label(p)),
        if (actionLabel != null) ...[
          const SizedBox(height: 14),
          AriaButton(label: actionLabel!, onPressed: onAction),
        ],
      ]),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({super.key, required this.icon, required this.title, required this.message, this.actionLabel, this.onAction});

  final IconData icon;
  final String title, message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _MessageCard(
        icon: icon,
        iconColor: context.pal.accent,
        title: title,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
      );
}

class ErrorStateCard extends StatelessWidget {
  const ErrorStateCard({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => _MessageCard(
        icon: Icons.cloud_off_outlined,
        iconColor: context.pal.accent2,
        title: 'Can’t load the forecast',
        message: message,
        actionLabel: 'Try again',
        onAction: onRetry,
      );
}
