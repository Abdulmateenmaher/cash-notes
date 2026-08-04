import 'package:flutter/material.dart';
import 'package:cash_notes/features/account_types/domain/entities/account_type_entity.dart';

class AccountTypeModel extends AccountTypeEntity {
  const AccountTypeModel({
    super.id,
    required super.name,
    super.icon = Icons.account_balance_wallet,
    super.color,
    super.isDefault = false,
  });

  factory AccountTypeModel.fromMap(Map<String, dynamic> map) {
    return AccountTypeModel(
      id: map['id'],
      name: map['name'],
      icon: map['icon'] != null ? IconData(map['icon'], fontFamily: 'MaterialIcons') : Icons.account_balance_wallet,
      color: map['color'],
      isDefault: map['is_default'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon.codePoint,
      'color': color,
      'is_default': isDefault ? 1 : 0,
    };
  }

  factory AccountTypeModel.fromEntity(AccountTypeEntity entity) {
    return AccountTypeModel(
      id: entity.id,
      name: entity.name,
      icon: entity.icon,
      color: entity.color,
      isDefault: entity.isDefault,
    );
  }
}