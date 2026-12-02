import 'package:sqflite/sqflite.dart';

import '../models/user_profile.dart';
import 'database_helper.dart';

class ProfileRepository {
  ProfileRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<UserProfile?> get() async {
    final db = await _helper.database;
    final rows = await db.query('profile', where: 'id = ?', whereArgs: [1]);
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<void> save(UserProfile profile) async {
    final db = await _helper.database;
    await db.insert(
      'profile',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
