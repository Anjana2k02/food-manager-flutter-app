class OrderItem {
  final int foodBeverageId;
  final String name;
  final int quantity;
  final double price;
  final double total;

  OrderItem({
    required this.foodBeverageId,
    required this.name,
    required this.quantity,
    required this.price,
    required this.total,
  });

  Map<String, dynamic> toJson() {
    return {
      'foodBeverageId': foodBeverageId,
      'name': name,
      'quantity': quantity,
      'price': price,
      'total': total,
    };
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      foodBeverageId: json['foodBeverageId'] is String
          ? int.parse(json['foodBeverageId'])
          : json['foodBeverageId'],
      name: json['name'],
      quantity: json['quantity'],
      price: (json['price'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
    );
  }

  OrderItem copyWith({
    int? foodBeverageId,
    String? name,
    int? quantity,
    double? price,
    double? total,
  }) {
    return OrderItem(
      foodBeverageId: foodBeverageId ?? this.foodBeverageId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      total: total ?? this.total,
    );
  }
}
