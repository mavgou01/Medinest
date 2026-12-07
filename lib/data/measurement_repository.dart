import '../models/measurement.dart';
import 'database_helper.dart';

class MeasurementRepository {
  MeasurementRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<int> insert(Measurement measurement) async {
    final db = await _helper.database;
    return db.insert('measurements', measurement.toMap());
  }

  Future<List<Measurement>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query('measurements', orderBy: 'measured_at DESC');
    return rows.map(Measurement.fromMap).toList();
  }

  Future<int> delete(int id) async {
    final db = await _helper.database;
    return db.delete('measurements', where: 'id = ?', whereArgs: [id]);
  }
}
