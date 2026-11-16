import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mymindd_example_photos.dart';
import '../data/mymindd_recipe_photos.dart';
import '../data/mymindd_sheet_recipe_text.dart';
import '../data/mymindd_sheet_recipes.dart';
import '../services/mymindd_plan_store.dart';
import '../services/mymindd_share.dart';
import '../utils/l10n.dart';
import '../widgets/fill_later_box.dart';
import '../widgets/goal_ui.dart';
import 'shopping_list_page.dart';

class RecipeDetailPage extends StatefulWidget {
  static const String routeName = '/recipe-detail';

  const RecipeDetailPage({super.key});

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  bool _saved = false;
  bool _ready = false;

  SheetRecipe? get _recipe {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args['id'] is String) {
      return MyMinddSheetRecipes.byId(args['id'] as String);
    }
    return null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    _load();
  }

  Future<void> _load() async {
    final recipe = _recipe;
    if (recipe == null) return;
    final saved = await MyMinddPlanStore.isSaved('sheet', recipe.id);
    if (!mounted) return;
    setState(() => _saved = saved);
  }

  Future<void> _toggleSaved(SheetRecipe recipe) async {
    final saved = await MyMinddPlanStore.toggleSaved('sheet', recipe.id);
    if (!mounted) return;
    setState(() => _saved = saved);
  }

  Future<void> _addToList(SheetRecipe recipe) async {
    await MyMinddPlanStore.addShoppingItem(recipe.title);
    for (final line in recipe.ingredients) {
      final name = line.title.trim();
      if (name.isEmpty) continue;
      final portion = line.portion.trim();
      await MyMinddPlanStore.addShoppingItem(
        portion.isEmpty ? name : '$name — $portion',
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          L10n.of().t(
            'Added “${recipe.title}” and its ingredients to the shopping list.',
            '“${recipe.title}” dan bahan-bahannya ditambah ke senarai beli-belah.',
          ),
          style: const TextStyle(fontSize: 18),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _shareRecipe(SheetRecipe recipe) async {
    final opened = await openMinddShare(
      recipeShareText(recipe),
      subject: recipe.title,
      title: L10n.of().t('Share this recipe', 'Kongsi resepi ini'),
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

  Future<void> _copyShare(SheetRecipe recipe) async {
    await Clipboard.setData(ClipboardData(text: recipeShareText(recipe)));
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
    final recipe = _recipe;
    return Scaffold(
      backgroundColor: GoalUi.bg,
      appBar: AppBar(
        title: Text(
          L10n.of().t('Recipe', 'Resepi'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 23),
        ),
        backgroundColor: Colors.white,
        foregroundColor: GoalUi.ink,
        elevation: 0,
      ),
      body: recipe == null
          ? Center(
              child: Text(
                L10n.of().t('Recipe not found.', 'Resepi tidak dijumpai.'),
                style: GoalUi.bodyStrong,
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
              children: [
                Text(recipe.title, style: GoalUi.title),
                const SizedBox(height: 6),
                Text(recipe.mealLabel, style: GoalUi.body),
                if (recipe.serving.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(recipe.serving, style: GoalUi.bodyStrong),
                ],
                const SizedBox(height: 16),
                _hero(recipe.id),
                _texture(recipe.id),
                if (recipe.options.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    L10n.of().t('Choose one', 'Pilih satu'),
                    style: GoalUi.section,
                  ),
                  const SizedBox(height: 8),
                  for (final option in recipe.options) _option(option),
                ],
                if (recipe.ingredients.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    L10n.of().t('Ingredients', 'Bahan-bahan'),
                    style: GoalUi.section,
                  ),
                  const SizedBox(height: 8),
                  for (final line in recipe.ingredients) _line(line),
                ],
                if (recipe.steps.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    L10n.of().t('Steps', 'Cara penyediaan'),
                    style: GoalUi.section,
                  ),
                  const SizedBox(height: 10),
                  ..._stepCards(recipe),
                ],
                if (_hasNutrients(recipe)) ...[
                  const SizedBox(height: 8),
                  Text(
                    L10n.of().t('Nutrient analysis', 'Analisa nutrien'),
                    style: GoalUi.section,
                  ),
                  _nutrientTable(
                    recipe.kcal,
                    recipe.cho,
                    recipe.protein,
                    recipe.fat,
                  ),
                ],
                if (recipe.options.isEmpty && recipe.costText.isNotEmpty)
                  _factTile(
                    icon: Icons.payments_rounded,
                    color: GoalUi.brand,
                    label: L10n.of().t(
                      'Estimated cost per serving',
                      'Anggaran kos setiap hidangan',
                    ),
                    value: recipe.costText,
                  ),
                if (recipe.timeText.isNotEmpty)
                  _factTile(
                    icon: Icons.schedule_rounded,
                    color: GoalUi.accent,
                    label: L10n.of().t('Time spent', 'Masa diambil'),
                    value: recipe.timeText,
                  ),
                if (recipe.notes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    L10n.of().t('Notes', 'Catatan'),
                    style: GoalUi.section,
                  ),
                  const SizedBox(height: 8),
                  for (final note in recipe.notes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(note, style: GoalUi.body),
                    ),
                ],
                const SizedBox(height: 18),
                _action(
                  icon: _saved ? Icons.favorite : Icons.favorite_border,
                  label: _saved
                      ? L10n.of().t('Saved', 'Disimpan')
                      : L10n.of().t('Save recipe', 'Simpan resepi'),
                  color: Colors.red.shade600,
                  onPressed: () => _toggleSaved(recipe),
                ),
                const SizedBox(height: 10),
                _action(
                  icon: Icons.shopping_cart_outlined,
                  label: L10n.of().t(
                    'Add to shopping list',
                    'Tambah ke senarai beli-belah',
                  ),
                  color: GoalUi.brand,
                  onPressed: () => _addToList(recipe),
                ),
                const SizedBox(height: 16),
                _shareCard(recipe),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, ShoppingListPage.routeName);
                  },
                  child: Text(
                    L10n.of().t('Open shopping list', 'Buka senarai beli-belah'),
                    style: GoalUi.button,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _hero(String recipeId) {
    final weekly = MyMinddRecipePhotos.of(recipeId)?.hero;
    final path = weekly ?? MyMinddExamplePhotos.forRecipe(recipeId);
    if (path == null) return _emptyPhoto();
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: ColoredBox(
        color: Colors.white,
        child: Image.asset(
          path,
          height: 240,
          width: double.infinity,
          fit: weekly == null ? BoxFit.contain : BoxFit.cover,
          errorBuilder: (context, error, stack) => _emptyPhoto(),
        ),
      ),
    );
  }

  Widget _texture(String recipeId) {
    final path = MyMinddRecipePhotos.of(recipeId)?.texture;
    if (path == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            L10n.of().t('Texture-modified', 'Tekstur diubah suai'),
            style: GoalUi.section,
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.asset(
              path,
              height: 240,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyPhoto() {
    return FillLaterBox(
      label: L10n.of().t(
        'Place the recipe photo here',
        'Letakkan gambar resepi di sini',
      ),
      icon: Icons.photo_outlined,
      height: 160,
    );
  }

  List<Widget> _stepCards(SheetRecipe recipe) {
    final photos = MyMinddRecipePhotos.of(recipe.id);
    var photoAt = 0;
    var number = 0;
    final cards = <Widget>[];
    for (final step in recipe.steps) {
      final note = step.trimLeft().startsWith('*');
      String? image;
      if (!note) {
        number += 1;
        if (photos != null && photoAt < photos.steps.length) {
          image = photos.steps[photoAt];
          photoAt += 1;
        }
      }
      cards.add(_stepCard(step, image, note ? 0 : number, note));
    }
    return cards;
  }

  Widget _stepCard(String step, String? image, int number, bool note) {
    if (note) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: GoalUi.cardBox(border: const Color(0xFFD7E6EA)),
        child: Text(step, style: GoalUi.bodyStrong),
      );
    }
    final sentence = step.replaceFirst(RegExp(r'^\s*\d+\s*[\.\)]\s*'), '');
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      decoration: GoalUi.cardBox(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (image != null)
            Image.asset(
              image,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => const SizedBox.shrink(),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: GoalUi.brand,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      sentence,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: GoalUi.ink,
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _hasNutrients(SheetRecipe recipe) {
    return recipe.kcal != null ||
        recipe.cho != null ||
        recipe.protein != null ||
        recipe.fat != null;
  }

  Widget _line(SheetRecipeLine line) {
    final portion = line.portion;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: GoalUi.cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(line.title, style: GoalUi.bodyStrong),
          if (portion.isNotEmpty) Text(portion, style: GoalUi.body),
        ],
      ),
    );
  }

  Widget _option(SheetRecipeOption option) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: GoalUi.cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(option.title, style: GoalUi.bodyStrong),
          if (option.portion.isNotEmpty) Text(option.portion, style: GoalUi.body),
          if (option.note.isNotEmpty) Text(option.note, style: GoalUi.body),
          if (option.kcal != null ||
              option.cho != null ||
              option.protein != null ||
              option.fat != null)
            _nutrientTable(option.kcal, option.cho, option.protein, option.fat),
          if (option.costText.isNotEmpty)
            _factTile(
              icon: Icons.payments_rounded,
              color: GoalUi.brand,
              label: L10n.of().t(
                'Estimated cost per serving',
                'Anggaran kos setiap hidangan',
              ),
              value: option.costText,
            ),
        ],
      ),
    );
  }

  String _amount(double? value, String unit) {
    if (value == null) return '–';
    final text = value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(1);
    return '$text $unit';
  }

  Widget _nutrientTable(
    double? kcal,
    double? cho,
    double? protein,
    double? fat,
  ) {
    final l10n = L10n.of();
    final rows = <(String, String)>[
      (l10n.t('Energy', 'Tenaga'), _amount(kcal, 'kcal')),
      (l10n.t('Carbohydrate', 'Karbohidrat'), _amount(cho, 'g')),
      (l10n.t('Protein', 'Protein'), _amount(protein, 'g')),
      (l10n.t('Fat', 'Lemak'), _amount(fat, 'g')),
    ];
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD7E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: GoalUi.brand,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.t('Nutrient', 'Nutrien'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  l10n.t('Amount', 'Jumlah'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < rows.length; i++)
            Container(
              color: i.isEven ? const Color(0xFFF4FAFC) : Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      rows[i].$1,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: GoalUi.ink,
                      ),
                    ),
                  ),
                  Text(
                    rows[i].$2,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: GoalUi.brand,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _factTile({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD7E8F0)),
      ),
      child: Row(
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
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoalUi.body),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: GoalUi.ink,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shareCard(SheetRecipe recipe) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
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
                  L10n.of().t('Send this recipe', 'Hantar resepi ini'),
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
            MyMinddPhrases.recipeShare,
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
              'Your family also gets the name, ingredients, and steps of this recipe.',
              'Keluarga anda juga menerima nama, bahan, dan cara resepi ini.',
            ),
            style: GoalUi.body,
          ),
          const SizedBox(height: 16),
          _action(
            icon: Icons.ios_share_rounded,
            label: L10n.of().t('Share this recipe', 'Kongsi resepi ini'),
            color: GoalUi.accent,
            onPressed: () => _shareRecipe(recipe),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => _copyShare(recipe),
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

  Widget _action({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 24),
        label: Text(label, style: GoalUi.button),
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
