import '../entities/account.dart';

abstract class AccountRepository {
  Future<List<Account>> getAllAccounts();
  Future<void> addAccount(Account account);
  Future<void> updateAccount(Account account);
  Future<void> deleteAccount(String id);
}
