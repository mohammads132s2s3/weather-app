import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_text.dart';

/// Floating bottom navigation: 64px tall, 26px radius, accent indicator bar.
class AriaNavBar extends StatelessWidget {
  const AriaNavBar({super.key, required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const _items = [
    (Icons.cloud_outlined, 'Weather'),
    (Icons.map_outlined, 'Maps'),
    (Icons.place_outlined, 'Locations'),
    (Icons.tune_rounded, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      height: 64,
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(26), boxShadow: p.shadow),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < _items.length; i++)
            Semantics(
              button: true,
              selected: i == index,
              label: _items[i].$2,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onChanged(i),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 64, minHeight: 44),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(_items[i].$1, size: 22, color: i == index ? p.accent : p.muted),
                    const SizedBox(height: 2),
                    Text(
                      _items[i].$2,
                      style: AppText.body(p, size: 11, weight: i == index ? FontWeight.w600 : FontWeight.w400, color: i == index ? p.accent : p.muted),
                    ),
                    const SizedBox(height: 2),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 16,
                      height: 3,
                      decoration: BoxDecoration(color: i == index ? p.accent : Colors.transparent, borderRadius: BorderRadius.circular(2)),
                    ),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
