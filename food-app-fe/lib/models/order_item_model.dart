import 'food_beverage_model.dart';

class OrderItemModel {
  final int id;
  final int orderRoundId;
  final int foodBeverageId;
  final String? foodBeverageName;
  final int quantity;
  final int? soldQty;
  final double price;
  final double totalAmount;
  final FoodBeverageModel? foodBeverage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  OrderItemModel({
    required this.id,
    required this.orderRoundId,
    required this.foodBeverageId,
    this.foodBeverageName,
    required this.quantity,
    this.soldQty,
    required this.price,
    required this.totalAmount,
    this.foodBeverage,
    this.createdAt,
    this.updatedAt,
  });

  // From Supabase JSON
  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    FoodBeverageModel? foodBeverage;
    String? foodBeverageName;

    if (json['food_beverages'] != null) {
      foodBeverage = FoodBeverageModel.fromJson(json['food_beverages']);
      foodBeverageName = foodBeverage.name;
    }

    return OrderItemModel(
      id: json['id'] as int,
      orderRoundId: json['order_round_id'] as int,
      foodBeverageId: json['food_beverage_id'] as int,
      foodBeverageName: foodBeverageName,
      quantity: json['quantity'] as int,
        soldQty: json['sold_qty'] as int?,
      price: (json['price'] as num).toDouble(),
      totalAmount: (json['total_amount'] as num).toDouble(),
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
      'order_round_id': orderRoundId,
      'food_beverage_id': foodBeverageId,
      'quantity': quantity,
      'sold_qty': soldQty,
      'price': price,
      'total_amount': totalAmount,
    };
  }

  String get name => foodBeverageName ?? foodBeverage?.name ?? '';
}
