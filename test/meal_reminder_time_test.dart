import 'package:flutter_test/flutter_test.dart';
import 'package:mci_app/services/mymindd_plan_store.dart';

void main() {
  MealReminder reminder({
    String day = 'Every day',
    String time = '8:00 AM',
  }) {
    return MealReminder(
      mealtime: 'Breakfast',
      serving: '1 slice',
      food: 'Wholemeal bread',
      day: day,
      time: time,
    );
  }

  test('every day rings later today when the time has not passed', () {
    final next = reminder().nextOccurrence(DateTime(2026, 11, 9, 7));
    expect(next, DateTime(2026, 11, 9, 8));
  });

  test('every day moves to tomorrow when the time has passed', () {
    final next = reminder().nextOccurrence(DateTime(2026, 11, 9, 8));
    expect(next, DateTime(2026, 11, 10, 8));
  });

  test('a weekday rings on the next matching day', () {
    final monday = reminder(day: 'Monday');
    expect(
      monday.nextOccurrence(DateTime(2026, 11, 8, 9)),
      DateTime(2026, 11, 9, 8),
    );
    expect(
      monday.nextOccurrence(DateTime(2026, 11, 9, 9)),
      DateTime(2026, 11, 16, 8),
    );
  });

  test('afternoon times use the 24-hour clock', () {
    final next = reminder(time: '7:00 PM').nextOccurrence(DateTime(2026, 11, 9, 8));
    expect(next, DateTime(2026, 11, 9, 19));
  });

  test('a time that cannot be read is not scheduled', () {
    expect(reminder(time: 'evening').nextOccurrence(DateTime(2026, 11, 9)), isNull);
  });

  test('the saved sentence stays the feature-note wording', () {
    expect(
      reminder().sentence,
      'During Breakfast, I will have 1 slice of Wholemeal bread.',
    );
  });
}
