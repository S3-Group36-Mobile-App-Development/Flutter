import 'package:zenmind/core/errors/local_database_exception.dart';
import 'package:zenmind/core/errors/network_exception.dart';
import 'package:zenmind/features/support/data/models/support_contact_model.dart';
import 'package:zenmind/features/support/data/services/support_api_service.dart';
import 'package:zenmind/features/support/data/services/support_cache_service.dart';
import 'package:zenmind/features/support/data/services/support_favorites_service.dart';
import 'package:zenmind/features/support/data/services/support_local_service.dart';
import 'package:zenmind/features/support/domain/entities/emergency_line.dart';
import 'package:zenmind/features/support/domain/entities/support_contact.dart';
import 'package:zenmind/features/support/domain/repositories/support_repository.dart';

class SupportRepositoryImpl implements SupportRepository {
  final SupportApiService _supportApiService;
  final SupportLocalService _supportLocalService;
  final SupportCacheService _supportCacheService;
  final SupportFavoritesService _supportFavoritesService;

  SupportRepositoryImpl({
    required this._supportApiService,
    required this._supportLocalService,
    required this._supportCacheService,
    required this._supportFavoritesService,
  });

  @override
  Future<List<SupportContact>> getContacts() async {
    try {
      final contacts = await _supportApiService.getContacts();

      for (final contact in contacts) {
        await _supportLocalService.saveContact(contact);
      }

      final favoriteIds = contacts
          .where((contact) => contact.esContactoPanico)
          .map((contact) => contact.id)
          .toList();
      await _supportFavoritesService.saveFavoriteIds(favoriteIds);

      return contacts;
    } catch (e) {
      return await _supportLocalService.getContacts();
    }
  }

  @override
  Future<List<EmergencyLine>> getEmergencyLines() async {
    try {
      final lines = await _supportApiService.getEmergencyLines();
      await _supportLocalService.saveLines(lines);
      return lines;
    } catch (e) {
      return await _supportLocalService.getLines();
    }
  }

  @override
  Future<void> saveContact(SupportContact contact) async {
    final model = SupportContactModel.fromEntity(contact);

    try {
      final saved = await _supportApiService.postContact(contact: model);
      await _supportLocalService.saveContact(saved);
      _supportCacheService.save(saved);
    } catch (e) {
      try {
        await _supportLocalService.saveContact(model, syncStatus: 'pending');
      } catch (e) {
        throw const LocalDatabaseException(
          'No se pudo guardar el contacto en el dispositivo.',
        );
      }

      _supportCacheService.save(contact);
    }
  }

  @override
  Future<SupportContact> updateContact(SupportContact contact) async {
    final model = SupportContactModel.fromEntity(contact);

    try {
      final updated = await _supportApiService.putContact(contact: model);
      await _supportLocalService.saveContact(updated);
      _supportCacheService.save(updated);
      return updated;
    } catch (e) {
      try {
        await _supportLocalService.saveContact(model, syncStatus: 'pending');
      } catch (e) {
        throw const LocalDatabaseException(
          'No se pudo guardar el contacto en el dispositivo.',
        );
      }

      _supportCacheService.save(contact);
      throw const NetworkException();
    }
  }

  @override
  Future<SupportContact> getContactForEdit(String contactId) async {
    final cached = _supportCacheService.getById(contactId);
    if (cached != null) {
      return cached;
    }

    final local = await _supportLocalService.getContactById(id: contactId);
    if (local != null) {
      _supportCacheService.save(local);
      return local;
    }

    throw const LocalDatabaseException(
      'No se encontró el contacto para editar.',
    );
  }

  @override
  Future<void> syncPendingContacts() async {
    final pending = await _supportLocalService.getPendingContacts();

    for (final contact in pending) {
      final saved = await _supportApiService.postContact(contact: contact);
      await _supportLocalService.deleteContact(id: contact.id);
      await _supportLocalService.saveContact(saved);
    }
  }

  @override
  Future<List<String>> getFavoriteIds() {
    return _supportFavoritesService.getFavoriteIds();
  }

  @override
  Future<void> toggleFavorite(String contactId) {
    return _supportFavoritesService.toggleFavorite(contactId);
  }
}
