import 'package:sqflite/sqflite.dart';
import 'package:zenmind/core/localDataBase/app_database.dart';
import 'package:zenmind/features/support/data/models/emergency_line_model.dart';
import 'package:zenmind/features/support/data/models/support_contact_model.dart';

class SupportLocalService {
  final AppDatabase _localdatabase;

  SupportLocalService({required this._localdatabase});

  Future<void> saveContact(
    SupportContactModel contact, {
    String syncStatus = 'synced',
  }) async {
    final row = contact.toJson();
    row['syncStatus'] = syncStatus;

    await _localdatabase.database.insert(
      'support_contacts',
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<SupportContactModel>> getContacts() async {
    final response = await _localdatabase.database.query('support_contacts');

    final List<SupportContactModel> contacts = [];
    for (final item in response) {
      contacts.add(SupportContactModel.fromJson(Map<String, dynamic>.from(item)));
    }
    return contacts;
  }

  Future<SupportContactModel?> getContactById({required String id}) async {
    final response = await _localdatabase.database.query(
      'support_contacts',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (response.isEmpty) return null;

    return SupportContactModel.fromJson(
      Map<String, dynamic>.from(response.first),
    );
  }

  Future<List<SupportContactModel>> getPendingContacts() async {
    final response = await _localdatabase.database.query(
      'support_contacts',
      where: 'syncStatus = ?',
      whereArgs: ['pending'],
    );

    final List<SupportContactModel> contacts = [];
    for (final item in response) {
      contacts.add(SupportContactModel.fromJson(Map<String, dynamic>.from(item)));
    }
    return contacts;
  }

  Future<void> deleteContact({required String id}) async {
    await _localdatabase.database.delete(
      'support_contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> saveLines(List<EmergencyLineModel> lines) async {
    final batch = _localdatabase.database.batch();
    batch.delete('emergency_lines');
    for (final line in lines) {
      batch.insert(
        'emergency_lines',
        line.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<EmergencyLineModel>> getLines() async {
    final response = await _localdatabase.database.query('emergency_lines');

    final List<EmergencyLineModel> lines = [];
    for (final item in response) {
      lines.add(EmergencyLineModel.fromJson(Map<String, dynamic>.from(item)));
    }
    return lines;
  }
}
