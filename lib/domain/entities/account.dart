import 'package:equatable/equatable.dart';

class Account extends Equatable {
  final String id;
  final String name;
  final DateTime createdAt;

  const Account({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, name, createdAt];
}
