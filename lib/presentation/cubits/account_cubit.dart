import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';

abstract class AccountState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AccountInitial extends AccountState {}

class AccountLoading extends AccountState {}

class AccountLoaded extends AccountState {
  final List<Account> accounts;
  AccountLoaded(this.accounts);
  @override
  List<Object?> get props => [accounts];
}

class AccountError extends AccountState {
  final String message;
  AccountError(this.message);
  @override
  List<Object?> get props => [message];
}

class AccountCubit extends Cubit<AccountState> {
  final AccountRepository repository;

  AccountCubit(this.repository) : super(AccountInitial());

  Future<void> loadAccounts() async {
    emit(AccountLoading());
    try {
      final accounts = await repository.getAllAccounts();
      emit(AccountLoaded(accounts));
    } catch (e) {
      emit(AccountError(e.toString()));
    }
  }

  Future<void> addAccount(Account account) async {
    try {
      await repository.addAccount(account);
      loadAccounts();
    } catch (e) {
      emit(AccountError(e.toString()));
    }
  }

  Future<void> updateAccount(Account account) async {
    try {
      await repository.updateAccount(account);
      loadAccounts();
    } catch (e) {
      emit(AccountError(e.toString()));
    }
  }

  Future<void> deleteAccount(String id) async {
    try {
      await repository.deleteAccount(id);
      loadAccounts();
    } catch (e) {
      emit(AccountError(e.toString()));
    }
  }
}
