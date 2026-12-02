import '../models/medication.dart';
import 'database_helper.dart';

class MedicationRepository {
  MedicationRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<int> insert(Medication medication) async {
    final db = await _helper.database;
    return db.insert('medications', medication.toMap());
  }

  Future<List<Medication>> getAll() async {
    final db = await _helper.database;

    final rows = await db.query(
      'medications',
      orderBy: 'id DESC',
    );

    return rows.map((row) => Medication.fromMap(row)).toList();
  }

  Future<int> update(Medication medication) async {
    final db = await _helper.database;
    return db.update(
      'medications',
      medication.toMap(),
      where: 'id = ?',
      whereArgs: [medication.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _helper.database;
    return db.delete('medications', where: 'id = ?', whereArgs: [id]);
  }
}
