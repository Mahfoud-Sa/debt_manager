import '../../core/database/database_helper.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../models/account_model.dart';

class AccountRepositoryImpl implements AccountRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<List<Account>> getAllAccounts() async {
    final db = await _dbHelper.database;
    final maps = await db.query('accounts', orderBy: 'created_at DESC');
    return maps.map((map) => AccountModel.fromMap(map)).toList();
  }

  @override
  Future<void> addAccount(Account account) async {
    final db = await _dbHelper.database;
    final model = AccountModel.fromEntity(account);
    await db.insert('accounts', model.toMap());
  }

  @override
  Future<void> updateAccount(Account account) async {
    final db = await _dbHelper.database;
    final model = AccountModel.fromEntity(account);
    await db.update(
      'accounts',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  @override
  Future<void> deleteAccount(String id) async {
    final db = await _dbHelper.database;
    await db.delete('accounts', where: 'id = ?', whereArgs: [id]);
  }
}
