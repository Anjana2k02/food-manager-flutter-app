import 'food_beverage_model.dart';

class ShopFoodBeverageModel {
  final int id;
  final int shopId;
  final int foodBeverageId;
  final double price;
  final FoodBeverageModel? foodBeverage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ShopFoodBeverageModel({
    required this.id,
    required this.shopId,
    required this.foodBeverageId,
    required this.price,
    this.foodBeverage,
    this.createdAt,
    this.updatedAt,
  });

  // From Supabase JSON
  factory ShopFoodBeverageModel.fromJson(Map<String, dynamic> json) {
    FoodBeverageModel? foodBeverage;

    if (json['food_beverages'] != null) {
      foodBeverage = FoodBeverageModel.fromJson(json['food_beverages']);
    }

    return ShopFoodBeverageModel(
      id: json['id'] as int,
      shopId: json['shop_id'] as int,
      foodBeverageId: json['food_beverage_id'] as int,
      price: (json['price'] as num).toDouble(),
      foodBeverage: foodBeverage,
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
      'shop_id': shopId,
      'food_beverage_id': foodBeverageId,
      'price': price,
    };
  }

  String get foodBeverageName => foodBeverage?.name ?? '';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShopFoodBeverageModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
