import 'order_item_model.dart';

class OrderRoundModel {
  final int id;
  final int orderId;
  final int roundNumber;
  final double totalAmount;
  final List<OrderItemModel> items;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  OrderRoundModel({
    required this.id,
    required this.orderId,
    required this.roundNumber,
    required this.totalAmount,
    this.items = const [],
    this.createdAt,
    this.updatedAt,
  });

  // From Supabase JSON
  factory OrderRoundModel.fromJson(Map<String, dynamic> json) {
    List<OrderItemModel> items = [];

    if (json['order_items'] != null) {
      items = (json['order_items'] as List)
          .map((item) => OrderItemModel.fromJson(item))
          .toList();
    }

    return OrderRoundModel(
      id: json['id'] as int,
      orderId: json['order_id'] as int,
      roundNumber: json['round_number'] as int,
      totalAmount: (json['total_amount'] as num).toDouble(),
      items: items,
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
      'order_id': orderId,
      'round_number': roundNumber,
      'total_amount': totalAmount,
    };
  }
}
