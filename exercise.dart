class Exercise {
  final String id;
  final String name;
  final String tamil;
  final String muscle;
  final List<String> secondaryMuscles;
  final String equip;
  final String diff;
  final double kcalPerMin;
  final String recommendedSets;
  final String? youtubeId;
  final List<String> steps;
  final String source;

  const Exercise({
    required this.id,
    required this.name,
    required this.tamil,
    required this.muscle,
    this.secondaryMuscles = const [],
    required this.equip,
    required this.diff,
    required this.kcalPerMin,
    required this.recommendedSets,
    this.youtubeId,
    required this.steps,
    this.source = 'HaxHealth Studio',
  });

  List<String> get allMuscles => [muscle, ...secondaryMuscles];

  bool matchesAny(Set<String> selected) {
    if (selected.isEmpty) return true;
    final lowerAll = allMuscles.map((m) => m.toLowerCase()).toList();
    return selected.any((sel) => lowerAll.any((m) => m.contains(sel.toLowerCase())));
  }

  bool matchesAll(Set<String> selected) {
    if (selected.isEmpty) return true;
    final lowerAll = allMuscles.map((m) => m.toLowerCase()).toList();
    return selected.every((sel) => lowerAll.any((m) => m.contains(sel.toLowerCase())));
  }

  factory Exercise.fromJson(Map<String, dynamic> json) {
    final rawSteps = (json['steps'] as List<dynamic>?) ?? const [];
    final rawSec = (json['secondaryMuscles'] as List<dynamic>?) ?? const [];
    return Exercise(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      tamil: (json['tamil'] ?? '').toString(),
      muscle: (json['muscle'] ?? 'General').toString(),
      secondaryMuscles: rawSec.map((e) => e.toString()).toList(),
      equip: (json['equip'] ?? 'Bodyweight').toString(),
      diff: (json['diff'] ?? 'Beginner').toString(),
      kcalPerMin: (json['kcalPerMin'] as num?)?.toDouble() ?? 6.0,
      recommendedSets: (json['sets'] ?? '3 × 10').toString(),
      youtubeId: json['youtubeId']?.toString(),
      steps: rawSteps.map((e) => e.toString()).toList(),
      source: (json['source'] ?? 'HaxHealth Studio').toString(),
    );
  }
}

class WorkoutLog {
  final String id;
  final String exerciseId;
  final String exerciseName;
  final int sets;
  final int reps;
  final double weightKg;
  final int rpe;
  final double epley1RM;
  final double volumeKg;
  final bool isNewPr;
  final DateTime loggedAt;

  const WorkoutLog({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.sets,
    required this.reps,
    required this.weightKg,
    required this.rpe,
    required this.epley1RM,
    required this.volumeKg,
    required this.isNewPr,
    required this.loggedAt,
  });

  static double calculateEpley1RM(double weightKg, int reps) {
    if (weightKg <= 0 || reps <= 0) return 0;
    if (reps == 1) return weightKg;
    return weightKg * (1.0 + (reps / 30.0));
  }

  static double calculateVolume(int sets, int reps, double weightKg) =>
      sets * reps * (weightKg > 0 ? weightKg : 1.0);

  Map<String, dynamic> toJson() => {
        'id': id,
        'exerciseId': exerciseId,
        'exerciseName': exerciseName,
        'sets': sets,
        'reps': reps,
        'weightKg': weightKg,
        'rpe': rpe,
        'epley1RM': epley1RM,
        'volumeKg': volumeKg,
        'isNewPr': isNewPr,
        'loggedAt': loggedAt.toIso8601String(),
      };

  factory WorkoutLog.fromJson(Map<String, dynamic> json) => WorkoutLog(
        id: (json['id'] ?? '').toString(),
        exerciseId: (json['exerciseId'] ?? '').toString(),
        exerciseName: (json['exerciseName'] ?? '').toString(),
        sets: (json['sets'] as num?)?.toInt() ?? 3,
        reps: (json['reps'] as num?)?.toInt() ?? 10,
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0,
        rpe: (json['rpe'] as num?)?.toInt() ?? 7,
        epley1RM: (json['epley1RM'] as num?)?.toDouble() ?? 0,
        volumeKg: (json['volumeKg'] as num?)?.toDouble() ?? 0,
        isNewPr: json['isNewPr'] == true,
        loggedAt: DateTime.tryParse((json['loggedAt'] ?? '').toString()) ??
            DateTime.now(),
      );
}
