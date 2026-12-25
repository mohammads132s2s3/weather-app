
import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_text.dart';
import 'bento_card.dart';

/// 44px-high button. Filled (accent) by default; pass colours for chip/text variants.
class AriaButton extends StatelessWidget {
  const AriaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
    this.background,
    this.foreground,
    this.shadow = false,
    this.weight = FontWeight.w600,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final Color? background, foreground;
  final bool shadow;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final bg = background ?? (filled ? p.accent : Colors.transparent);
    final fg = foreground ?? (filled ? p.onAccent : p.accent);
    final radius = BorderRadius.circular(14);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadow ? p.shadow : null,
      ),
      child: Material(
        color: bg,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: AppText.body(p, weight: weight, color: fg),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 46x28 toggle matching the design's switch.
class AriaSwitch extends StatelessWidget {
  const AriaSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;

    return Semantics(
      label: label,
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 46,
          height: 28,
          decoration: BoxDecoration(
            color: value ? p.accent : p.line,
            borderRadius: BorderRadius.circular(14),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 200),
            alignment: value
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented control (e.g. °F | °C).
class AriaSegmented<T> extends StatelessWidget {
  const AriaSegmented({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.line,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < values.length; i++)
            Semantics(
              button: true,
              selected: values[i] == selected,
              child: GestureDetector(
                onTap: () => onChanged(values[i]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: values[i] == selected
                        ? p.card
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    labels[i],
                    style: AppText.body(
                      p,
                      weight: values[i] == selected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: values[i] == selected
                          ? p.text
                          : p.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Titled group of rows on a single card, with hairline dividers.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    super.key,
    required this.title,
    required this.rows,
  });

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 6),
          child: Text(
            title,
            style: AppText.label(p),
          ),
        ),
        BentoCard(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++)
                Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  alignment: Alignment.centerLeft,
                  decoration: i < rows.length - 1
                      ? BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: p.line),
                          ),
                        )
                      : null,
                  child: rows[i],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.label,
    this.trailing,
  });

  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: AppText.body(context.pal),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
