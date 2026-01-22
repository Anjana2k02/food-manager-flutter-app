class ShopItem {
  final int foodBeverageId;
  final String name;
  final double price;

  ShopItem({
    required this.foodBeverageId,
    required this.name,
    required this.price,
  });

  Map<String, dynamic> toJson() {
    return {
      'foodBeverageId': foodBeverageId,
      'name': name,
      'price': price,
    };
  }

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      foodBeverageId: json['foodBeverageId'] is String
          ? int.parse(json['foodBeverageId'])
          : json['foodBeverageId'],
      name: json['name'],
      price: (json['price'] as num).toDouble(),
    );
  }

  ShopItem copyWith({
    int? foodBeverageId,
    String? name,
    double? price,
  }) {
    return ShopItem(
      foodBeverageId: foodBeverageId ?? this.foodBeverageId,
      name: name ?? this.name,
      price: price ?? this.price,
    );
  }
}
