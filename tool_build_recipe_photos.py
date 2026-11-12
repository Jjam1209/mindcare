"""Match weekly-menu photos to recipe steps. Fails if a count does not line up."""
import os
import re

ROOT = r"assets\mymindd\recipes\Weekly Menu Food Photos"
DART_IN = r"lib\data\mymindd_sheet_recipes.dart"
OUT = r"lib\data\mymindd_recipe_photos.dart"

# folder relative to ROOT, optional step-code filter, hero_only skips step files.
JOBS = [
    ("sardin_sandwich", r"Monday\BF-Sardines Sandwich", None, False),
    ("brown_rice", r"Monday\LN+DN-Brown rice", None, False),
    ("chicken_soup", r"Monday\LN-chicken soup", None, False),
    ("stir_fried_mustard_green", r"Monday\LN-stir-fried mustard green", None, False),
    ("fish_curry", r"Monday\DN-Fish curry", None, False),
    ("chicken_oat_porridge", r"Tuesday\BF-Chicken Oat Porridge", None, False),
    ("wholemeal_wrap_with_lemon_chicken", r"Tuesday\LN-Wholemeal wrap with lemon chicken", None, False),
    ("portugese_style_grilled_fish", r"Tuesday\DN-Portugese styled grilled fish", None, False),
    ("kerabu_fried_rice", r"Wednesday\BF-Kerabu Fried Rice", None, False),
    ("mixed_vegetables_with_tempeh", r"Wednesday\LN-Mixed vegetables with tempeh.png", None, False),
    ("stir_fried_tomato_with_egg", r"Wednesday\DN-Stir-fried tomatoes with egg", None, False),
    ("stir_fried_spinach", r"Wednesday\DN-Stir-fried spinach", None, False),
    ("wholemeal_wrap_with_dhal_curry", r"Thursday\BF-Wholemeal wrap with dhal curry", None, False),
    ("grilled_ikan_cencaru", r"Thursday\LN-grilled ikan cencaru and ulam.png", "ICB", False),
    ("ulam_ulaman", r"Thursday\LN-grilled ikan cencaru and ulam.png", None, True),
    ("fried_rice_vermicelli", r"Thursday\DN-Fried Mihun", None, False),
    ("overnight_oat", r"Friday\BF-Overnight oat", None, False),
    ("ginger_chicken", r"Friday\LN-Ginger chicken", None, False),
    ("stir_fried_bok_choy_with_mushroom", r"Friday\LN-Stir-fried bok choy with mushroom.png", None, False),
    ("steamed_tofu_with_minced_chicken", r"Friday\DN-Steamed tofu with minced chicken.png", None, False),
    ("stir_fried_water_spinach", r"Friday\DN-Stir-fried water spinach", None, False),
    ("nasi_lemak", r"Saturday\BF- Nasi lemak", "NL", False),
    ("sambal_ikan_bilis", r"Saturday\BF- Nasi lemak", "NLS", False),  # plate is NLS-11, not the nasi photo
    ("ikan_kembung_singgang", r"Saturday\LN-Ikan kembong singgang", None, False),
    ("wholemeal_wrap_with_turmeric_chicken", r"Saturday\DN-Wholemeal wrap with tumeric chicken", None, False),
    ("egg_sandwich", r"Sunday\BF-Egg mayo sandwich", None, False),
    ("luffah_cooked_with_egg_and_beancurd_skin", r"Sunday\LN-Luffah cooked with egg and beancurd", None, False),
    ("tom_yum_brown_rice_vermicelli", r"Sunday\DN-Mihun Sup Tomyam", None, False),
    ("barley_drink", r"Other dishes\Air Barli", None, False),
    ("corn_salad", r"Other dishes\Corn salad", None, False),
    ("pegaga_juice", r"Other dishes\Pegaga juice", None, False),
]


def dart_str(value):
    return "'" + value.replace("\\", r"\\").replace("'", r"\'") + "'"


def asset_path(folder, name):
    rel = os.path.join(ROOT, folder, name).replace("\\", "/")
    return rel


def texture_files(folder):
    path = os.path.join(ROOT, folder)
    found = []
    for name in os.listdir(path):
        full = os.path.join(path, name)
        if os.path.isfile(full) and "texture modified" in name.lower():
            found.append(name)
    found.sort()
    return found


def split_files(folder, prefix):
    path = os.path.join(ROOT, folder)
    numbered = []
    heroes = []
    for name in os.listdir(path):
        full = os.path.join(path, name)
        if not os.path.isfile(full):
            continue
        if "texture modified" in name.lower():
            continue
        match = re.match(r"^([A-Za-z]+)-(\d+)", name)
        if match and (prefix is None or match.group(1) == prefix):
            numbered.append((int(match.group(2)), name))
        elif match is None:
            heroes.append(name)
    numbered.sort()
    return [name for _, name in numbered], heroes


def cooking_steps(block):
    match = re.search(r"stepsEn: const \[(.*?)\]", block, re.S)
    if not match:
        return []
    parts = re.findall(r"'((?:\\'|[^'])*)'", match.group(1))
    return [p for p in parts if not p.lstrip().startswith("*")]


def align(numbered, heroes, count):
    if count == 0 and not numbered and len(heroes) == 1:
        return heroes[0], []
    if len(numbered) == count:
        if len(heroes) > 1:
            raise SystemExit(f"more than one finished photo: {heroes}")
        hero = heroes[0] if heroes else (numbered[-1] if numbered else None)
        return hero, list(numbered)
    if len(numbered) + 1 == count and len(heroes) == 1:
        return heroes[0], list(numbered) + [heroes[0]]
    raise SystemExit(
        f"count numbered={len(numbered)} heroes={len(heroes)} steps={count} heroes={heroes}"
    )


def main():
    text = open(DART_IN, encoding="utf-8").read()
    blocks = {}
    for block in re.split(r"\n    SheetRecipe\(", text)[1:]:
        rid = re.search(r"id: '([^']+)'", block).group(1)
        blocks[rid] = cooking_steps(block)

    lines = []
    lines.append("// Generated from Weekly Menu Food Photos. Do not edit by hand.")
    lines.append("// Rebuild with tool_build_recipe_photos.py.")
    lines.append("")
    lines.append("class RecipePhotos {")
    lines.append("  final String hero;")
    lines.append("  final List<String> steps;")
    lines.append("  final String? texture;")
    lines.append("  const RecipePhotos({required this.hero, required this.steps, this.texture});")
    lines.append("}")
    lines.append("")
    lines.append("class MyMinddRecipePhotos {")
    lines.append("  static const Map<String, RecipePhotos> byId = {")

    problems = []
    for rid, folder, prefix, hero_only in JOBS:
        if rid not in blocks:
            problems.append(f"missing recipe {rid}")
            continue
        numbered, heroes = split_files(folder, prefix)
        textures = texture_files(folder)
        steps = blocks[rid]
        try:
            if hero_only:
                if len(heroes) != 1 or steps:
                    raise SystemExit(f"{rid} hero-only expected 1 plate and 0 steps")
                hero, step_files = heroes[0], []
            elif rid == "tom_yum_brown_rice_vermicelli":
                # Step 5 keeps stirring the same paste shown in photo 4.
                if len(numbered) != 11 or len(steps) != 12 or heroes:
                    raise SystemExit(f"tom yum unexpected {len(numbered)} {len(steps)} {heroes}")
                hero = numbered[-1]
                step_files = numbered[:4] + [numbered[3]] + numbered[4:]
            elif rid == "corn_salad":
                # The last photo is the mixed plate, used for mix and for serve.
                if len(numbered) != 5 or len(steps) != 6 or heroes:
                    raise SystemExit(f"corn salad unexpected {len(numbered)} {len(steps)} {heroes}")
                hero = numbered[-1]
                step_files = numbered + [numbered[-1]]
            elif rid == "sambal_ikan_bilis":
                # The plate photo in this folder is the nasi lemak, not the sambal.
                hero, step_files = align(numbered, [], len(steps))
            else:
                hero, step_files = align(numbered, heroes, len(steps))
        except SystemExit as err:
            problems.append(f"{rid}: {err}")
            continue
        if len(step_files) != len(steps):
            problems.append(f"{rid}: photos {len(step_files)} steps {len(steps)}")
            continue
        # A shared folder keeps the softer-texture photo on the main dish only.
        texture = None
        if not hero_only and rid != "sambal_ikan_bilis" and len(textures) == 1:
            texture = textures[0]
        hero_path = asset_path(folder, hero)
        step_paths = [asset_path(folder, name) for name in step_files]
        lines.append(f"    {dart_str(rid)}: RecipePhotos(")
        lines.append(f"      hero: {dart_str(hero_path)},")
        joined = ", ".join(dart_str(p) for p in step_paths)
        lines.append(f"      steps: [{joined}],")
        if texture is not None:
            lines.append(f"      texture: {dart_str(asset_path(folder, texture))},")
        lines.append("    ),")
        print(f"OK {rid}: {len(step_paths)} steps, hero {hero}, texture {texture}")

    if problems:
        print("PROBLEMS")
        for item in problems:
            print(" -", item)
        raise SystemExit(1)

    lines.append("  };")
    lines.append("")
    lines.append("  static RecipePhotos? of(String id) => byId[id];")
    lines.append("}")
    lines.append("")
    with open(OUT, "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines))
    print("WROTE", OUT)


if __name__ == "__main__":
    main()
