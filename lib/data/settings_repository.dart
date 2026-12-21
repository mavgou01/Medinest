import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';

class SettingsRepository {
  SettingsRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  static const _consentKey = 'consent_given_at';

  Future<bool> hasConsent() async {
    final db = await _helper.database;
    final rows = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [_consentKey],
    );
    return rows.isNotEmpty;
  }

  Future<void> giveConsent(DateTime when) async {
    final db = await _helper.database;
    await db.insert(
      'settings',
      {'key': _consentKey, 'value': when.toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
