import 'package:equatable/equatable.dart';

enum EntryType { debt, credit }

class Entry extends Equatable {
  final String id;
  final String accountId;
  final double amount;
  final EntryType type;
  final String notes;
  final DateTime createdAt;

  const Entry({
    required this.id,
    required this.accountId,
    required this.amount,
    required this.type,
    required this.notes,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, accountId, amount, type, notes, createdAt];
}
