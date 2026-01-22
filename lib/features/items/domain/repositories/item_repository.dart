import 'package:abdoon/core/database/database_helper.dart';
import 'package:abdoon/features/items/data/models/item_model.dart';

class ItemsRepository {
  final DatabaseHelper _dbHelper;

  ItemsRepository(this._dbHelper);

  Future<List<Item>> getItems() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('items');
    return List.generate(maps.length, (i) => Item.fromMap(maps[i]));
  }

  Future<void> addItem(Item item) async {
    final db = await _dbHelper.database;
    await db.insert('items', item.toMap());
  }

  Future<void> updateItem(Item item) async {
    final db = await _dbHelper.database;
    if (await isItemUsedInBill(item.id)) {
      throw Exception('Cannot edit item used in a bill');
    }
    await db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> deleteItem(String id) async {
    final db = await _dbHelper.database;
    if (await isItemUsedInBill(id)) {
      throw Exception('Cannot delete item used in a bill');
    }
    await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> isItemUsedInBill(String id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'bill_items',
      where: 'item_id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isNotEmpty;
  }
}
