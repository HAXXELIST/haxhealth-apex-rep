import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/food_item.dart';
import '../models/exercise.dart';

class DataLoader {
  static Future<List<FoodItem>> loadFoods() async {
    final raw = await rootBundle.loadString('assets/data/foods.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => FoodItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<List<Exercise>> loadExercises() async {
    final raw = await rootBundle.loadString('assets/data/exercises.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Exercise.fromJson(e as Map<String, dynamic>)).toList();
  }
}
