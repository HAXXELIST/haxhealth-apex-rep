import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _profileKey = 'hax_profile';
  static const _mealsKey = 'hax_meals';
  static const _workoutsKey = 'hax_workouts';
  static const _prsKey = 'apex_prs';
  static const _stepsKey = 'hax_steps_today';
  static const _stepsDateKey = 'hax_steps_date';
  static const _waterKey = 'hax_water_today';

  final SharedPreferences _prefs;
  StorageService(this._prefs);

  static Future<StorageService> init() async =>
      StorageService(await SharedPreferences.getInstance());

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic>? loadProfile() {
    final raw = _prefs.getString(_profileKey);
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> saveProfile(Map<String, dynamic> data) =>
      _prefs.setString(_profileKey, jsonEncode(data));

  List<dynamic> loadMeals() =>
      jsonDecode(_prefs.getString(_mealsKey) ?? '[]') as List<dynamic>;

  Future<void> saveMeals(List<Map<String, dynamic>> meals) =>
      _prefs.setString(_mealsKey, jsonEncode(meals));

  List<dynamic> loadWorkouts() =>
      jsonDecode(_prefs.getString(_workoutsKey) ?? '[]') as List<dynamic>;

  Future<void> saveWorkouts(List<Map<String, dynamic>> workouts) =>
      _prefs.setString(_workoutsKey, jsonEncode(workouts));

  Map<String, double> loadPrs() {
    final decoded =
        jsonDecode(_prefs.getString(_prsKey) ?? '{}') as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, (v as num).toDouble()));
  }

  Future<void> savePrs(Map<String, double> prs) =>
      _prefs.setString(_prsKey, jsonEncode(prs));

  int loadTodaySteps() =>
      _prefs.getString(_stepsDateKey) == _todayKey()
          ? (_prefs.getInt(_stepsKey) ?? 0)
          : 0;

  Future<void> saveTodaySteps(int steps) async {
    await _prefs.setString(_stepsDateKey, _todayKey());
    await _prefs.setInt(_stepsKey, steps);
  }

  int loadTodayWater() =>
      _prefs.getString(_stepsDateKey) == _todayKey()
          ? (_prefs.getInt(_waterKey) ?? 0)
          : 0;

  Future<void> saveTodayWater(int ml) async {
    await _prefs.setString(_stepsDateKey, _todayKey());
    await _prefs.setInt(_waterKey, ml);
  }

  String exportBackupJson() => const JsonEncoder.withIndent('  ').convert({
        'app': 'HaxHealth x Apex Rep v4.0',
        'exportedAt': DateTime.now().toIso8601String(),
        'profile': loadProfile(),
        'meals': loadMeals(),
        'workouts': loadWorkouts(),
        'prs': loadPrs(),
        'stepsToday': loadTodaySteps(),
      });

  Future<void> clearAll() => _prefs.clear();
}
