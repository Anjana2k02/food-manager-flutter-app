import 'shop_food_beverage_model.dart';

class ShopModel {
  final int id;
  final String name;
  final List<ShopFoodBeverageModel> foodBeverages;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ShopModel({
    required this.id,
    required this.name,
    this.foodBeverages = const [],
    this.createdAt,
    this.updatedAt,
  });

  // From Supabase JSON
  factory ShopModel.fromJson(Map<String, dynamic> json) {
    List<ShopFoodBeverageModel> foodBeverages = [];

    if (json['shop_food_beverages'] != null) {
      foodBeverages = (json['shop_food_beverages'] as List)
          .map((item) => ShopFoodBeverageModel.fromJson(item))
          .toList();
    }

    return ShopModel(
      id: json['id'] as int,
      name: json['name'] as String,
      foodBeverages: foodBeverages,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  // To Supabase JSON (for insert/update)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
    };
  }

  // Copy with
  ShopModel copyWith({
    int? id,
    String? name,
    List<ShopFoodBeverageModel>? foodBeverages,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ShopModel(
      id: id ?? this.id,
      name: name ?? this.name,
      foodBeverages: foodBeverages ?? this.foodBeverages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShopModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
