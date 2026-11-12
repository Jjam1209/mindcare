"""Build the locked 7-day menu from the English and Malay menu sheets."""
import openpyxl

ENG = r"C:\Users\moham\OneDrive\Desktop\RECOMMENDATION SYSTEM\2. Explore and plan-20261104T020257Z-1-001\2. Explore and plan\1. ENG-Menu planning+Recipe+Nutrient Analysis.xlsx"
BM = r"C:\Users\moham\OneDrive\Desktop\RECOMMENDATION SYSTEM\2. Explore and plan-20261104T020257Z-1-001\2. Explore and plan\2. BM-Menu Planning + Resepi + Analisa Nutrien.xlsx"
OUT = r"lib\data\mymindd_weekly_menu.dart"

DAY_COLS = [2, 5, 8, 11, 14, 17, 20]
SCORE_COLS = [4, 7, 10, 13, 16, 19, 22]


def text(value):
    if value is None:
        return ""
    if isinstance(value, float):
        if value.is_integer():
            return str(int(value))
        return ("%s" % value).rstrip("0").rstrip(".")
    return str(value).replace("\n", " ").replace("\r", " ").strip()


def dart_str(value):
    return "'" + text(value).replace("\\", r"\\").replace("'", r"\'") + "'"


def cell(ws, row, col):
    if row > ws.max_row or col > ws.max_column:
        return ""
    return text(ws.cell(row, col).value)


def find_row(ws, label):
    for row in range(1, ws.max_row + 1):
        if cell(ws, row, 1) == label:
            return row
    raise SystemExit("missing row " + label)


def build(en_ws, ms_ws):
    food_row = find_row(en_ws, "Food groups")
    meal_row = find_row(en_ws, "Meal")
    score_row = find_row(en_ws, "MY-MINDD")
    if find_row(ms_ws, "Hidangan") != meal_row or find_row(ms_ws, "MY-MINDD") != score_row:
        raise SystemExit("English and Malay rows do not line up")

    requirements = []
    for row in range(3, food_row):
        if cell(en_ws, row, 1) or cell(ms_ws, row, 1):
            requirements.append(
                (cell(en_ws, row, 1), cell(ms_ws, row, 1), cell(en_ws, row, 2), cell(ms_ws, row, 2))
            )

    targets = []
    for row in range(food_row + 1, meal_row):
        if cell(en_ws, row, 1) or cell(ms_ws, row, 1):
            targets.append(
                (cell(en_ws, row, 1), cell(ms_ws, row, 1), cell(en_ws, row, 2), cell(ms_ws, row, 2))
            )

    days = [cell(en_ws, meal_row, col) for col in DAY_COLS]
    days_ms = [cell(ms_ws, meal_row, col) for col in DAY_COLS]
    if any(not name for name in days + days_ms):
        raise SystemExit("missing day name")

    meals = []
    current = None
    for row in range(meal_row + 2, score_row):
        label = cell(en_ws, row, 1)
        label_ms = cell(ms_ws, row, 1)
        if label or label_ms:
            current = {"en": label, "ms": label_ms, "days": [[] for _ in DAY_COLS]}
            meals.append(current)
        if current is None:
            continue
        for index, col in enumerate(DAY_COLS):
            name = cell(en_ws, row, col)
            name_ms = cell(ms_ws, row, col)
            portion = cell(en_ws, row, col + 1)
            portion_ms = cell(ms_ws, row, col + 1)
            code = cell(en_ws, row, col + 2)
            code_ms = cell(ms_ws, row, col + 2)
            if any((name, name_ms, portion, portion_ms, code, code_ms)):
                current["days"][index].append(
                    (name, name_ms, portion, portion_ms, code, code_ms)
                )

    scores = []
    notes = []
    for row in range(score_row + 1, en_ws.max_row + 1):
        label = cell(en_ws, row, 1)
        label_ms = cell(ms_ws, row, 1)
        if not label and not label_ms:
            continue
        if label in ("Main meal", "Snack") or label_ms in ("Main meal", "Snack"):
            notes.append((label, label_ms, cell(en_ws, row, 2), cell(ms_ws, row, 2)))
            continue
        day_values = [cell(en_ws, row, col) for col in SCORE_COLS]
        day_values_ms = [cell(ms_ws, row, col) for col in SCORE_COLS]
        scores.append(
            (
                label,
                label_ms,
                cell(en_ws, row, 2),
                cell(ms_ws, row, 2),
                day_values,
                day_values_ms,
                cell(en_ws, row, 23),
                cell(ms_ws, row, 23),
            )
        )

    return {
        "title": (cell(en_ws, 1, 1), cell(ms_ws, 1, 1)),
        "requirements": requirements,
        "targets": targets,
        "days": days,
        "days_ms": days_ms,
        "meals": meals,
        "scores": scores,
        "notes": notes,
        "score_label": (cell(en_ws, score_row, 23), cell(ms_ws, score_row, 23)),
    }


def emit_pair(lines, indent, en, ms):
    lines.append(f"{indent}en: {dart_str(en)},")
    lines.append(f"{indent}ms: {dart_str(ms)},")


def main():
    en = openpyxl.load_workbook(ENG, data_only=True)
    ms = openpyxl.load_workbook(BM, data_only=True)
    plans = {
        "male": build(en["Male"], ms["Lelaki"]),
        "female": build(en["Female"], ms["Perempuan"]),
    }

    lines = []
    lines.append("// ignore_for_file: unnecessary_const")
    lines.append("// Generated from the English and Malay 7-day menu sheets.")
    lines.append("// Do not edit by hand. Rebuild with tool_build_weekly_menu.py.")
    lines.append("")
    lines.append("class MenuText {")
    lines.append("  final String en;")
    lines.append("  final String ms;")
    lines.append("  const MenuText(this.en, this.ms);")
    lines.append("}")
    lines.append("")
    lines.append("class MenuLine {")
    lines.append("  final String nameEn;")
    lines.append("  final String nameMs;")
    lines.append("  final String portionEn;")
    lines.append("  final String portionMs;")
    lines.append("  final String codeEn;")
    lines.append("  final String codeMs;")
    lines.append("  const MenuLine({")
    lines.append("    required this.nameEn,")
    lines.append("    required this.nameMs,")
    lines.append("    required this.portionEn,")
    lines.append("    required this.portionMs,")
    lines.append("    required this.codeEn,")
    lines.append("    required this.codeMs,")
    lines.append("  });")
    lines.append("}")
    lines.append("")
    lines.append("class MenuMeal {")
    lines.append("  final String labelEn;")
    lines.append("  final String labelMs;")
    lines.append("  final List<List<MenuLine>> days;")
    lines.append("  const MenuMeal({required this.labelEn, required this.labelMs, required this.days});")
    lines.append("}")
    lines.append("")
    lines.append("class MenuScoreRow {")
    lines.append("  final String nameEn;")
    lines.append("  final String nameMs;")
    lines.append("  final String targetEn;")
    lines.append("  final String targetMs;")
    lines.append("  final List<String> daysEn;")
    lines.append("  final List<String> daysMs;")
    lines.append("  final String scoreEn;")
    lines.append("  final String scoreMs;")
    lines.append("  const MenuScoreRow({")
    lines.append("    required this.nameEn,")
    lines.append("    required this.nameMs,")
    lines.append("    required this.targetEn,")
    lines.append("    required this.targetMs,")
    lines.append("    required this.daysEn,")
    lines.append("    required this.daysMs,")
    lines.append("    required this.scoreEn,")
    lines.append("    required this.scoreMs,")
    lines.append("  });")
    lines.append("}")
    lines.append("")
    lines.append("class WeeklyMenuPlan {")
    lines.append("  final String titleEn;")
    lines.append("  final String titleMs;")
    lines.append("  final List<MenuText> requirements;")
    lines.append("  final List<MenuText> requirementValues;")
    lines.append("  final List<MenuText> targets;")
    lines.append("  final List<MenuText> targetValues;")
    lines.append("  final List<String> daysEn;")
    lines.append("  final List<String> daysMs;")
    lines.append("  final List<MenuMeal> meals;")
    lines.append("  final List<MenuScoreRow> scores;")
    lines.append("  final List<MenuText> notes;")
    lines.append("  final List<MenuText> noteValues;")
    lines.append("  final String scoreLabelEn;")
    lines.append("  final String scoreLabelMs;")
    lines.append("  const WeeklyMenuPlan({")
    lines.append("    required this.titleEn,")
    lines.append("    required this.titleMs,")
    lines.append("    required this.requirements,")
    lines.append("    required this.requirementValues,")
    lines.append("    required this.targets,")
    lines.append("    required this.targetValues,")
    lines.append("    required this.daysEn,")
    lines.append("    required this.daysMs,")
    lines.append("    required this.meals,")
    lines.append("    required this.scores,")
    lines.append("    required this.notes,")
    lines.append("    required this.noteValues,")
    lines.append("    required this.scoreLabelEn,")
    lines.append("    required this.scoreLabelMs,")
    lines.append("  });")
    lines.append("}")
    lines.append("")
    lines.append("class MyMinddWeeklyMenus {")
    lines.append("  static const WeeklyMenuPlan male = " + plan_expr(plans["male"], "    ") + ";")
    lines.append("")
    lines.append("  static const WeeklyMenuPlan female = " + plan_expr(plans["female"], "    ") + ";")
    lines.append("}")
    lines.append("")

    with open(OUT, "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines))

    for key, plan in plans.items():
        print(key, plan["title"][0])
        print("  days", plan["days"])
        print("  meals", len(plan["meals"]), "scores", len(plan["scores"]), "notes", len(plan["notes"]))
        for meal in plan["meals"]:
            counts = [len(day) for day in meal["days"]]
            print(f"    {meal['en']}: {counts}")


def plan_expr(plan, indent):
    lines = ["WeeklyMenuPlan("]
    pad = indent + "  "
    lines.append(f"{pad}titleEn: {dart_str(plan['title'][0])},")
    lines.append(f"{pad}titleMs: {dart_str(plan['title'][1])},")
    lines.append(f"{pad}requirements: const [")
    for en, ms, _, _ in plan["requirements"]:
        lines.append(f"{pad}  MenuText({dart_str(en)}, {dart_str(ms)}),")
    lines.append(f"{pad}],")
    lines.append(f"{pad}requirementValues: const [")
    for _, _, en, ms in plan["requirements"]:
        lines.append(f"{pad}  MenuText({dart_str(en)}, {dart_str(ms)}),")
    lines.append(f"{pad}],")
    lines.append(f"{pad}targets: const [")
    for en, ms, _, _ in plan["targets"]:
        lines.append(f"{pad}  MenuText({dart_str(en)}, {dart_str(ms)}),")
    lines.append(f"{pad}],")
    lines.append(f"{pad}targetValues: const [")
    for _, _, en, ms in plan["targets"]:
        lines.append(f"{pad}  MenuText({dart_str(en)}, {dart_str(ms)}),")
    lines.append(f"{pad}],")
    lines.append(f"{pad}daysEn: const [{', '.join(dart_str(d) for d in plan['days'])}],")
    lines.append(f"{pad}daysMs: const [{', '.join(dart_str(d) for d in plan['days_ms'])}],")
    lines.append(f"{pad}meals: const [")
    for meal in plan["meals"]:
        lines.append(f"{pad}  MenuMeal(")
        lines.append(f"{pad}    labelEn: {dart_str(meal['en'])},")
        lines.append(f"{pad}    labelMs: {dart_str(meal['ms'])},")
        lines.append(f"{pad}    days: [")
        for day in meal["days"]:
            lines.append(f"{pad}      [")
            for name, name_ms, portion, portion_ms, code, code_ms in day:
                lines.append(f"{pad}        MenuLine(")
                lines.append(f"{pad}          nameEn: {dart_str(name)},")
                lines.append(f"{pad}          nameMs: {dart_str(name_ms)},")
                lines.append(f"{pad}          portionEn: {dart_str(portion)},")
                lines.append(f"{pad}          portionMs: {dart_str(portion_ms)},")
                lines.append(f"{pad}          codeEn: {dart_str(code)},")
                lines.append(f"{pad}          codeMs: {dart_str(code_ms)},")
                lines.append(f"{pad}        ),")
            lines.append(f"{pad}      ],")
        lines.append(f"{pad}    ],")
        lines.append(f"{pad}  ),")
    lines.append(f"{pad}],")
    lines.append(f"{pad}scores: const [")
    for row in plan["scores"]:
        name, name_ms, target, target_ms, days, days_ms, score, score_ms = row
        lines.append(f"{pad}  MenuScoreRow(")
        lines.append(f"{pad}    nameEn: {dart_str(name)},")
        lines.append(f"{pad}    nameMs: {dart_str(name_ms)},")
        lines.append(f"{pad}    targetEn: {dart_str(target)},")
        lines.append(f"{pad}    targetMs: {dart_str(target_ms)},")
        lines.append(f"{pad}    daysEn: [{', '.join(dart_str(d) for d in days)}],")
        lines.append(f"{pad}    daysMs: [{', '.join(dart_str(d) for d in days_ms)}],")
        lines.append(f"{pad}    scoreEn: {dart_str(score)},")
        lines.append(f"{pad}    scoreMs: {dart_str(score_ms)},")
        lines.append(f"{pad}  ),")
    lines.append(f"{pad}],")
    lines.append(f"{pad}notes: const [")
    for en, ms, _, _ in plan["notes"]:
        lines.append(f"{pad}  MenuText({dart_str(en)}, {dart_str(ms)}),")
    lines.append(f"{pad}],")
    lines.append(f"{pad}noteValues: const [")
    for _, _, en, ms in plan["notes"]:
        lines.append(f"{pad}  MenuText({dart_str(en)}, {dart_str(ms)}),")
    lines.append(f"{pad}],")
    lines.append(f"{pad}scoreLabelEn: {dart_str(plan['score_label'][0])},")
    lines.append(f"{pad}scoreLabelMs: {dart_str(plan['score_label'][1])},")
    lines.append(f"{indent})")
    return "\n".join(lines)


if __name__ == "__main__":
    main()
