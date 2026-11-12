import '../utils/l10n.dart';
import 'mymindd_sheet_recipes.dart';

/// Text from the recipe workbook in the language chosen on the language page.
extension SheetRecipeText on SheetRecipe {
  bool get _ms => Language.code == 'ms';

  String get title => _ms && nameMs.isNotEmpty ? nameMs : nameEn;

  String get serving => _ms && servingMs.isNotEmpty ? servingMs : servingEn;

  List<String> get steps => _ms ? stepsMs : stepsEn;

  List<String> get notes => _ms ? notesMs : notesEn;

  String get mealLabel {
    return meals.map(sheetMealLabel).join(' · ');
  }

  /// Estimated cost per serving from the food-cost workbook, in ringgit.
  String get costText {
    if (options.isNotEmpty) {
      final costs = <double>[
        for (final option in options)
          if (option.costRm != null) option.costRm!,
      ];
      if (costs.isEmpty) return '';
      final low = costs.reduce((a, b) => a < b ? a : b);
      final high = costs.reduce((a, b) => a > b ? a : b);
      if (low == high) return _ringgit(low);
      return '${_ringgit(low)} – ${_ringgit(high)}';
    }
    if (costRm == null) return '';
    return _ringgit(costRm!);
  }

  /// Active minutes from the time-spent workbook. Notes stay as written there.
  String get timeText {
    if (timeMinutes == null) return '';
    final unit = _ms ? 'minit' : 'min';
    if (timeNote.isEmpty) return '$timeMinutes $unit';
    return '$timeMinutes $unit ($timeNote)';
  }

  String get costTimeLine {
    final parts = <String>[
      if (costText.isNotEmpty) costText,
      if (timeText.isNotEmpty) timeText,
    ];
    return parts.join(' · ');
  }
}

String _ringgit(double value) => 'RM ${value.toStringAsFixed(2)}';

extension SheetRecipeLineText on SheetRecipeLine {
  bool get _ms => Language.code == 'ms';

  String get title => _ms && nameMs.isNotEmpty ? nameMs : nameEn;

  String get portion => _ms && portionMs.isNotEmpty ? portionMs : portionEn;

  String get group => _ms && groupMs.isNotEmpty ? groupMs : groupEn;
}

extension SheetRecipeOptionText on SheetRecipeOption {
  bool get _ms => Language.code == 'ms';

  String get title => _ms && nameMs.isNotEmpty ? nameMs : nameEn;

  String get portion => _ms && portionMs.isNotEmpty ? portionMs : portionEn;

  String get note => _ms && noteMs.isNotEmpty ? noteMs : noteEn;

  String get costText => costRm == null ? '' : _ringgit(costRm!);
}

String sheetMealLabel(String key) {
  switch (key) {
    case 'breakfast':
      return L10n.of().t('Breakfast', 'Sarapan');
    case 'morning_tea':
      return L10n.of().t(
        'Morning tea or supper',
        'Minum pagi atau minum malam',
      );
    case 'lunch':
      return L10n.of().t('Lunch', 'Makan tengah hari');
    case 'afternoon_tea':
      return L10n.of().t('Afternoon tea', 'Minum petang');
    case 'dinner':
      return L10n.of().t('Dinner', 'Makan malam');
    case 'extra':
      return L10n.of().t('Extra dish', 'Menu lain');
    default:
      return key;
  }
}
