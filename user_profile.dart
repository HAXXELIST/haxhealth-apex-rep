class UserProfile {
  final String name;
  final String gender;
  final int age;
  final double heightCm;
  final double weightKg;
  final String goal;
  final int stepGoal;
  final int waterGoalMl;
  final String usdaApiKey;

  const UserProfile({
    this.name = 'Haxxel',
    this.gender = 'male',
    this.age = 15,
    this.heightCm = 177,
    this.weightKg = 78,
    this.goal = 'cut',
    this.stepGoal = 8000,
    this.waterGoalMl = 3000,
    this.usdaApiKey = 'DEMO_KEY',
  });

  double get strideMeters => (heightCm * 0.415) / 100.0;
  double get bmr {
    final base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
    return gender == 'female' ? base - 161 : base + 5;
  }

  double get tdee => bmr * 1.55;

  int get dailyCalorieTarget {
    if (goal == 'cut') return (tdee - 350).round().clamp(1400, 4500);
    if (goal == 'bulk') return (tdee + 300).round().clamp(1600, 5000);
    return tdee.round();
  }

  int get proteinTargetG => (weightKg * (goal == 'cut' ? 1.8 : 1.6)).round();
  int get fatTargetG => ((dailyCalorieTarget * 0.25) / 9).round();
  int get carbsTargetG =>
      ((dailyCalorieTarget - (proteinTargetG * 4) - (fatTargetG * 9)) / 4)
          .round()
          .clamp(80, 600);

  UserProfile copyWith({
    String? name,
    double? heightCm,
    double? weightKg,
    int? age,
    String? goal,
    String? usdaApiKey,
  }) =>
      UserProfile(
        name: name ?? this.name,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
        age: age ?? this.age,
        goal: goal ?? this.goal,
        usdaApiKey: usdaApiKey ?? this.usdaApiKey,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'gender': gender,
        'age': age,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'goal': goal,
        'stepGoal': stepGoal,
        'waterGoalMl': waterGoalMl,
        'usdaApiKey': usdaApiKey,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: (json['name'] ?? 'Haxxel').toString(),
        gender: (json['gender'] ?? 'male').toString(),
        age: (json['age'] as num?)?.toInt() ?? 15,
        heightCm: (json['heightCm'] as num?)?.toDouble() ?? 177,
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 78,
        goal: (json['goal'] ?? 'cut').toString(),
        stepGoal: (json['stepGoal'] as num?)?.toInt() ?? 8000,
        waterGoalMl: (json['waterGoalMl'] as num?)?.toInt() ?? 3000,
        usdaApiKey: (json['usdaApiKey'] ?? 'DEMO_KEY').toString(),
      );
}
