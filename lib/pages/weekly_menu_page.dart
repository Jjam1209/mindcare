import 'package:flutter/material.dart';

import '../data/mymindd_weekly_menu.dart';
import '../utils/l10n.dart';
import '../widgets/goal_ui.dart';

/// The 7-day menu from the workbook, opened after the coin unlock.
class WeeklyMenuPage extends StatefulWidget {
  static const String routeName = '/weekly-menu';

  const WeeklyMenuPage({super.key});

  @override
  State<WeeklyMenuPage> createState() => _WeeklyMenuPageState();
}

class _WeeklyMenuPageState extends State<WeeklyMenuPage> {
  bool _male = true;
  int _day = 0;

  bool get _ms => Language.code == 'ms';

  String _pick(String en, String ms) => _ms && ms.isNotEmpty ? ms : en;

  String _value(String raw) {
    final text = raw.trim();
    if (text.startsWith(':')) return text.substring(1).trim();
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final plan = _male ? MyMinddWeeklyMenus.male : MyMinddWeeklyMenus.female;
    final dayName = _pick(plan.daysEn[_day], plan.daysMs[_day]);
    return Scaffold(
      backgroundColor: GoalUi.bg,
      appBar: AppBar(
        title: Text(
          L10n.of().t('Menu Planning', 'Rancangan Menu'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
        backgroundColor: Colors.white,
        foregroundColor: GoalUi.ink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
        children: [
          Text(_pick(plan.titleEn, plan.titleMs), style: GoalUi.title),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _choice(
                  L10n.of().t('Male', 'Lelaki'),
                  _male,
                  () => setState(() => _male = true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _choice(
                  L10n.of().t('Female', 'Perempuan'),
                  !_male,
                  () => setState(() => _male = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _guideCard(plan),
          const SizedBox(height: 18),
          Text(
            L10n.of().t('Choose A Day', 'Pilih Hari'),
            style: GoalUi.section,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 58,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: plan.daysEn.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final selected = index == _day;
                return ChoiceChip(
                  label: Text(
                    _pick(plan.daysEn[index], plan.daysMs[index]),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : GoalUi.ink,
                    ),
                  ),
                  selected: selected,
                  selectedColor: GoalUi.brand,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFD5E3EA)),
                  onSelected: (_) => setState(() => _day = index),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Text(dayName, style: GoalUi.section),
          const SizedBox(height: 8),
          for (final meal in plan.meals)
            if (meal.days[_day].isNotEmpty)
              _meal(meal, meal.days[_day]),
          const SizedBox(height: 8),
          Text(
            L10n.of().t('MY-MINDD For The Week', 'MY-MINDD Untuk Seminggu'),
            style: GoalUi.section,
          ),
          const SizedBox(height: 8),
          for (final row in plan.scores) _score(plan, row),
          for (var i = 0; i < plan.notes.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${_pick(plan.notes[i].en, plan.notes[i].ms)}: ${_pick(plan.noteValues[i].en, plan.noteValues[i].ms)}',
                style: GoalUi.bodyStrong,
              ),
            ),
        ],
      ),
    );
  }

  Widget _choice(String label, bool selected, VoidCallback onTap) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: selected ? GoalUi.brand : Colors.white,
        foregroundColor: selected ? Colors.white : GoalUi.ink,
        minimumSize: const Size.fromHeight(56),
        side: const BorderSide(color: GoalUi.brand, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(label, style: GoalUi.button),
    );
  }

  Widget _guideCard(WeeklyMenuPlan plan) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: GoalUi.cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            L10n.of().t('Daily Guide', 'Panduan Harian'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: GoalUi.ink,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < plan.requirements.length; i++)
            _infoRow(
              _pick(plan.requirements[i].en, plan.requirements[i].ms),
              _value(
                _pick(
                  plan.requirementValues[i].en,
                  plan.requirementValues[i].ms,
                ),
              ),
              boxed: false,
            ),
          const Divider(height: 18, color: Color(0xFFE4EEF2)),
          Text(
            L10n.of().t('Recommended Servings', 'Hidangan Disarankan'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: GoalUi.brand,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < plan.targets.length; i++)
            _infoRow(
              _pick(plan.targets[i].en, plan.targets[i].ms),
              _value(
                _pick(plan.targetValues[i].en, plan.targetValues[i].ms),
              ),
              boxed: false,
            ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool boxed = true}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.symmetric(
        horizontal: boxed ? 14 : 0,
        vertical: boxed ? 12 : 6,
      ),
      decoration: boxed ? GoalUi.cardBox() : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: GoalUi.bodyStrong)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: GoalUi.brand,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _mealIcon(String label) {
    final text = label.toLowerCase();
    if (text.contains('breakfast') || text.contains('sarapan')) {
      return Icons.free_breakfast_rounded;
    }
    if (text.contains('lunch') || text.contains('tengah')) {
      return Icons.lunch_dining_rounded;
    }
    if (text.contains('dinner') || text.contains('malam')) {
      return Icons.dinner_dining_rounded;
    }
    return Icons.local_cafe_rounded;
  }

  Widget _meal(MenuMeal meal, List<MenuLine> lines) {
    final label = _pick(meal.labelEn, meal.labelMs);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      decoration: GoalUi.cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_mealIcon(label), color: GoalUi.brand, size: 28),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: GoalUi.brand,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final line in lines) _line(line),
        ],
      ),
    );
  }

  Widget _line(MenuLine line) {
    final name = _pick(line.nameEn, line.nameMs);
    final portion = _pick(line.portionEn, line.portionMs);
    final code = _pick(line.codeEn, line.codeMs);
    final titleOnly = portion.isEmpty && code.isEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: titleOnly
          ? Text(
              name,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: GoalUi.ink,
                height: 1.3,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: GoalUi.bodyStrong),
                if (portion.isNotEmpty || code.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      [portion, code].where((part) => part.isNotEmpty).join(' · '),
                      style: GoalUi.body,
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _score(WeeklyMenuPlan plan, MenuScoreRow row) {
    final days = _ms && row.daysMs.any((value) => value.isNotEmpty)
        ? row.daysMs
        : row.daysEn;
    final names = _ms ? plan.daysMs : plan.daysEn;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: GoalUi.cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_pick(row.nameEn, row.nameMs), style: GoalUi.bodyStrong),
          const SizedBox(height: 4),
          Text(
            '${L10n.of().t('Target', 'Sasaran')} ${_pick(row.targetEn, row.targetMs)}',
            style: GoalUi.body,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < days.length; i++)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: GoalUi.brand.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${names[i]} ${days[i].isEmpty ? '–' : days[i]}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: GoalUi.ink,
                    ),
                  ),
                ),
            ],
          ),
          if (row.scoreEn.isNotEmpty || row.scoreMs.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '${_pick(plan.scoreLabelEn, plan.scoreLabelMs)} ${_pick(row.scoreEn, row.scoreMs)}',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: GoalUi.accent,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
