import 'package:equatable/equatable.dart';
import 'package:abdoon/features/items/data/models/item_model.dart';

enum BillType { credit, debit }

class Bill extends Equatable {
  final String id;
  final String name;
  final BillType type;
  final double totalPrice;
  final DateTime createdAt;
  final List<Item> items;

  const Bill({
    required this.id,
    required this.name,
    required this.type,
    required this.totalPrice,
    required this.createdAt,
    required this.items,
  });

  factory Bill.fromMap(Map<String, dynamic> map, List<Item> items) {
    return Bill(
      id: map['id'],
      name: map['name'],
      type: map['type'] == 'credit' ? BillType.credit : BillType.debit,
      totalPrice: map['total_price'],
      createdAt: DateTime.parse(map['created_at']),
      items: items,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'total_price': totalPrice,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, name, type, totalPrice, createdAt, items];
}
