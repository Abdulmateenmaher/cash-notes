import 'package:equatable/equatable.dart';

class ContactTransactionParams extends Equatable {
  final int id;
  final double amount;
  final String? description;
  final String? imagePath;

  const ContactTransactionParams({
    required this.id,
    required this.amount,
    this.description,
    this.imagePath,
  });

  @override
  List<Object?> get props => [id, amount, description ?? '', imagePath ?? ''];
}