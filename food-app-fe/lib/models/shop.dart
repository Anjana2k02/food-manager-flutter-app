import 'shop_item.dart';

class Shop {
  final int id;
  final String name;
  final List<ShopItem> items;
  final DateTime createdAt;

  Shop({
    required this.id,
    required this.name,
    required this.items,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'items': items.map((item) => item.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: json['id'] is String ? int.parse(json['id']) : json['id'],
      name: json['name'],
      items: (json['items'] as List)
          .map((item) => ShopItem.fromJson(item))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Shop copyWith({
    int? id,
    String? name,
    List<ShopItem>? items,
    DateTime? createdAt,
  }) {
    return Shop(
      id: id ?? this.id,
      name: name ?? this.name,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
