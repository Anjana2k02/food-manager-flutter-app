import 'order_round_model.dart';
import 'shop_model.dart';

enum OrderType {
  dining,
  takeAway,
  delivery;

  String get displayName {
    switch (this) {
      case OrderType.dining:
        return 'Dining';
      case OrderType.takeAway:
        return 'Take Away';
      case OrderType.delivery:
        return 'Delivery';
    }
  }

  String get dbValue {
    switch (this) {
      case OrderType.dining:
        return 'dining';
      case OrderType.takeAway:
        return 'take_away';
      case OrderType.delivery:
        return 'delivery';
    }
  }

  static OrderType fromString(String? value) {
    switch (value) {
      case 'dining':
        return OrderType.dining;
      case 'take_away':
        return OrderType.takeAway;
      case 'delivery':
        return OrderType.delivery;
      default:
        return OrderType.dining;
    }
  }
}

class OrderModel {
  final int id;
  final int shopId;
  final String? shopName;
  final DateTime orderDate;
  final double totalAmount;
  final OrderType orderType;
  final List<OrderRoundModel> rounds;
  final ShopModel? shop;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  OrderModel({
    required this.id,
    required this.shopId,
    this.shopName,
    required this.orderDate,
    required this.totalAmount,
    this.orderType = OrderType.dining,
    this.rounds = const [],
    this.shop,
    this.createdAt,
    this.updatedAt,
  });

  // From Supabase JSON
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    List<OrderRoundModel> rounds = [];

    if (json['order_rounds'] != null) {
      rounds = (json['order_rounds'] as List)
          .map((item) => OrderRoundModel.fromJson(item))
          .toList();
      // Sort by round number
      rounds.sort((a, b) => a.roundNumber.compareTo(b.roundNumber));
    }

    ShopModel? shop;
    String? shopName;

    if (json['shops'] != null) {
      shop = ShopModel.fromJson(json['shops']);
      shopName = shop.name;
    }

    // Fallbacks if relation not expanded
    shopName ??= json['shop_name'] as String?;
    shopName ??= json['shopName'] as String?;

    return OrderModel(
      id: json['id'] as int,
      shopId: json['shop_id'] as int,
      shopName: shopName,
      orderDate: DateTime.parse(json['order_date']),
      totalAmount: (json['total_amount'] as num).toDouble(),
      orderType: OrderType.fromString(json['order_type'] as String?),
      rounds: rounds,
      shop: shop,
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
      'order_date': orderDate.toIso8601String().split('T')[0],
      'total_amount': totalAmount,
      'order_type': orderType.dbValue,
    };
  }

  OrderModel copyWith({
    int? id,
    int? shopId,
    String? shopName,
    DateTime? orderDate,
    double? totalAmount,
    OrderType? orderType,
    List<OrderRoundModel>? rounds,
    ShopModel? shop,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      orderDate: orderDate ?? this.orderDate,
      totalAmount: totalAmount ?? this.totalAmount,
      orderType: orderType ?? this.orderType,
      rounds: rounds ?? this.rounds,
      shop: shop ?? this.shop,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get order time from createdAt
  String get orderTime {
    if (createdAt == null) return '--:--';
    final hour = createdAt!.hour.toString().padLeft(2, '0');
    final minute = createdAt!.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
