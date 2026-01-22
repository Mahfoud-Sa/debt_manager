import 'package:equatable/equatable.dart';

class Item extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;

  const Item({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
  });

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'],
      name: map['name'],
      description: map['description'] ?? '',
      price: map['price'],
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'description': description, 'price': price};
  }

  @override
  List<Object?> get props => [id, name, description, price];
}
