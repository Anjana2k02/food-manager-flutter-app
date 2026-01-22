class FoodBeverageModel {
  final int id;
  final String name;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  FoodBeverageModel({
    required this.id,
    required this.name,
    this.createdAt,
    this.updatedAt,
  });

  // From Supabase JSON
  factory FoodBeverageModel.fromJson(Map<String, dynamic> json) {
    return FoodBeverageModel(
      id: json['id'] as int,
      name: json['name'] as String,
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
      'name': name,
    };
  }

  // Copy with
  FoodBeverageModel copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FoodBeverageModel(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
