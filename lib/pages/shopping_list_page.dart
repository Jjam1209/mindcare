import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/mymindd_plan_store.dart';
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

  Future<void> _copyShare() async {
    final lines = [
      MyMinddPhrases.shoppingShare,
      if (_items.isNotEmpty) '',
      for (final item in _items) item,
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          L10n.of().t(
            'Share line copied. Paste it in your message.',
            'Ayat kongsi disalin. Tampal dalam mesej anda.',
          ),
          style: const TextStyle(fontSize: 18),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: GoalUi.cardBox(border: const Color(0xFFD7E8F0)),
                  child: const Text(
                    MyMinddPhrases.shoppingShare,
                    style: const TextStyle(
                      fontSize: 20,
                      height: 1.35,
                      fontWeight: FontWeight.w800,
                      color: GoalUi.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _copyShare,
                  icon: const Icon(Icons.ios_share_rounded, size: 26),
                  label: Text(
                    L10n.of().t('Copy Share Line', 'Salin Ayat Kongsi'),
                    style: GoalUi.button,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: GoalUi.accent,
                    minimumSize: const Size.fromHeight(60),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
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
                          hintText: L10n.of().t('Add an item', 'Tambah item'),
                          hintStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 18,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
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
                        minimumSize: const Size(88, 60),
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
                const SizedBox(height: 18),
                if (_items.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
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
                          L10n.of().t(
                            'Your list is empty',
                            'Senarai anda kosong',
                          ),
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
                  )
                else
                  ..._items.asMap().entries.map((entry) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                      decoration: GoalUi.cardBox(),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: GoalUi.brand.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${entry.key + 1}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: GoalUi.brand,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              entry.value,
                              style: const TextStyle(
                                fontSize: 19,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                color: GoalUi.ink,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () async {
                              await MyMinddPlanStore.removeShoppingItem(
                                entry.key,
                              );
                              _load();
                            },
                            icon: const Icon(Icons.delete_outline_rounded, size: 28),
                            color: const Color(0xFFC62828),
                            style: IconButton.styleFrom(
                              minimumSize: const Size(56, 56),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}
