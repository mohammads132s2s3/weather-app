import 'package:flutter/material.dart';

/// Scrollable, safe-area-aware page body: 16px gutters, room for the floating
/// nav bar, centred with a max width so tablets stay tidy.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.onRefresh, this.bottomSpace = 110});

  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final double bottomSpace;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).padding.bottom;
    Widget scroll = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottomSpace + inset),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ),
    );
    if (onRefresh != null) scroll = RefreshIndicator(onRefresh: onRefresh!, child: scroll);
    return SafeArea(bottom: false, child: scroll);
  }
}
