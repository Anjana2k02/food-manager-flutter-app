import 'order_round.dart';

class Order {
  final String id;
  final String shopId;
  final String shopName;
  final DateTime orderDate;
  final List<OrderRound> rounds;
  final double grandTotal;

  Order({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.orderDate,
    required this.rounds,
    required this.grandTotal,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopId': shopId,
      'shopName': shopName,
      'orderDate': orderDate.toIso8601String(),
      'rounds': rounds.map((round) => round.toJson()).toList(),
      'grandTotal': grandTotal,
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      shopId: json['shopId'],
      shopName: json['shopName'],
      orderDate: DateTime.parse(json['orderDate']),
      rounds: (json['rounds'] as List)
          .map((round) => OrderRound.fromJson(round))
          .toList(),
      grandTotal: (json['grandTotal'] as num).toDouble(),
    );
  }

  Order copyWith({
    String? id,
    String? shopId,
    String? shopName,
    DateTime? orderDate,
    List<OrderRound>? rounds,
    double? grandTotal,
  }) {
    return Order(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      orderDate: orderDate ?? this.orderDate,
      rounds: rounds ?? this.rounds,
      grandTotal: grandTotal ?? this.grandTotal,
    );
  }
}
