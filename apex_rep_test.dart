import 'package:flutter_test/flutter_test.dart';
import 'package:haxhealth_apex_rep/models/exercise.dart';
import 'package:haxhealth_apex_rep/models/user_profile.dart';
import 'package:haxhealth_apex_rep/models/food_item.dart';

void main() {
  test('Multi-muscle matching works for compound exercises', () {
    const ex = Exercise(
      id: 'fd_lever_chest',
      name: 'Lever Chest Press',
      tamil: '',
      muscle: 'Chest',
      secondaryMuscles: ['Shoulders', 'Arms'],
      equip: 'Machine',
      diff: 'Beginner',
      kcalPerMin: 7,
      recommendedSets: '3x10',
      youtubeId: '2D9YRYUOxGo',
      steps: [],
    );
    expect(ex.matchesAll({'Chest', 'Arms'}), isTrue);
    expect(ex.matchesAll({'Chest', 'Legs'}), isFalse);
    expect(ex.matchesAny({'Chest', 'Legs'}), isTrue);
  });

  test('Epley 1RM and stride length compute accurately', () {
    expect(WorkoutLog.calculateEpley1RM(18, 10), closeTo(24.0, 0.01));
    const p = UserProfile(heightCm: 177, weightKg: 78, age: 15, goal: 'cut');
    expect(p.strideMeters, closeTo(0.7345, 0.001));
    expect(p.dailyCalorieTarget, greaterThan(1800));
  });

  test('Food macro scaling works', () {
    const f = FoodItem(
      id: 'pb', name: 'PB', tamilName: '', category: 'Weight Gain',
      kcalPer100g: 588, proteinPer100g: 25, carbsPer100g: 20, fatPer100g: 50, fiberPer100g: 6,
      units: [FoodUnit(label: '100g', grams: 100)],
    );
    expect(f.macrosForGrams(50)['kcal'], closeTo(294.0, 0.1));
  });
}
