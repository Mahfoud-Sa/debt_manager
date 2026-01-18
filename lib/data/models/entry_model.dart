import '../../domain/entities/entry.dart';

class EntryModel extends Entry {
  const EntryModel({
    required super.id,
    required super.accountId,
    required super.amount,
    required super.type,
    required super.notes,
    required super.createdAt,
  });

  factory EntryModel.fromMap(Map<String, dynamic> map) {
    return EntryModel(
      id: map['id'],
      accountId: map['account_id'],
      amount: map['amount'],
      type: map['type'] == 'debt' ? EntryType.debt : EntryType.credit,
      notes: map['notes'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'account_id': accountId,
      'amount': amount,
      'type': type == EntryType.debt ? 'debt' : 'credit',
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory EntryModel.fromEntity(Entry entry) {
    return EntryModel(
      id: entry.id,
      accountId: entry.accountId,
      amount: entry.amount,
      type: entry.type,
      notes: entry.notes,
      createdAt: entry.createdAt,
    );
  }
}
