import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final int? id;
  final String name;
  final String icon; // Assuming icon is a string, e.g., for an icon code or asset path

  const CategoryEntity({
    this.id,
    required this.name,
    required this.icon,
  });

  @override
  List<Object?> get props => [id, name, icon];

  // Optional: Add copyWith method for easier updates
  CategoryEntity copyWith({
    int? id,
    String? name,
    String? icon,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
    );
  }
}
