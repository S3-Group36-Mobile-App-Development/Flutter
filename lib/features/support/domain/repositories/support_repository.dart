import 'package:zenmind/features/support/domain/entities/emergency_line.dart';
import 'package:zenmind/features/support/domain/entities/support_contact.dart';

abstract class SupportRepository {
  Future<List<SupportContact>> getContacts();

  Future<List<EmergencyLine>> getEmergencyLines();

  Future<void> saveContact(SupportContact contact);

  Future<SupportContact> updateContact(SupportContact contact);

  Future<SupportContact> getContactForEdit(String contactId);

  Future<void> syncPendingContacts();

  Future<List<String>> getFavoriteIds();

  Future<void> toggleFavorite(String contactId);
}
