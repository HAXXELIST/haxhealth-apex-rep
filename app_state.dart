import 'package:flutter/foundation.dart';
import '../models/food_item.dart';
import '../models/exercise.dart';
import '../models/user_profile.dart';
import '../services/data_loader.dart';
import '../services/storage_service.dart';
import '../services/step_service.dart';

class AppState extends ChangeNotifier {
  final StorageService _storage;
  final StepService _stepService = StepService();

  bool isLoading = true;
  UserProfile profile = const UserProfile();
  List<FoodItem> allFoods = [];
  List<Exercise> allExercises = [];
  List<LoggedMeal> meals = [];
  List<WorkoutLog> workouts = [];
  Map<String, double> prs = {};

  int stepsToday = 0;
  int waterMlToday = 0;
  DateTime? fastStart;
  int fastTargetHours = 16;

  AppState(this._storage);

  Future<void> init() async {
    final p = _storage.loadProfile();
    if (p != null) profile = UserProfile.fromJson(p);
    meals = _storage
        .loadMeals()
        .map((e) => LoggedMeal.fromJson(e as Map<String, dynamic>))
        .toList();
    workouts = _storage
        .loadWorkouts()
        .map((e) => WorkoutLog.fromJson(e as Map<String, dynamic>))
        .toList();
    prs = _storage.loadPrs();
    stepsToday = _storage.loadTodaySteps();
    waterMlToday = _storage.loadTodayWater();
    allFoods = await DataLoader.loadFoods();
    allExercises = await DataLoader.loadExercises();

    isLoading = false;
    notifyListeners();

    _stepService.startListening(
      currentStoredSteps: stepsToday,
      onStepsUpdated: (s) {
        stepsToday = s;
        _storage.saveTodaySteps(s);
        notifyListeners();
      },
    );
  }

  double get todayDistanceKm => (stepsToday * profile.strideMeters) / 1000.0;
  int get completed400mLaps => ((stepsToday * profile.strideMeters) / 400.0).floor();
  int get estimatedStepKcal => (stepsToday * 0.04).round();
  int get activeMinutes => (stepsToday / 100).round() + (todayWorkouts.length * 12);

  List<LoggedMeal> get todayMeals {
    final now = DateTime.now();
    return meals
        .where((m) =>
            m.loggedAt.year == now.year &&
            m.loggedAt.month == now.month &&
            m.loggedAt.day == now.day)
        .toList();
  }

  List<WorkoutLog> get todayWorkouts {
    final now = DateTime.now();
    return workouts
        .where((w) =>
            w.loggedAt.year == now.year &&
            w.loggedAt.month == now.month &&
            w.loggedAt.day == now.day)
        .toList();
  }

  double get todayKcal => todayMeals.fold(0, (s, m) => s + m.kcal);
  double get todayProtein => todayMeals.fold(0, (s, m) => s + m.protein);
  double get todayCarbs => todayMeals.fold(0, (s, m) => s + m.carbs);
  double get todayFat => todayMeals.fold(0, (s, m) => s + m.fat);

  Future<void> addManualSteps(int delta) async {
    stepsToday = (stepsToday + delta).clamp(0, 200000);
    await _storage.saveTodaySteps(stepsToday);
    notifyListeners();
  }

  Future<void> addWater(int ml) async {
    waterMlToday = (waterMlToday + ml).clamp(0, 10000);
    await _storage.saveTodayWater(waterMlToday);
    notifyListeners();
  }

  Future<void> logMeal(FoodItem food, String slot, double grams) async {
    final m = food.macrosForGrams(grams);
    meals.insert(
      0,
      LoggedMeal(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        slot: slot,
        foodName: food.name,
        tamilName: food.tamilName,
        grams: grams,
        kcal: m['kcal']!,
        protein: m['p']!,
        carbs: m['c']!,
        fat: m['f']!,
        loggedAt: DateTime.now(),
      ),
    );
    await _storage.saveMeals(meals.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  Future<bool> logWorkout({
    required Exercise exercise,
    required int sets,
    required int reps,
    required double weightKg,
    required int rpe,
  }) async {
    final oneRm = WorkoutLog.calculateEpley1RM(weightKg, reps);
    final vol = WorkoutLog.calculateVolume(sets, reps, weightKg);
    final isNewPr = oneRm > 0 && oneRm > (prs[exercise.id] ?? 0);
    if (isNewPr) {
      prs[exercise.id] = oneRm;
      await _storage.savePrs(prs);
    }
    workouts.insert(
      0,
      WorkoutLog(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        exerciseId: exercise.id,
        exerciseName: exercise.name,
        sets: sets,
        reps: reps,
        weightKg: weightKg,
        rpe: rpe.clamp(1, 10),
        epley1RM: oneRm,
        volumeKg: vol,
        isNewPr: isNewPr,
        loggedAt: DateTime.now(),
      ),
    );
    await _storage.saveWorkouts(workouts.map((e) => e.toJson()).toList());
    notifyListeners();
    return isNewPr;
  }

  void startFast(int hours) {
    fastTargetHours = hours;
    fastStart = DateTime.now();
    notifyListeners();
  }

  void endFast() {
    fastStart = null;
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile updated) async {
    profile = updated;
    await _storage.saveProfile(updated.toJson());
    notifyListeners();
  }

  String exportBackupJson() => _storage.exportBackupJson();

  Future<void> resetAllData() async {
    await _storage.clearAll();
    profile = const UserProfile();
    meals = [];
    workouts = [];
    prs = {};
    stepsToday = 0;
    waterMlToday = 0;
    fastStart = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _stepService.dispose();
    super.dispose();
  }
}
