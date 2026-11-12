import 'package:flutter/material.dart';

import '../data/mymindd_example_photos.dart';
import '../data/mymindd_recipe_photos.dart';
import '../data/mymindd_sheet_recipe_text.dart';
import '../data/mymindd_sheet_recipes.dart';
import '../services/mymindd_plan_store.dart';
import '../utils/l10n.dart';
import '../widgets/goal_ui.dart';
import 'recipe_detail_page.dart';

class SavedRecipesPage extends StatefulWidget {
  static const String routeName = '/saved-recipes';

  const SavedRecipesPage({super.key});

  @override
  State<SavedRecipesPage> createState() => _SavedRecipesPageState();
}

class _SavedRecipesPageState extends State<SavedRecipesPage> {
  List<SheetRecipe> _items = [];
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final keys = await MyMinddPlanStore.savedKeys();
    final items = <SheetRecipe>[];
    for (final key in keys) {
      final split = key.split('::');
      if (split.length < 2 || split.first != 'sheet') continue;
      final recipe = MyMinddSheetRecipes.byId(split.sublist(1).join('::'));
      if (recipe != null) items.add(recipe);
    }
    if (!mounted) return;
    setState(() {
      _items = items;
      _ready = true;
    });
  }

  Future<void> _remove(SheetRecipe item) async {
    await MyMinddPlanStore.toggleSaved('sheet', item.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GoalUi.bg,
      appBar: AppBar(
        title: Text(
          L10n.of().t('Saved recipes', 'Resepi disimpan'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 23),
        ),
        backgroundColor: Colors.white,
        foregroundColor: GoalUi.ink,
        elevation: 0,
      ),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
                      decoration: GoalUi.cardBox(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFEEF1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              size: 40,
                              color: Color(0xFFE2556A),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            L10n.of().t(
                              'No saved recipes yet',
                              'Belum ada resepi disimpan',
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
                              'Open a recipe and tap the heart.',
                              'Buka resepi dan tekan hati.',
                            ),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              height: 1.35,
                              fontWeight: FontWeight.w600,
                              color: GoalUi.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
                  itemCount: _items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    final hero = MyMinddRecipePhotos.of(item.id)?.hero ??
                        MyMinddExamplePhotos.forRecipe(item.id);
                    return Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () async {
                          await Navigator.pushNamed(
                            context,
                            RecipeDetailPage.routeName,
                            arguments: {'id': item.id},
                          );
                          _load();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: hero == null
                                    ? Container(
                                        width: 96,
                                        height: 96,
                                        color: const Color(0xFFE8F4FA),
                                        child: const Icon(
                                          Icons.restaurant_rounded,
                                          color: GoalUi.brand,
                                          size: 36,
                                        ),
                                      )
                                    : Image.asset(
                                        hero,
                                        width: 96,
                                        height: 96,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stack) =>
                                            Container(
                                          width: 96,
                                          height: 96,
                                          color: const Color(0xFFE8F4FA),
                                          child: const Icon(
                                            Icons.restaurant_rounded,
                                            color: GoalUi.brand,
                                            size: 36,
                                          ),
                                        ),
                                      ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        height: 1.25,
                                        fontWeight: FontWeight.w800,
                                        color: GoalUi.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.mealLabel,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: GoalUi.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => _remove(item),
                                icon: Icon(
                                  Icons.favorite_rounded,
                                  color: Colors.red.shade600,
                                  size: 32,
                                ),
                                style: IconButton.styleFrom(
                                  minimumSize: const Size(56, 56),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
