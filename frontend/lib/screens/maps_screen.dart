import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_text.dart';
import '../widgets/page_body.dart';
import '../widgets/state_views.dart';

/// The design includes a Maps tab but no map screen, and the backend exposes
/// no radar or map data, so this shows an honest empty state.
class MapsScreen extends StatelessWidget {
  const MapsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return PageBody(children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 14, top: 4),
        child: Text('Maps', style: AppText.title(p)),
      ),
      const EmptyStateCard(
        icon: Icons.map_outlined,
        title: 'Weather maps unavailable',
        message: 'Radar and map layers need a data source that your backend does not provide yet.',
      ),
    ]);
  }
}
