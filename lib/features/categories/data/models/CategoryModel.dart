
import '../../domain/entities/CategoryEntity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    super.id,
    required super.name,
    required super.icon,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name'].toString(),
      icon: map['icon']!.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
      };

  factory CategoryModel.fromDb(Map<String, dynamic> map) => CategoryModel(
        id: map['id'],
        name: map['name'],
        icon: map['icon'],
      );

  Map<String, dynamic> toDb() => {
        'id': id,
        'name': name,
        'icon': icon,
      };
}
