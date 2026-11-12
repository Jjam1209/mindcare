"""Build bilingual recipe data from the supplied menu workbooks."""
import json
import re
import openpyxl

ENG = r"C:\Users\moham\OneDrive\Desktop\RECOMMENDATION SYSTEM\2. Explore and plan-20261104T020257Z-1-001\2. Explore and plan\1. ENG-Menu planning+Recipe+Nutrient Analysis.xlsx"
BM = r"C:\Users\moham\OneDrive\Desktop\RECOMMENDATION SYSTEM\2. Explore and plan-20261104T020257Z-1-001\2. Explore and plan\2. BM-Menu Planning + Resepi + Analisa Nutrien.xlsx"
COST = r"C:\Users\moham\OneDrive\Desktop\RECOMMENDATION SYSTEM\2. Explore and plan-20261104T020257Z-1-001\2. Explore and plan\3. Food cost.xlsx"
TIME = r"C:\Users\moham\OneDrive\Desktop\RECOMMENDATION SYSTEM\2. Explore and plan-20261104T020257Z-1-001\2. Explore and plan\4. Time spent.xlsx"
OUT = r"lib\data\mymindd_sheet_recipes.dart"

# Cost-sheet names that are shorter than the recipe name.
COST_NAME = {
    "pear": "pear, with skin",
    "dragonfruits": "red dragonfruits",
    # The cost sheet has one plum price. Both recipe names are that fruit.
    "plum": "plum",
    "plums": "plum",
}

DAYS = [
    ("mon", "Mon", "Isnin"),
    ("tue", "Tues", "Selasa"),
    ("wed", "Wed", "Rabu"),
    ("thu", "Thurs", "Khamis"),
    ("fri", "Fri", "Jumaat"),
    ("sat", "Sat", "Sabtu"),
    ("sun", "Sun", "Ahad"),
]


def cell(ws, r, c):
    v = ws.cell(r, c).value
    if v is None:
        return ""
    return str(v).replace("\n", " ").replace("\r", " ").strip()


def as_num(text):
    if text is None or text == "":
        return None
    try:
        return float(text)
    except ValueError:
        return None


def meal_key(text):
    t = text.lower()
    if "morning" in t or "minum pagi" in t or "minum malam" in t:
        return "morning_tea"
    if "afternoon" in t or "petang" in t:
        return "afternoon_tea"
    if "breakfast" in t or "sarapan" in t:
        return "breakfast"
    if "lunch" in t or "tengah hari" in t:
        return "lunch"
    if "dinner" in t or "malam" in t:
        return "dinner"
    if "extra" in t or "menu lain" in t:
        return "extra"
    return ""


def is_drink_choice(name):
    n = name.lower()
    return any(
        k in n
        for k in (
            "fresh milk",
            "lactose",
            "low fat milk",
            "soy milk",
            "yogurt",
            "susu",
        )
    )


def group_id(text):
    t = text.lower()
    if not t:
        return ""
    if "tanpa goreng" in t or "non-fried" in t or "non fried" in t:
        if "ikan" in t or "fish" in t:
            return "fish"
        if "ayam" in t or "chicken" in t or "poultry" in t:
            return "poultry"
    if "bijirin" in t or "wholegrain" in t:
        return "wholegrain"
    if "daun hijau" in t or "green leafy" in t:
        return "green_leafy"
    if "sayur lain" in t or "sayur-sayur" in t or "other veg" in t:
        return "other_veg"
    if "flavonoid" in t or "buah kaya" in t:
        return "fruits"
    if "ikan laut" in t or "deep-sea" in t or "deep sea" in t:
        return "fish"
    if any(k in t for k in ("kekacang", "kekacnag", "soya", "soy", "legume")):
        return "legumes"
    if "ayam" in t or "poultry" in t or "chicken" in t:
        return "poultry"
    if "marjerin" in t or "butter" in t:
        return "butter"
    if "daging merah" in t or "red meat" in t:
        return "red_meat"
    if "kuih" in t or "dessert" in t:
        return "desserts"
    if "goreng" in t or "fried" in t:
        return "fried"
    return ""


def parse_sheet(ws, cols, extra=False):
    """cols: meal, menu, serving, ingredient, portion, step, note, group, kcal, cho, pro, fat."""
    start = 1
    for r in range(1, 6):
        a = cell(ws, r, cols["menu"]).lower()
        b = cell(ws, r, cols["meal"]).lower() if cols["meal"] else ""
        if a in ("menu",) or b in ("meal", "hidangan"):
            start = r + 1
            break
    items = []
    current = None
    last_meal = "Extra dishes" if extra else ""
    blank_before = False
    for r in range(start, ws.max_row + 1):
        meal = cell(ws, r, cols["meal"]) if cols["meal"] else ""
        menu = cell(ws, r, cols["menu"])
        serving = cell(ws, r, cols["serving"])
        ingredient = cell(ws, r, cols["ingredient"])
        portion = cell(ws, r, cols["portion"])
        step = cell(ws, r, cols["step"])
        note = cell(ws, r, cols["note"]) if cols["note"] else ""
        group = cell(ws, r, cols["group"])
        kcal = as_num(cell(ws, r, cols["kcal"])) if cols["kcal"] else None
        cho = as_num(cell(ws, r, cols["cho"])) if cols["cho"] else None
        pro = as_num(cell(ws, r, cols["pro"])) if cols["pro"] else None
        fat = as_num(cell(ws, r, cols["fat"])) if cols["fat"] else None
        if menu.lower() in ("meal", "menu", "hidangan"):
            continue
        if not any([meal, menu, serving, ingredient, portion, step, note, group]):
            blank_before = True
            continue
        # A few Malay rows put the dish name in the ingredient column after a blank row.
        if (
            not menu
            and blank_before
            and ingredient
            and portion
            and group
            and not step
        ):
            menu = ingredient
            ingredient = ""
        blank_before = False
        if menu:
            if meal:
                last_meal = meal
            current = {
                "meal": last_meal,
                "name": menu,
                "serving": serving,
                "ingredients": [],
                "steps": [],
                "notes": [],
                "kcal": kcal,
                "cho": cho,
                "pro": pro,
                "fat": fat,
                "options": [],
            }
            items.append(current)
        if current is None:
            continue
        if ingredient or portion or group:
            current["ingredients"].append(
                {"name": ingredient, "portion": portion, "group": group}
            )
        if step:
            current["steps"].append(step)
        if note and note not in current["notes"]:
            current["notes"].append(note)
        if kcal is not None and current["kcal"] is None:
            current["kcal"] = kcal
        if cho is not None and current["cho"] is None:
            current["cho"] = cho
        if pro is not None and current["pro"] is None:
            current["pro"] = pro
        if fat is not None and current["fat"] is None:
            current["fat"] = fat
    return collapse_drinks(items)


def collapse_drinks(items):
    merged = []
    for item in items:
        if (
            merged
            and is_drink_choice(item["name"])
            and is_drink_choice(merged[-1]["name"])
            and meal_key(item["meal"]) == meal_key(merged[-1]["meal"])
        ):
            parent = merged[-1]
            parent["options"].append(item)
        else:
            if is_drink_choice(item["name"]):
                item["options"] = [json.loads(json.dumps(item))]
                item["options"][0]["options"] = []
            merged.append(item)
    for item in merged:
        if item["options"]:
            names = [opt["name"] for opt in item["options"]]
            item["name"] = " / ".join(names)
            # Parent nutrients belong to the first option only.
            item["kcal"] = None
            item["cho"] = None
            item["pro"] = None
            item["fat"] = None
            item["ingredients"] = []
            item["steps"] = []
    return merged


DAY_COLS = {
    "meal": 1,
    "menu": 2,
    "serving": 3,
    "ingredient": 4,
    "portion": 5,
    "step": 6,
    "note": 7,
    "group": 8,
    "kcal": 9,
    "cho": 10,
    "pro": 11,
    "fat": 12,
}
EXTRA_EN = {
    "meal": 0,
    "menu": 1,
    "serving": 2,
    "ingredient": 3,
    "portion": 4,
    "step": 5,
    "note": 0,
    "group": 7,
    "kcal": 8,
    "cho": 9,
    "pro": 10,
    "fat": 11,
}
EXTRA_BM = {
    "meal": 0,
    "menu": 1,
    "serving": 2,
    "ingredient": 3,
    "portion": 4,
    "step": 5,
    "note": 6,
    "group": 7,
    "kcal": 0,
    "cho": 0,
    "pro": 0,
    "fat": 0,
}


def split_combined_milk(en_item, ms_item):
    en_opts = en_item["options"]
    ms_opts = ms_item["options"]
    if len(en_opts) != len(ms_opts) + 1:
        return
    for i, opt in enumerate(ms_opts):
        name = opt["name"].lower()
        if "segar" in name and "rendah" in name and "/" in opt["name"]:
            left, right = opt["name"].split("/", 1)
            first = dict(opt)
            second = dict(opt)
            first["name"] = left.strip()
            second["name"] = right.strip()
            if not second["name"].lower().startswith("susu"):
                second["name"] = "Susu " + second["name"].strip()
            ms_item["options"] = ms_opts[:i] + [first, second] + ms_opts[i + 1 :]
            ms_item["name"] = " / ".join(part["name"] for part in ms_item["options"])
            return


def load_days(path, key):
    wb = openpyxl.load_workbook(path, data_only=True)
    found = {}
    for day_id, en, ms in DAYS:
        sheet = en if key == "en" else ms
        found[day_id] = parse_sheet(wb[sheet], DAY_COLS)
    extra_name = "Extra dishes" if key == "en" else "Menu lain"
    extra_cols = EXTRA_EN if key == "en" else EXTRA_BM
    extra = parse_sheet(wb[extra_name], extra_cols, extra=True)
    for item in extra:
        item["meal"] = "Extra dishes" if key == "en" else "Menu lain"
    found["extra"] = extra
    return found


def dart_str(value):
    text = "" if value is None else str(value)
    text = text.replace("\\", r"\\").replace("'", r"\'")
    return "'" + text + "'"


def dart_num(value):
    if value is None:
        return "null"
    if float(value).is_integer():
        return str(int(value))
    return str(value)


def norm(text):
    return re.sub(r"\s+", " ", str(text).strip().lower())


def money(value):
    return round(float(value) + 1e-9, 2)


def load_costs():
    wb = openpyxl.load_workbook(COST, data_only=True)
    ws = wb["Cost Summary"]
    found = {}
    for r in range(5, ws.max_row + 1):
        dish = ws.cell(r, 3).value
        per = ws.cell(r, 6).value
        if not dish or per is None:
            continue
        key = norm(dish)
        amount = money(per)
        if key in found and found[key] != amount:
            raise SystemExit(f"cost differs for {dish}: {found[key]} vs {amount}")
        found[key] = amount
    return found


def load_times():
    wb = openpyxl.load_workbook(TIME, data_only=True)
    ws = wb.active
    found = {}
    for r in range(2, ws.max_row + 1):
        dish = ws.cell(r, 1).value
        raw = ws.cell(r, 2).value
        if not dish or raw is None:
            continue
        text = str(raw).strip()
        match = re.match(r"^(\d+)\s*(?:\((.*)\))?$", text)
        if not match:
            raise SystemExit(f"time not understood: {dish} = {text}")
        note = (match.group(2) or "").strip()
        found[norm(dish)] = (int(match.group(1)), note)
    return found


def attach_cost_and_time(unique):
    costs = load_costs()
    times = load_times()
    by_name = {}
    options = {}
    for item in unique:
        en = item["en"]
        en["cost"] = None
        en["time_min"] = None
        en["time_note"] = ""
        key = norm(en["name"])
        by_name[key] = en
        for opt in en["options"]:
            opt["cost"] = None
            options[norm(opt["name"])] = opt

    unused_cost = []
    for key, amount in costs.items():
        target = COST_NAME.get(key, key)
        if target in by_name and not by_name[target]["options"]:
            by_name[target]["cost"] = amount
            if key == "plum" and "plums" in by_name:
                by_name["plums"]["cost"] = amount
        elif key in options:
            options[key]["cost"] = amount
        else:
            unused_cost.append(key)

    unused_time = []
    for key, (minutes, note) in times.items():
        if key not in by_name:
            unused_time.append(key)
            continue
        by_name[key]["time_min"] = minutes
        by_name[key]["time_note"] = note

    missing_cost = []
    for item in unique:
        en = item["en"]
        if en["options"]:
            for opt in en["options"]:
                if opt["cost"] is None:
                    missing_cost.append(opt["name"])
        elif en["cost"] is None:
            missing_cost.append(en["name"])
    if unused_cost or unused_time or missing_cost:
        print("COST OR TIME NOT MATCHED")
        for name in unused_cost:
            print(" unused cost", name)
        for name in unused_time:
            print(" unused time", name)
        for name in missing_cost:
            print(" missing cost", name)
        raise SystemExit(1)


def slug(text):
    s = re.sub(r"[^a-z0-9]+", "_", text.lower()).strip("_")
    return s or "recipe"


def main():
    en_days = load_days(ENG, "en")
    ms_days = load_days(BM, "ms")
    order = [d[0] for d in DAYS] + ["extra"]
    paired = []
    problems = []
    for day in order:
        en_items = en_days[day]
        ms_items = ms_days[day]
        if len(en_items) != len(ms_items):
            problems.append(f"{day}: EN {len(en_items)} BM {len(ms_items)}")
            n = max(len(en_items), len(ms_items))
            for i in range(n):
                en_name = en_items[i]["name"] if i < len(en_items) else "—"
                ms_name = ms_items[i]["name"] if i < len(ms_items) else "—"
                print(f"  {day} {i+1}: {en_name}  ||  {ms_name}")
            continue
        for en, ms in zip(en_items, ms_items):
            if en["options"] and ms["options"]:
                split_combined_milk(en, ms)
            if len(en["ingredients"]) != len(ms["ingredients"]):
                problems.append(
                    f"ingredients {en['name']} {len(en['ingredients'])} vs {ms['name']} {len(ms['ingredients'])}"
                )
            if len(en["steps"]) != len(ms["steps"]):
                problems.append(
                    f"steps {en['name']} {len(en['steps'])} vs {ms['name']} {len(ms['steps'])}"
                )
            if len(en["options"]) != len(ms["options"]):
                problems.append(
                    f"options {en['name']} {len(en['options'])} vs {ms['name']} {len(ms['options'])}"
                )
            paired.append((day, en, ms))

    print("PAIRS", len(paired))
    if problems:
        print("PROBLEMS")
        for p in problems:
            print(" -", p)
        raise SystemExit(1)

    # Unique dishes. Same English name keeps the first full text and collects meals.
    unique = []
    index = {}
    for day, en, ms in paired:
        key = en["name"].strip().lower()
        meal = meal_key(en["meal"]) or meal_key(ms["meal"]) or "extra"
        if key in index:
            item = unique[index[key]]
            if meal and meal not in item["meals"]:
                item["meals"].append(meal)
            continue
        index[key] = len(unique)
        groups = []
        for source in (en, ms):
            for line in source["ingredients"]:
                gid = group_id(line["group"])
                if gid and gid not in groups:
                    groups.append(gid)
            for opt in source["options"]:
                for line in opt["ingredients"]:
                    gid = group_id(line["group"])
                    if gid and gid not in groups:
                        groups.append(gid)
        unique.append(
            {
                "en": en,
                "ms": ms,
                "meals": [meal] if meal else [],
                "groups": groups,
            }
        )

    attach_cost_and_time(unique)

    used = {}
    lines = []
    lines.append("// ignore_for_file: unnecessary_const")
    lines.append("// Generated from the English and Malay menu workbooks.")
    lines.append("// Do not edit by hand. Rebuild with tool_build_recipes.py.")
    lines.append("")
    lines.append("class SheetRecipeLine {")
    lines.append("  final String nameEn;")
    lines.append("  final String nameMs;")
    lines.append("  final String portionEn;")
    lines.append("  final String portionMs;")
    lines.append("  final String groupEn;")
    lines.append("  final String groupMs;")
    lines.append("  const SheetRecipeLine({")
    lines.append("    required this.nameEn,")
    lines.append("    required this.nameMs,")
    lines.append("    required this.portionEn,")
    lines.append("    required this.portionMs,")
    lines.append("    required this.groupEn,")
    lines.append("    required this.groupMs,")
    lines.append("  });")
    lines.append("}")
    lines.append("")
    lines.append("class SheetRecipeOption {")
    lines.append("  final String nameEn;")
    lines.append("  final String nameMs;")
    lines.append("  final String portionEn;")
    lines.append("  final String portionMs;")
    lines.append("  final String noteEn;")
    lines.append("  final String noteMs;")
    lines.append("  final double? kcal;")
    lines.append("  final double? cho;")
    lines.append("  final double? protein;")
    lines.append("  final double? fat;")
    lines.append("  final double? costRm;")
    lines.append("  const SheetRecipeOption({")
    lines.append("    required this.nameEn,")
    lines.append("    required this.nameMs,")
    lines.append("    required this.portionEn,")
    lines.append("    required this.portionMs,")
    lines.append("    required this.noteEn,")
    lines.append("    required this.noteMs,")
    lines.append("    required this.kcal,")
    lines.append("    required this.cho,")
    lines.append("    required this.protein,")
    lines.append("    required this.fat,")
    lines.append("    required this.costRm,")
    lines.append("  });")
    lines.append("}")
    lines.append("")
    lines.append("class SheetRecipe {")
    lines.append("  final String id;")
    lines.append("  final String nameEn;")
    lines.append("  final String nameMs;")
    lines.append("  final String servingEn;")
    lines.append("  final String servingMs;")
    lines.append("  final List<String> meals;")
    lines.append("  final List<String> groupIds;")
    lines.append("  final List<SheetRecipeLine> ingredients;")
    lines.append("  final List<String> stepsEn;")
    lines.append("  final List<String> stepsMs;")
    lines.append("  final List<String> notesEn;")
    lines.append("  final List<String> notesMs;")
    lines.append("  final double? kcal;")
    lines.append("  final double? cho;")
    lines.append("  final double? protein;")
    lines.append("  final double? fat;")
    lines.append("  final double? costRm;")
    lines.append("  final int? timeMinutes;")
    lines.append("  final String timeNote;")
    lines.append("  final List<SheetRecipeOption> options;")
    lines.append("  const SheetRecipe({")
    lines.append("    required this.id,")
    lines.append("    required this.nameEn,")
    lines.append("    required this.nameMs,")
    lines.append("    required this.servingEn,")
    lines.append("    required this.servingMs,")
    lines.append("    required this.meals,")
    lines.append("    required this.groupIds,")
    lines.append("    required this.ingredients,")
    lines.append("    required this.stepsEn,")
    lines.append("    required this.stepsMs,")
    lines.append("    required this.notesEn,")
    lines.append("    required this.notesMs,")
    lines.append("    required this.kcal,")
    lines.append("    required this.cho,")
    lines.append("    required this.protein,")
    lines.append("    required this.fat,")
    lines.append("    required this.costRm,")
    lines.append("    required this.timeMinutes,")
    lines.append("    required this.timeNote,")
    lines.append("    this.options = const [],")
    lines.append("  });")
    lines.append("")
    lines.append("}")
    lines.append("")
    lines.append("class MyMinddSheetRecipes {")
    lines.append("  static const List<SheetRecipe> all = [")

    def line_of(en_line, ms_line):
        en_line = en_line or {"name": "", "portion": "", "group": ""}
        ms_line = ms_line or {"name": "", "portion": "", "group": ""}
        return (
            "        SheetRecipeLine("
            f"nameEn: {dart_str(en_line['name'])}, "
            f"nameMs: {dart_str(ms_line['name'])}, "
            f"portionEn: {dart_str(en_line['portion'])}, "
            f"portionMs: {dart_str(ms_line['portion'])}, "
            f"groupEn: {dart_str(en_line['group'])}, "
            f"groupMs: {dart_str(ms_line['group'])}),"
        )

    for item in unique:
        en = item["en"]
        ms = item["ms"]
        base = slug(en["name"])
        n = used.get(base, 0) + 1
        used[base] = n
        rid = base if n == 1 else f"{base}_{n}"
        lines.append("    SheetRecipe(")
        lines.append(f"      id: {dart_str(rid)},")
        lines.append(f"      nameEn: {dart_str(en['name'])},")
        lines.append(f"      nameMs: {dart_str(ms['name'])},")
        lines.append(f"      servingEn: {dart_str(en['serving'])},")
        lines.append(f"      servingMs: {dart_str(ms['serving'])},")
        meals = ", ".join(dart_str(m) for m in item["meals"])
        groups = ", ".join(dart_str(g) for g in item["groups"])
        lines.append(f"      meals: const [{meals}],")
        lines.append(f"      groupIds: const [{groups}],")
        lines.append("      ingredients: const [")
        count = max(len(en["ingredients"]), len(ms["ingredients"]))
        for i in range(count):
            en_line = en["ingredients"][i] if i < len(en["ingredients"]) else None
            ms_line = ms["ingredients"][i] if i < len(ms["ingredients"]) else None
            lines.append(line_of(en_line, ms_line))
        lines.append("      ],")
        lines.append(
            "      stepsEn: const ["
            + ", ".join(dart_str(s) for s in en["steps"])
            + "],"
        )
        lines.append(
            "      stepsMs: const ["
            + ", ".join(dart_str(s) for s in ms["steps"])
            + "],"
        )
        lines.append(
            "      notesEn: const ["
            + ", ".join(dart_str(s) for s in en["notes"])
            + "],"
        )
        lines.append(
            "      notesMs: const ["
            + ", ".join(dart_str(s) for s in ms["notes"])
            + "],"
        )
        lines.append(f"      kcal: {dart_num(en['kcal'])},")
        lines.append(f"      cho: {dart_num(en['cho'])},")
        lines.append(f"      protein: {dart_num(en['pro'])},")
        lines.append(f"      fat: {dart_num(en['fat'])},")
        lines.append(f"      costRm: {dart_num(en.get('cost'))},")
        lines.append(f"      timeMinutes: {dart_num(en.get('time_min'))},")
        lines.append(f"      timeNote: {dart_str(en.get('time_note') or '')},")
        if en["options"] or ms["options"]:
            lines.append("      options: const [")
            count = max(len(en["options"]), len(ms["options"]))
            for i in range(count):
                eo = en["options"][i] if i < len(en["options"]) else None
                mo = ms["options"][i] if i < len(ms["options"]) else None
                eo = eo or {"name": "", "serving": "", "notes": [], "kcal": None, "cho": None, "pro": None, "fat": None, "cost": None}
                mo = mo or {"name": "", "serving": "", "notes": [], "kcal": None, "cho": None, "pro": None, "fat": None, "cost": None}
                lines.append("        SheetRecipeOption(")
                lines.append(f"          nameEn: {dart_str(eo['name'])},")
                lines.append(f"          nameMs: {dart_str(mo['name'])},")
                lines.append(f"          portionEn: {dart_str(eo.get('serving',''))},")
                lines.append(f"          portionMs: {dart_str(mo.get('serving',''))},")
                lines.append(f"          noteEn: {dart_str(' '.join(eo.get('notes') or []))},")
                lines.append(f"          noteMs: {dart_str(' '.join(mo.get('notes') or []))},")
                lines.append(f"          kcal: {dart_num(eo.get('kcal'))},")
                lines.append(f"          cho: {dart_num(eo.get('cho'))},")
                lines.append(f"          protein: {dart_num(eo.get('pro'))},")
                lines.append(f"          fat: {dart_num(eo.get('fat'))},")
                lines.append(f"          costRm: {dart_num(eo.get('cost'))},")
                lines.append("        ),")
            lines.append("      ],")
        lines.append("    ),")
    lines.append("  ];")
    lines.append("")
    lines.append("  static SheetRecipe? byId(String id) {")
    lines.append("    for (final recipe in all) {")
    lines.append("      if (recipe.id == id) return recipe;")
    lines.append("    }")
    lines.append("    return null;")
    lines.append("  }")
    lines.append("")
    lines.append("  static List<SheetRecipe> forGroup(String groupId) {")
    lines.append("    return [")
    lines.append("      for (final recipe in all)")
    lines.append("        if (recipe.groupIds.contains(groupId)) recipe,")
    lines.append("    ];")
    lines.append("  }")
    lines.append("}")
    lines.append("")

    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))
    print("WROTE", len(unique), "recipes")
    for item in unique:
        en = item["en"]["name"]
        ms = item["ms"]["name"]
        print(f"  {en}  |  {ms}  |  {','.join(item['meals'])}  |  {','.join(item['groups'])}")


if __name__ == "__main__":
    main()
