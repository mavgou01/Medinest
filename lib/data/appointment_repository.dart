import '../models/appointment.dart';
import 'database_helper.dart';

class AppointmentRepository {
  AppointmentRepository({DatabaseHelper? helper})
      : _helper = helper ?? DatabaseHelper.instance;

  final DatabaseHelper _helper;

  Future<int> insert(Appointment appointment) async {
    final db = await _helper.database;
    return db.insert('appointments', appointment.toMap());
  }

  Future<List<Appointment>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query('appointments', orderBy: 'date_time ASC');
    return rows.map(Appointment.fromMap).toList();
  }

  Future<int> update(Appointment appointment) async {
    final db = await _helper.database;
    return db.update(
      'appointments',
      appointment.toMap(),
      where: 'id = ?',
      whereArgs: [appointment.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _helper.database;
    return db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }
}
