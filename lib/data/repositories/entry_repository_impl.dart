import '../../core/database/database_helper.dart';
import '../../domain/entities/entry.dart';
import '../../domain/repositories/entry_repository.dart';
import '../models/entry_model.dart';

class EntryRepositoryImpl implements EntryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<List<Entry>> getEntriesByAccountId(String accountId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'entries',
      where: 'account_id = ?',
      whereArgs: [accountId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => EntryModel.fromMap(map)).toList();
  }

  @override
  Future<void> addEntry(Entry entry) async {
    final db = await _dbHelper.database;
    final model = EntryModel.fromEntity(entry);
    await db.insert('entries', model.toMap());
  }

  @override
  Future<void> updateEntry(Entry entry) async {
    final db = await _dbHelper.database;
    final model = EntryModel.fromEntity(entry);
    await db.update(
      'entries',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  @override
  Future<void> deleteEntry(String id) async {
    final db = await _dbHelper.database;
    await db.delete('entries', where: 'id = ?', whereArgs: [id]);
  }
}
