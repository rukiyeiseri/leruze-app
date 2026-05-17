import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_constants.dart';
import '../model/boycott_brand_model.dart';

class BoycottService {
  Future<List<BoycottBrand>> loadBrands() async {
    final jsonString =
        await rootBundle.loadString(AppConstants.boycottDataPath);
    final List<dynamic> jsonList =
        json.decode(jsonString) as List<dynamic>;
    final brands = jsonList
        .map((e) => BoycottBrand.fromJson(e as Map<String, dynamic>))
        .where((b) => b.brandName.isNotEmpty)
        .toList();

    // Deduplicate by brandName (case-insensitive)
    final seen = <String>{};
    return brands
        .where((b) => seen.add(b.brandName.toLowerCase()))
        .toList();
  }

  List<String> extractCategories(List<BoycottBrand> brands) {
    final categories = brands.map((b) => b.category).toSet().toList()
      ..sort();
    return ['Tümü', ...categories];
  }
}
