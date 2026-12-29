class FoodUnit {
  final String label;
  final double grams;

  const FoodUnit({required this.label, required this.grams});

  factory FoodUnit.fromJson(Map<String, dynamic> json) => FoodUnit(
        label: (json['label'] ?? 'Gram (g)').toString(),
        grams: (json['grams'] as num?)?.toDouble() ?? 1.0,
      );
}

class FoodItem {
  final String id;
  final String name;
  final String tamilName;
  final String category;
  final String source;
  final double kcalPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final List<FoodUnit> units;

  const FoodItem({
    required this.id,
    required this.name,
    required this.tamilName,
    required this.category,
    this.source = 'HaxHealth Local (Indian/Tamil)',
    required this.kcalPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    required this.fiberPer100g,
    required this.units,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    final p = (json['per100g'] as Map<String, dynamic>?) ?? const {};
    final rawUnits = (json['units'] as List<dynamic>?) ?? const [];
    final parsed = rawUnits
        .map((e) => FoodUnit.fromJson(e as Map<String, dynamic>))
        .toList();
    if (parsed.isEmpty) parsed.add(const FoodUnit(label: '100g', grams: 100));
    return FoodItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      tamilName: (json['tamilName'] ?? '').toString(),
      category: (json['category'] ?? 'Other').toString(),
      source: (json['source'] ?? 'HaxHealth Local (Indian/Tamil)').toString(),
      kcalPer100g: (p['kcal'] as num?)?.toDouble() ?? 0,
      proteinPer100g: (p['p'] as num?)?.toDouble() ?? 0,
      carbsPer100g: (p['c'] as num?)?.toDouble() ?? 0,
      fatPer100g: (p['f'] as num?)?.toDouble() ?? 0,
      fiberPer100g: (p['fib'] as num?)?.toDouble() ?? 0,
      units: parsed,
    );
  }

  Map<String, double> macrosForGrams(double grams) {
    final factor = grams / 100.0;
    return {
      'kcal': kcalPer100g * factor,
      'p': proteinPer100g * factor,
      'c': carbsPer100g * factor,
      'f': fatPer100g * factor,
      'fib': fiberPer100g * factor,
    };
  }
}

class LoggedMeal {
  final String id;
  final String slot;
  final String foodName;
  final String tamilName;
  final double grams;
  final double kcal;
  final double protein;
  final double carbs;
  final double fat;
  final DateTime loggedAt;

  const LoggedMeal({
    required this.id,
    required this.slot,
    required this.foodName,
    required this.tamilName,
    required this.grams,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.loggedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'slot': slot,
        'foodName': foodName,
        'tamilName': tamilName,
        'grams': grams,
        'kcal': kcal,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'loggedAt': loggedAt.toIso8601String(),
      };

  factory LoggedMeal.fromJson(Map<String, dynamic> json) => LoggedMeal(
        id: (json['id'] ?? '').toString(),
        slot: (json['slot'] ?? 'breakfast').toString(),
        foodName: (json['foodName'] ?? '').toString(),
        tamilName: (json['tamilName'] ?? '').toString(),
        grams: (json['grams'] as num?)?.toDouble() ?? 100,
        kcal: (json['kcal'] as num?)?.toDouble() ?? 0,
        protein: (json['protein'] as num?)?.toDouble() ?? 0,
        carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
        fat: (json['fat'] as num?)?.toDouble() ?? 0,
        loggedAt: DateTime.tryParse((json['loggedAt'] ?? '').toString()) ??
            DateTime.now(),
      );
}
