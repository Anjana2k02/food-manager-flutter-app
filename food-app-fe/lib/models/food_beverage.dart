class FoodBeverage {
  final int id;
  final String name;
  final DateTime createdAt;

  FoodBeverage({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FoodBeverage.fromJson(Map<String, dynamic> json) {
    return FoodBeverage(
      id: json['id'] is String ? int.parse(json['id']) : json['id'],
      name: json['name'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  FoodBeverage copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
  }) {
    return FoodBeverage(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
