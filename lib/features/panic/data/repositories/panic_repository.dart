import 'package:zenmind/core/errors/local_database_exception.dart';
import 'package:zenmind/features/panic/data/models/emergency_contact_model.dart';
import 'package:zenmind/features/panic/data/services/panic_local_service.dart';
import 'package:zenmind/features/panic/domain/entities/emergency_contact.dart';

class PanicRepository {
  final PanicLocalService _panicLocalService;

  PanicRepository({required this._panicLocalService});

  Future<EmergencyContact?> getContact() async {
    try {
      return await _panicLocalService.getContact();
    } catch (e) {
      throw const LocalDatabaseException(
        'No se pudo leer tu contacto de emergencia.',
      );
    }
  }

  Future<void> saveContact(EmergencyContact contact) async {
    try {
      await _panicLocalService.saveContact(
        EmergencyContactModel.fromEntity(contact),
      );
    } catch (e) {
      throw const LocalDatabaseException(
        'No se pudo guardar tu contacto de emergencia. Inténtalo más tarde.',
      );
    }
  }

  Future<void> deleteContact() async {
    try {
      await _panicLocalService.deleteContact();
    } catch (e) {
      throw const LocalDatabaseException(
        'No se pudo eliminar tu contacto de emergencia.',
      );
    }
  }
}
