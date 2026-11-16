import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mymindd_food_groups.dart';
import '../services/mymindd_notification_service.dart';
import '../utils/l10n.dart';
import '../utils/test_state.dart';
import '../widgets/food_group_icon.dart';
import '../widgets/main_bottom_nav.dart';

/// Daily intake for every MY-MINDD food group.
/// The slider stops are the ones in the feature note: 0, 1, 2, 3.
/// This page records servings. It does not turn them into a MY-MINDD score.
class TrackPage extends StatefulWidget {
  static const String routeName = '/track';

  const TrackPage({super.key});

  @override
  State<TrackPage> createState() => _TrackPageState();
}

class _TrackPageState extends State<TrackPage> {
  static const Color _brand = Color(0xFF3085B0);
  static const Color _accent = Color(0xFF3AA48F);
  static const Color _ink = Color(0xFF14384F);

  final Map<String, int> _servings = {
    for (final group in MyMinddFoodGroup.all) group.id: 0,
  };
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String get _storageKey {
    final ic = ProgressState.icNumber ?? 'device';
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return 'mymindd_track_${ic}_${now.year}-$month-$day';
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        for (final group in MyMinddFoodGroup.all) {
          final value = decoded[group.id];
          if (value is num) {
            _servings[group.id] = value.round().clamp(0, 3);
          }
        }
      }
    }
    if (!mounted) return;
    setState(() => _ready = true);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_servings));
    await MyMinddNotificationService.onFoodTracked();
  }

  void _setServing(String id, double value) {
    setState(() => _servings[id] = value.round().clamp(0, 3));
    _save();
  }

  void _showGuide(MyMinddFoodGroup group) {
    final examples = [...group.examples, ...group.additionalExamples];
    final period = group.period == FoodPeriod.daily
        ? L10n.of().t('Every day', 'Setiap hari')
        : L10n.of().t('Every week', 'Setiap minggu');
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.88,
              maxWidth: 520,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Row(
                    children: [
                      FoodGroupIcon(group: group, size: 72),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.name,
                              style: const TextStyle(
                                fontSize: 26,
                                height: 1.15,
                                fontWeight: FontWeight.w800,
                                color: _ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              period,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF5A6F7C),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    shrinkWrap: true,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F4FA),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              L10n.of().t(
                                'Serving size guide',
                                'Panduan saiz hidangan',
                              ),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: _brand,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              group.servingGuide,
                              style: const TextStyle(
                                fontSize: 20,
                                height: 1.35,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (examples.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text(
                          L10n.of().t('Examples', 'Contoh'),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...examples.map(
                          (example) => Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7FAFC),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE6EEF2)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  example.name,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    height: 1.25,
                                    fontWeight: FontWeight.w800,
                                    color: _ink,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE7F6F2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    example.serving,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      height: 1.3,
                                      fontWeight: FontWeight.w700,
                                      color: _accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: FilledButton.styleFrom(
                        backgroundColor: _brand,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        L10n.of().close,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FA),
      appBar: AppBar(
        title: const Text(
          'Track',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 23),
        ),
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text(
                L10n.of().t('Today', 'Hari ini'),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                L10n.of().t(
                  'Tap 0, 1, 2, or 3 for every food group. The same day is saved once.',
                  'Tekan 0, 1, 2, atau 3 untuk setiap kumpulan makanan. Hari yang sama disimpan sekali.',
                ),
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 14),
              if (!_ready)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                _sectionLabel(L10n.of().t('Eat more', 'Makan lebih')),
                ...MyMinddFoodGroup.all
                    .where((group) => group.goalType == FoodGoalType.eatMore)
                    .map(_groupCard),
                const SizedBox(height: 8),
                _sectionLabel(L10n.of().t('Eat less', 'Makan kurang')),
                ...MyMinddFoodGroup.all
                    .where((group) => group.goalType == FoodGoalType.limit)
                    .map(_groupCard),
              ],
            ],
            ),
          ),
          const MainBottomNav(currentIndex: 2),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: _ink,
        ),
      ),
    );
  }

  Widget _groupCard(MyMinddFoodGroup group) {
    final value = (_servings[group.id] ?? 0).toDouble();
    final unit = group.period == FoodPeriod.daily
        ? L10n.of().t('servings a day', 'hidangan sehari')
        : L10n.of().t('servings a week', 'hidangan seminggu');
    final selected = value.round();
    final eatMore = group.goalType == FoodGoalType.eatMore;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: eatMore ? const Color(0xFFD7EBE4) : const Color(0xFFF3D5D5),
        ),
        boxShadow: [
          BoxShadow(
            color: (eatMore ? _accent : const Color(0xFFC62828))
                .withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FoodGroupIcon(group: group, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: const TextStyle(
                        fontSize: 20,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$selected $unit',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: group.goalType == FoodGoalType.eatMore
                            ? _accent
                            : const Color(0xFFC62828),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _showGuide(group),
                icon: const Icon(Icons.menu_book_rounded, size: 30),
                color: _brand,
                style: IconButton.styleFrom(
                  minimumSize: const Size(56, 56),
                  backgroundColor: const Color(0xFFE8F4FA),
                ),
                tooltip: L10n.of().t('Serving size guide', 'Panduan saiz hidangan'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var stop = 0; stop <= 3; stop++) ...[
                if (stop > 0) const SizedBox(width: 8),
                Expanded(
                  child: _stopButton(
                    stop: stop,
                    selected: selected == stop,
                    onTap: () => _setServing(group.id, stop.toDouble()),
                  ),
                ),
              ],
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 10,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
            ),
            child: Slider(
              value: value,
              min: 0,
              max: 3,
              divisions: 3,
              activeColor: _brand,
              label: value.round().toString(),
              onChanged: (next) => _setServing(group.id, next),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stopButton({
    required int stop,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? _brand : const Color(0xFFF3F7FA),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 64,
          child: Center(
            child: Text(
              '$stop',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : _ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
