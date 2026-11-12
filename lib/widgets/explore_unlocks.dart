import 'package:flutter/material.dart';

import '../pages/mymindd_video_page.dart';
import '../pages/storage_tips_page.dart';
import '../pages/weekly_menu_page.dart';
import '../services/mymindd_reward_service.dart';
import '../utils/l10n.dart';
import 'goal_ui.dart';

/// Coin shop for the three Explore and Plan unlocks.
/// Shown at the bottom of a food-examples page.
class ExploreUnlocks extends StatefulWidget {
  final bool showHeading;

  const ExploreUnlocks({super.key, this.showHeading = true});

  @override
  State<ExploreUnlocks> createState() => _ExploreUnlocksState();
}

class _ExploreUnlocksState extends State<ExploreUnlocks> {
  MyMinddRewards? _rewards;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final rewards = await MyMinddRewards.load();
    if (!mounted) return;
    setState(() => _rewards = rewards);
  }

  Future<void> _unlock(String id) async {
    final next = await MyMinddRewards.unlock(id);
    if (!mounted) return;
    if (next == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            L10n.of().t(
              'Track a day to earn 5 coins first.',
              'Jejak satu hari untuk dapat 5 syiling dahulu.',
            ),
            style: const TextStyle(fontSize: 18),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _rewards = next);
  }

  void _open(String id) {
    if (id == MyMinddRewards.menuPlan) {
      Navigator.pushNamed(context, WeeklyMenuPage.routeName);
      return;
    }
    if (id == MyMinddRewards.storageTips) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const StorageTipsPage()),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const MyMinddVideoPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rewards = _rewards;
    final malay = Language.code == 'ms';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showHeading) ...[
          Text(
            malay ? 'Kedai Syiling' : 'Coin Shop',
            style: GoalUi.section.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 12),
        ],
        _balanceCard(rewards, malay),
        const SizedBox(height: 18),
        Text(
          malay ? 'Buka Dengan Syiling' : 'Unlock With Coins',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: GoalUi.ink,
          ),
        ),
        const SizedBox(height: 10),
        _item(
          id: MyMinddRewards.menuPlan,
          title: malay ? 'Perancangan Menu' : 'Menu Planning',
          detail: malay
              ? 'Menu 7 hari untuk lelaki dan perempuan.'
              : 'The 7-day menu for men and women.',
          icon: Icons.calendar_month_rounded,
          color: GoalUi.brand,
        ),
        _item(
          id: MyMinddRewards.storageTips,
          title: malay ? 'Tip Simpanan Makanan' : 'Food Storage Tips',
          detail: malay
              ? 'Poster keselamatan makanan dan simpanan sayur.'
              : 'Food safety and vegetable storage posters.',
          icon: Icons.kitchen_rounded,
          color: GoalUi.accent,
        ),
        _item(
          id: MyMinddRewards.minddVideo,
          title: 'Video MY-MINDD',
          detail: malay ? 'Video Bahasa Melayu.' : 'English Video.',
          icon: Icons.play_circle_fill_rounded,
          color: const Color(0xFF1F6B5A),
        ),
      ],
    );
  }

  Widget _balanceCard(MyMinddRewards? rewards, bool malay) {
    final balance = rewards?.balance;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF0D48A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE8A3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.monetization_on_rounded,
                  color: Color(0xFFE0A100),
                  size: 34,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      balance == null ? '–' : '$balance',
                      style: const TextStyle(
                        fontSize: 34,
                        height: 1,
                        fontWeight: FontWeight.w900,
                        color: GoalUi.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      balance == null
                          ? (malay ? 'Mengira Syiling' : 'Counting Coins')
                          : (malay ? 'Syiling Tinggal' : 'Coins Left'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: GoalUi.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            malay
                ? 'Anda dapat 5 syiling untuk setiap hari anda merekod makanan di Jejak. Hari yang sama dikira sekali. Satu hari dapat 20 syiling lagi apabila skor kumpulan makanan naik berbanding hari jejak yang lepas. Setiap item berharga 5 syiling. Buah yang dituai juga memberi 5 syiling.'
                : 'You earn 5 coins for each day you record food on Track. The same day is counted once. A day earns 20 more coins when a food-group score is higher than the last day you tracked. Each item costs 5 coins. A harvested fruit also earns 5 coins.',
            style: const TextStyle(
              fontSize: 17,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: GoalUi.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _item({
    required String id,
    required String title,
    required String detail,
    required IconData icon,
    required Color color,
  }) {
    final open = _rewards?.isUnlocked(id) ?? false;
    final malay = Language.code == 'ms';
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD7E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: GoalUi.ink,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(detail, style: GoalUi.body),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _rewards == null
                  ? null
                  : () => open ? _open(id) : _unlock(id),
              style: FilledButton.styleFrom(
                backgroundColor: open ? color : GoalUi.brand,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              child: Text(
                open
                    ? (malay ? 'Buka' : 'Open')
                    : (malay ? 'Beli · 5 Syiling' : 'Buy · 5 Coins'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
