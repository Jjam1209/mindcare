import 'package:flutter/material.dart';

import '../utils/l10n.dart';
import '../widgets/explore_unlocks.dart';
import '../widgets/goal_ui.dart';

/// The coin shop opened from the Home top bar.
class CoinShopPage extends StatelessWidget {
  static const String routeName = '/coin-shop';

  const CoinShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GoalUi.bg,
      appBar: AppBar(
        title: Text(
          L10n.of().t('Coin Shop', 'Kedai Syiling'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
        backgroundColor: Colors.white,
        foregroundColor: GoalUi.ink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: const [
          ExploreUnlocks(showHeading: false),
        ],
      ),
    );
  }
}
