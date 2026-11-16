import 'package:share_plus/share_plus.dart';

import '../data/mymindd_sheet_recipe_text.dart';
import '../data/mymindd_sheet_recipes.dart';
import '../utils/l10n.dart';
import 'mymindd_plan_store.dart';

const String _dash = ' — ';

/// One food row on the shopping list, still pointing at the saved list.
class ShoppingLine {
  const ShoppingLine({
    required this.index,
    required this.name,
    required this.detail,
  });

  final int index;
  final String name;
  final String detail;

  String get shareText => detail.isEmpty ? name : '$name$_dash$detail';
}

/// A recipe block, or the foods the person typed in.
class ShoppingGroup {
  const ShoppingGroup({
    required this.heading,
    required this.titleIndex,
    required this.lines,
  });

  final String heading;
  final int? titleIndex;
  final List<ShoppingLine> lines;
}

/// Opens the phone share list. The person still chooses the app and presses send.
Future<bool> openMinddShare(
  String text, {
  String? subject,
  String? title,
}) async {
  final message = text.trim();
  if (message.isEmpty) return false;
  try {
    await SharePlus.instance.share(
      ShareParams(text: message, subject: subject, title: title),
    );
    return true;
  } catch (_) {
    return false;
  }
}

String recipeShareText(SheetRecipe recipe) {
  final l10n = L10n.of();
  final lines = <String>[
    MyMinddPhrases.recipeShare,
    '',
    recipe.title,
  ];
  if (recipe.mealLabel.isNotEmpty) lines.add(recipe.mealLabel);
  if (recipe.serving.isNotEmpty) lines.add(recipe.serving);

  if (recipe.ingredients.isNotEmpty) {
    lines.add('');
    lines.add(l10n.t('Ingredients', 'Bahan-bahan'));
    for (final line in recipe.ingredients) {
      final name = line.title.trim();
      if (name.isEmpty) continue;
      final portion = line.portion.trim();
      lines.add(portion.isEmpty ? '• $name' : '• $name$_dash$portion');
    }
  }

  if (recipe.options.isNotEmpty) {
    lines.add('');
    lines.add(l10n.t('Choose one', 'Pilih satu'));
    for (final option in recipe.options) {
      final name = option.title.trim();
      if (name.isEmpty) continue;
      final portion = option.portion.trim();
      lines.add(portion.isEmpty ? '• $name' : '• $name$_dash$portion');
    }
  }

  final steps = <String>[];
  var number = 0;
  for (final step in recipe.steps) {
    final trimmed = step.trim();
    if (trimmed.isEmpty) continue;
    if (trimmed.startsWith('*')) {
      steps.add(trimmed);
      continue;
    }
    number += 1;
    final sentence = trimmed.replaceFirst(RegExp(r'^\d+\s*[\.\)]\s*'), '');
    steps.add('$number. $sentence');
  }
  if (steps.isNotEmpty) {
    lines.add('');
    lines.add(l10n.t('Steps', 'Cara penyediaan'));
    lines.addAll(steps);
  }

  if (recipe.notes.isNotEmpty) {
    lines.add('');
    lines.add(l10n.t('Notes', 'Catatan'));
    for (final note in recipe.notes) {
      final text = note.trim();
      if (text.isNotEmpty) lines.add(text);
    }
  }

  if (recipe.timeText.isNotEmpty) {
    lines.add('');
    lines.add('${l10n.t('Time spent', 'Masa diambil')}: ${recipe.timeText}');
  }
  if (recipe.options.isEmpty && recipe.costText.isNotEmpty) {
    lines.add(
      '${l10n.t('Estimated cost per serving', 'Anggaran kos setiap hidangan')}: ${recipe.costText}',
    );
  }
  return lines.join('\n');
}

/// Groups saved rows under the recipe name that was added with them.
List<ShoppingGroup> groupShoppingItems(
  List<String> items, {
  required String extraHeading,
}) {
  final byTitle = <String, SheetRecipe>{};
  for (final recipe in MyMinddSheetRecipes.all) {
    if (recipe.nameEn.isNotEmpty) byTitle[recipe.nameEn] = recipe;
    if (recipe.nameMs.isNotEmpty) byTitle[recipe.nameMs] = recipe;
  }

  final present = <SheetRecipe>[];
  final titleIndex = <SheetRecipe, int>{};
  final titleText = <SheetRecipe, String>{};
  final used = <int>{};

  for (var i = 0; i < items.length; i++) {
    final recipe = byTitle[items[i].trim()];
    if (recipe == null || titleIndex.containsKey(recipe)) continue;
    present.add(recipe);
    titleIndex[recipe] = i;
    titleText[recipe] = items[i].trim();
    used.add(i);
  }

  final keys = <SheetRecipe, Set<String>>{};
  for (final recipe in present) {
    final set = <String>{};
    for (final line in recipe.ingredients) {
      void add(String name, String portion) {
        final food = name.trim();
        if (food.isEmpty) return;
        final amount = portion.trim();
        set.add(amount.isEmpty ? food : '$food$_dash$amount');
      }

      add(line.nameEn, line.portionEn);
      add(line.nameMs, line.portionMs);
    }
    keys[recipe] = set;
  }

  final buckets = <SheetRecipe, List<ShoppingLine>>{
    for (final recipe in present) recipe: <ShoppingLine>[],
  };
  final extra = <ShoppingLine>[];

  for (var i = 0; i < items.length; i++) {
    if (used.contains(i)) continue;
    final raw = items[i].trim();
    if (raw.isEmpty) continue;
    SheetRecipe? owner;
    for (final recipe in present) {
      if (keys[recipe]!.contains(raw)) {
        owner = recipe;
        break;
      }
    }
    final line = _lineAt(i, raw);
    if (owner == null) {
      extra.add(line);
    } else {
      buckets[owner]!.add(line);
    }
  }

  return [
    for (final recipe in present)
      ShoppingGroup(
        heading: titleText[recipe]!,
        titleIndex: titleIndex[recipe],
        lines: buckets[recipe]!,
      ),
    if (extra.isNotEmpty)
      ShoppingGroup(heading: extraHeading, titleIndex: null, lines: extra),
  ];
}

String shoppingShareText(List<ShoppingGroup> groups) {
  final lines = <String>[MyMinddPhrases.shoppingShare];
  for (final group in groups) {
    lines.add('');
    lines.add(group.heading);
    for (final line in group.lines) {
      lines.add('• ${line.shareText}');
    }
  }
  return lines.join('\n');
}

ShoppingLine _lineAt(int index, String raw) {
  final split = raw.indexOf(_dash);
  if (split <= 0) {
    return ShoppingLine(index: index, name: raw, detail: '');
  }
  return ShoppingLine(
    index: index,
    name: raw.substring(0, split).trim(),
    detail: raw.substring(split + _dash.length).trim(),
  );
}
