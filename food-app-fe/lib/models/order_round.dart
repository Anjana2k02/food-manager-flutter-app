import 'order_item.dart';

class OrderRound {
  final int roundNumber;
  final List<OrderItem> items;
  final double roundTotal;

  OrderRound({
    required this.roundNumber,
    required this.items,
    required this.roundTotal,
  });

  Map<String, dynamic> toJson() {
    return {
      'roundNumber': roundNumber,
      'items': items.map((item) => item.toJson()).toList(),
      'roundTotal': roundTotal,
    };
  }

  factory OrderRound.fromJson(Map<String, dynamic> json) {
    return OrderRound(
      roundNumber: json['roundNumber'],
      items: (json['items'] as List)
          .map((item) => OrderItem.fromJson(item))
          .toList(),
      roundTotal: (json['roundTotal'] as num).toDouble(),
    );
  }

  OrderRound copyWith({
    int? roundNumber,
    List<OrderItem>? items,
    double? roundTotal,
  }) {
    return OrderRound(
      roundNumber: roundNumber ?? this.roundNumber,
      items: items ?? this.items,
      roundTotal: roundTotal ?? this.roundTotal,
    );
  }
}
