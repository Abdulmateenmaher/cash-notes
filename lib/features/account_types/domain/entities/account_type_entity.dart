import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class AccountTypeEntity extends Equatable {
  final int? id;
  final String name;
  final IconData icon;
  final String? color;
  final bool isDefault;
  final String transactionType;

  const AccountTypeEntity({
    this.id,
    required this.name,
    this.icon = Icons.account_balance_wallet,
    this.color,
    this.isDefault = false,
    this.transactionType = 'both',
  });

  @override
  List<Object?> get props => [id, name, icon, color, isDefault, transactionType];
}