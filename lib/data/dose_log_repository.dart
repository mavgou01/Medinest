import '../models/dose_log.dart';
import 'database_helper.dart';

class DoseLogRepository {
  DoseLogRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<int> insert(DoseLog log) async {
    final db = await _helper.database;
    return db.insert('dose_logs', log.toMap());
  }

  Future<List<DoseLog>> getForDay(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    final db = await _helper.database;
    final rows = await db.query(
      'dose_logs',
      where: 'scheduled_at >= ? AND scheduled_at < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'logged_at ASC',
    );
    return rows.map(DoseLog.fromMap).toList();
  }

  Future<List<DoseLog>> getBetween(DateTime start, DateTime end) async {
    final db = await _helper.database;
    final rows = await db.query(
      'dose_logs',
      where: 'scheduled_at >= ? AND scheduled_at < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'scheduled_at DESC',
    );
    return rows.map(DoseLog.fromMap).toList();
  }
}
