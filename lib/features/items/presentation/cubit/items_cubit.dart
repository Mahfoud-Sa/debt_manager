import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:abdoon/features/items/data/models/item_model.dart';
import 'package:abdoon/features/items/domain/repositories/item_repository.dart';

abstract class ItemsState extends Equatable {
  const ItemsState();

  @override
  List<Object?> get props => [];
}

class ItemsInitial extends ItemsState {}

class ItemsLoading extends ItemsState {}

class ItemsLoaded extends ItemsState {
  final List<Item> items;

  const ItemsLoaded(this.items);

  @override
  List<Object?> get props => [items];
}

class ItemsError extends ItemsState {
  final String message;

  const ItemsError(this.message);

  @override
  List<Object?> get props => [message];
}

class ItemsCubit extends Cubit<ItemsState> {
  final ItemsRepository _repository;

  ItemsCubit(this._repository) : super(ItemsInitial());

  Future<void> loadItems() async {
    emit(ItemsLoading());
    try {
      final items = await _repository.getItems();
      emit(ItemsLoaded(items));
    } catch (e) {
      emit(ItemsError(e.toString()));
    }
  }

  Future<void> addItem(Item item) async {
    try {
      await _repository.addItem(item);
      loadItems();
    } catch (e) {
      emit(ItemsError(e.toString()));
    }
  }

  Future<void> updateItem(Item item) async {
    try {
      await _repository.updateItem(item);
      loadItems();
    } catch (e) {
      emit(ItemsError(e.toString()));
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      await _repository.deleteItem(id);
      loadItems();
    } catch (e) {
      emit(ItemsError(e.toString()));
    }
  }
}
