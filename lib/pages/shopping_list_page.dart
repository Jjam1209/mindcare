import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/mymindd_plan_store.dart';
import '../services/mymindd_share.dart';
import '../utils/l10n.dart';
import '../widgets/goal_ui.dart';

class ShoppingListPage extends StatefulWidget {
  static const String routeName = '/shopping-list';

  const ShoppingListPage({super.key});

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  final TextEditingController _item = TextEditingController();
  List<String> _items = [];
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _item.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final items = await MyMinddPlanStore.shoppingItems();
    if (!mounted) return;
    setState(() {
      _items = items;
      _ready = true;
    });
  }

  Future<void> _add() async {
    await MyMinddPlanStore.addShoppingItem(_item.text);
    _item.clear();
    await _load();
  }

  Future<void> _removeIndexes(List<int> indexes) async {
    final sorted = [...indexes]..sort((a, b) => b.compareTo(a));
    for (final index in sorted) {
      await MyMinddPlanStore.removeShoppingItem(index);
    }
    await _load();
  }

  List<ShoppingGroup> _groups() {
    return groupShoppingItems(
      _items,
      extraHeading: L10n.of().t('Added by you', 'Ditambah sendiri'),
    );
  }

  String _message(List<ShoppingGroup> groups) => shoppingShareText(groups);

  Future<void> _share(List<ShoppingGroup> groups) async {
    final opened = await openMinddShare(
      _message(groups),
      subject: L10n.of().t('Shopping list', 'Senarai beli-belah'),
      title: L10n.of().t('Share shopping list', 'Kongsi senarai beli-belah'),
    );
    if (opened || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          L10n.of().t(
            'Could not open sharing. Use Copy instead.',
            'Perkongsian tidak dapat dibuka. Guna Salin.',
          ),
          style: const TextStyle(fontSize: 18),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _copy(List<ShoppingGroup> groups) async {
    await Clipboard.setData(ClipboardData(text: _message(groups)));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          L10n.of().t(
            'Message copied. Paste it where you want to send it.',
            'Mesej disalin. Tampal di tempat anda mahu hantar.',
          ),
          style: const TextStyle(fontSize: 18),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = _ready ? _groups() : const <ShoppingGroup>[];
    final foodCount = groups.fold<int>(0, (total, group) => total + group.lines.length);
    return Scaffold(
      backgroundColor: GoalUi.bg,
      appBar: AppBar(
        title: Text(
          L10n.of().t('Shopping List', 'Senarai Beli-Belah'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 23),
        ),
        backgroundColor: Colors.white,
        foregroundColor: GoalUi.ink,
        elevation: 0,
      ),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
              children: [
                _shareCard(groups),
                const SizedBox(height: 16),
                _addCard(),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        L10n.of().t('Foods to buy', 'Makanan untuk dibeli'),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: GoalUi.ink,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5F3FB),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$foodCount',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: GoalUi.brand,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (groups.isEmpty)
                  _emptyCard()
                else
                  for (final group in groups) ...[
                    _groupCard(group),
                    const SizedBox(height: 14),
                  ],
              ],
            ),
    );
  }

  Widget _shareCard(List<ShoppingGroup> groups) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      decoration: GoalUi.cardBox(border: const Color(0xFFD7E8F0)),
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
                  color: GoalUi.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.ios_share_rounded,
                  color: GoalUi.accent,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  L10n.of().t('Send to your family', 'Hantar kepada keluarga'),
                  style: const TextStyle(
                    fontSize: 22,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: GoalUi.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            MyMinddPhrases.shoppingShare,
            style: TextStyle(
              fontSize: 20,
              height: 1.35,
              fontWeight: FontWeight.w800,
              color: GoalUi.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            L10n.of().t(
              'Your family also gets every food on this list, grouped by recipe.',
              'Keluarga anda juga menerima setiap makanan dalam senarai ini, dikumpul mengikut resepi.',
            ),
            style: GoalUi.body,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _share(groups),
              icon: const Icon(Icons.ios_share_rounded, size: 26),
              label: Text(
                L10n.of().t('Share shopping list', 'Kongsi senarai beli-belah'),
                style: GoalUi.button,
              ),
              style: FilledButton.styleFrom(
                backgroundColor: GoalUi.accent,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(64),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => _copy(groups),
              icon: const Icon(Icons.copy_rounded, size: 22),
              label: Text(
                L10n.of().t('Copy', 'Salin'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              style: TextButton.styleFrom(
                foregroundColor: GoalUi.brand,
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _addCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: GoalUi.cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            L10n.of().t('Add a food', 'Tambah makanan'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: GoalUi.ink,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _item,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: GoalUi.ink,
                  ),
                  decoration: InputDecoration(
                    hintText: L10n.of().t('Type a food', 'Taip makanan'),
                    hintStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF7FBFC),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFD7E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFD7E8F0)),
                    ),
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: _add,
                style: FilledButton.styleFrom(
                  backgroundColor: GoalUi.brand,
                  minimumSize: const Size(96, 64),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  L10n.of().t('Add', 'Tambah'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
      decoration: GoalUi.cardBox(),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: GoalUi.brand.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 40,
              color: GoalUi.brand,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            L10n.of().t('Your list is empty', 'Senarai anda kosong'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: GoalUi.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            L10n.of().t(
              'Add a food here, or add ingredients from a recipe.',
              'Tambah makanan di sini, atau tambah bahan dari resepi.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: GoalUi.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupCard(ShoppingGroup group) {
    final isRecipe = group.titleIndex != null;
    return Container(
      width: double.infinity,
      decoration: GoalUi.cardBox(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            color: isRecipe ? const Color(0xFFE5F3FB) : const Color(0xFFEFF9F6),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Icon(
                  isRecipe ? Icons.restaurant_rounded : Icons.edit_note_rounded,
                  color: isRecipe ? GoalUi.brand : GoalUi.accent,
                  size: 28,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    group.heading,
                    style: const TextStyle(
                      fontSize: 20,
                      height: 1.3,
                      fontWeight: FontWeight.w800,
                      color: GoalUi.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (group.lines.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                L10n.of().t(
                  'No foods left under this recipe.',
                  'Tiada makanan lagi di bawah resepi ini.',
                ),
                style: GoalUi.body,
              ),
            )
          else
            for (var i = 0; i < group.lines.length; i++)
              _foodRow(group.lines[i], i + 1, i == group.lines.length - 1),
          if (isRecipe)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
              child: TextButton.icon(
                onPressed: () {
                  _removeIndexes([
                    group.titleIndex!,
                    for (final line in group.lines) line.index,
                  ]);
                },
                icon: const Icon(Icons.delete_outline_rounded, size: 22),
                label: Text(
                  L10n.of().t('Remove this recipe', 'Buang resepi ini'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFC62828),
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _foodRow(ShoppingLine line, int number, bool last) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(
                bottom: BorderSide(color: Color(0xFFE6EEF2)),
              ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: GoalUi.brand.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: GoalUi.brand,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: GoalUi.ink,
                  ),
                ),
                if (line.detail.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(line.detail, style: GoalUi.body),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _removeIndexes([line.index]),
            icon: const Icon(Icons.delete_outline_rounded, size: 28),
            color: const Color(0xFFC62828),
            style: IconButton.styleFrom(
              minimumSize: const Size(56, 56),
            ),
          ),
        ],
      ),
    );
  }
}
