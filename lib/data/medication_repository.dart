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
}
