import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/entry.dart';
import '../../domain/repositories/entry_repository.dart';

abstract class EntryState extends Equatable {
  @override
  List<Object?> get props => [];
}

class EntryInitial extends EntryState {}

class EntryLoading extends EntryState {}

class EntryLoaded extends EntryState {
  final List<Entry> entries;
  final double totalBalance;
  EntryLoaded(this.entries, this.totalBalance);
  @override
  List<Object?> get props => [entries, totalBalance];
}

class EntryError extends EntryState {
  final String message;
  EntryError(this.message);
  @override
  List<Object?> get props => [message];
}

class EntryCubit extends Cubit<EntryState> {
  final EntryRepository repository;

  EntryCubit(this.repository) : super(EntryInitial());

  Future<void> loadEntries(String accountId) async {
    emit(EntryLoading());
    try {
      final entries = await repository.getEntriesByAccountId(accountId);
      double total = 0;
      for (var entry in entries) {
        if (entry.type == EntryType.credit) {
          total += entry.amount;
        } else {
          total -= entry.amount;
        }
      }
      emit(EntryLoaded(entries, total));
    } catch (e) {
      emit(EntryError(e.toString()));
    }
  }

  Future<void> addEntry(Entry entry) async {
    try {
      await repository.addEntry(entry);
      loadEntries(entry.accountId);
    } catch (e) {
      emit(EntryError(e.toString()));
    }
  }

  Future<void> updateEntry(Entry entry) async {
    try {
      await repository.updateEntry(entry);
      loadEntries(entry.accountId);
    } catch (e) {
      emit(EntryError(e.toString()));
    }
  }

  Future<void> deleteEntry(String id, String accountId) async {
    try {
      await repository.deleteEntry(id);
      loadEntries(accountId);
    } catch (e) {
      emit(EntryError(e.toString()));
    }
  }
}
