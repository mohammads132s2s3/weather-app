import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_text.dart';
import 'bento_card.dart';

/// Small detail tile: icon + label, 24px value, 12px caption.
class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.icon, required this.label, required this.value, required this.caption});

  final IconData icon;
  final String label, value, caption;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            Icon(icon, size: 16, color: p.muted),
            const SizedBox(width: 6),
            Flexible(child: Text(label, style: AppText.label(p), overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 8),
          Text(value, style: AppText.value(p), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(caption, style: AppText.label(p)),
        ],
      ),
    );
  }
}
