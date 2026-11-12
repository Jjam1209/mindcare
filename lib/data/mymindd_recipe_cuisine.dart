/// Cuisine of a recipe, taken from the dish itself.
/// The menu workbooks do not label cuisine, so plain foods such as
/// fruit, milk, oats, and brown rice stay unlabelled and appear under All.
class MyMinddRecipeCuisine {
  static const String malay = 'malay';
  static const String chinese = 'chinese';
  static const String indian = 'indian';

  static const Map<String, String> byId = {
    'kerabu_fried_rice': malay,
    'grilled_ikan_cencaru': malay,
    'ulam_ulaman': malay,
    'nasi_lemak': malay,
    'sambal_ikan_bilis': malay,
    'ikan_kembung_singgang': malay,
    'pegaga_juice': malay,
    'mixed_vegetables_with_tempeh': malay,
    'wholemeal_wrap_with_turmeric_chicken': malay,
    'fried_rice_vermicelli': malay,
    'stir_fried_mustard_green': chinese,
    'stir_fried_tomato_with_egg': chinese,
    'stir_fried_spinach': chinese,
    'stir_fried_bok_choy_with_mushroom': chinese,
    'steamed_tofu_with_minced_chicken': chinese,
    'stir_fried_water_spinach': chinese,
    'ginger_chicken': chinese,
    'luffah_cooked_with_egg_and_beancurd_skin': chinese,
    'chicken_soup': chinese,
    'barley_drink': chinese,
    'wholemeal_wrap_with_dhal_curry': indian,
    'fish_curry': indian,
  };

  static String? of(String id) => byId[id];
}
