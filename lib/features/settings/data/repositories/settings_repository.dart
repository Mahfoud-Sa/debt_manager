import 'package:abdoon/core/database/database_helper.dart';
import 'package:abdoon/features/settings/data/models/settings_model.dart';

class SettingsRepository {
  final DatabaseHelper _dbHelper;

  SettingsRepository(this._dbHelper);

  Future<Settings> getSettings() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'settings',
      where: 'id = ?',
      whereArgs: [1],
    );
    if (maps.isNotEmpty) {
      return Settings.fromMap(maps.first);
    }
    return const Settings(
      companyName: 'My Company',
      companyAddress: '',
      phoneNumber: '',
      logoPath: '',
    );
  }

  Future<void> updateSettings(Settings settings) async {
    final db = await _dbHelper.database;
    await db.update(
      'settings',
      settings.toMap(),
      where: 'id = ?',
      whereArgs: [1],
    );
  }
}
