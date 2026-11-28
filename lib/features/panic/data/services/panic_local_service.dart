import 'package:zenmind/core/localDataBase/app_database.dart';
import 'package:zenmind/features/panic/data/models/emergency_contact_model.dart';

class PanicLocalService {
  final AppDatabase _localdatabase;

  PanicLocalService({required this._localdatabase});

  // Guarda el contacto de emergencia. Solo mantenemos uno,
  // por lo que reemplazamos el existente al guardar.
  Future<void> saveContact(EmergencyContactModel contact) async {
    await _localdatabase.database.delete('emergency_contacts');
    await _localdatabase.database.insert(
      'emergency_contacts',
      contact.toJson(),
    );
  }

  Future<EmergencyContactModel?> getContact() async {
    final response = await _localdatabase.database.query(
      'emergency_contacts',
      limit: 1,
    );

    if (response.isEmpty) return null;

    final json = Map<String, dynamic>.from(response.first);
    return EmergencyContactModel.fromJson(json);
  }

  Future<void> deleteContact() async {
    await _localdatabase.database.delete('emergency_contacts');
  }
}
