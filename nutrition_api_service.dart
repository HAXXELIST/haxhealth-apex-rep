import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_item.dart';

class NutritionApiService {
  static const _userAgent = 'HaxHealthApexRep/4.0 (github.com/haxxel)';

  static Future<List<FoodItem>> searchUsda(String query,
      {String apiKey = 'DEMO_KEY'}) async {
    final uri = Uri.https('api.nal.usda.gov', '/fdc/v1/foods/search', {
      'query': query.trim(),
      'pageSize': '25',
      'api_key': apiKey.trim().isEmpty ? 'DEMO_KEY' : apiKey.trim(),
    });
    final resp = await http.get(uri, headers: {'User-Agent': _userAgent});
    if (resp.statusCode != 200) throw Exception('USDA error ${resp.statusCode}');
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final foods = (data['foods'] as List<dynamic>?) ?? const [];
    return foods.map((raw) {
      final f = raw as Map<String, dynamic>;
      final nutrients = (f['foodNutrients'] as List<dynamic>?) ?? const [];
      double getN(int id) {
        for (final n in nutrients) {
          final m = n as Map<String, dynamic>;
          if (m['nutrientId'] == id) return (m['value'] as num?)?.toDouble() ?? 0;
        }
        return 0;
      }

      return FoodItem(
        id: 'usda_${f['fdcId']}',
        name: (f['description'] ?? 'Food').toString(),
        tamilName: (f['brandOwner'] ?? 'USDA Verified').toString(),
        category: (f['foodCategory'] ?? 'International').toString(),
        source: 'USDA FDC (CC0 1.0)',
        kcalPer100g: getN(1008),
        proteinPer100g: getN(1003),
        fatPer100g: getN(1004),
        carbsPer100g: getN(1005),
        fiberPer100g: getN(1079),
        units: const [
          FoodUnit(label: '100g', grams: 100),
          FoodUnit(label: 'Serving (50g)', grams: 50),
        ],
      );
    }).toList();
  }

  static Future<List<FoodItem>> searchOpenFoodFacts(String query) async {
    final uri = Uri.https('world.openfoodfacts.org', '/cgi/search.pl', {
      'search_terms': query.trim(),
      'search_simple': '1',
      'action': 'process',
      'json': '1',
      'page_size': '25',
      'fields': 'code,product_name,brands,nutriments',
    });
    final resp = await http.get(uri, headers: {'User-Agent': _userAgent});
    if (resp.statusCode != 200) throw Exception('OFF error ${resp.statusCode}');
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final products = (data['products'] as List<dynamic>?) ?? const [];
    return products
        .map((raw) {
          final p = raw as Map<String, dynamic>;
          final n = (p['nutriments'] as Map<String, dynamic>?) ?? const {};
          final name = (p['product_name'] ?? '').toString().trim();
          if (name.isEmpty) return null;
          return FoodItem(
            id: 'off_${p['code']}',
            name: name,
            tamilName: (p['brands'] ?? 'Open Food Facts').toString(),
            category: 'Global / India Packaged',
            source: 'Open Food Facts (ODbL)',
            kcalPer100g: (n['energy-kcal_100g'] as num?)?.toDouble() ?? 0,
            proteinPer100g: (n['proteins_100g'] as num?)?.toDouble() ?? 0,
            carbsPer100g: (n['carbohydrates_100g'] as num?)?.toDouble() ?? 0,
            fatPer100g: (n['fat_100g'] as num?)?.toDouble() ?? 0,
            fiberPer100g: (n['fiber_100g'] as num?)?.toDouble() ?? 0,
            units: const [
              FoodUnit(label: '100g', grams: 100),
              FoodUnit(label: 'Serving (30g)', grams: 30),
            ],
          );
        })
        .whereType<FoodItem>()
        .toList();
  }
}
