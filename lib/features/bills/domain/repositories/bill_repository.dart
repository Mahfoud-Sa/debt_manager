import 'package:abdoon/core/database/database_helper.dart';
import 'package:abdoon/features/bills/data/models/bill_model.dart';
import 'package:abdoon/features/items/data/models/item_model.dart';

class BillRepository {
  final DatabaseHelper _dbHelper;

  BillRepository(this._dbHelper);

  Future<List<Bill>> getBills() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> billMaps = await db.query(
      'bills',
      orderBy: 'created_at DESC',
    );

    List<Bill> bills = [];
    for (var billMap in billMaps) {
      final List<Map<String, dynamic>> itemMaps = await db.rawQuery(
        '''
        SELECT items.* FROM items
        INNER JOIN bill_items ON items.id = bill_items.item_id
        WHERE bill_items.bill_id = ?
      ''',
        [billMap['id']],
      );

      final items = List.generate(
        itemMaps.length,
        (i) => Item.fromMap(itemMaps[i]),
      );
      bills.add(Bill.fromMap(billMap, items));
    }
    return bills;
  }

  Future<void> createBill(Bill bill) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.insert('bills', bill.toMap());
      for (var item in bill.items) {
        await txn.insert('bill_items', {
          'bill_id': bill.id,
          'item_id': item.id,
        });
      }
    });
  }
}
