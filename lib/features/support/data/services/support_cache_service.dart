import 'dart:collection';

import 'package:zenmind/features/support/domain/entities/support_contact.dart';

class SupportCacheService {
  final int capacity;

  final LinkedHashMap<String, SupportContact> _cache =
      LinkedHashMap<String, SupportContact>();

  SupportCacheService({this.capacity = 5});

  void save(SupportContact contact) {
    _cache.remove(contact.id);

    _cache[contact.id] = contact;

    if (_cache.length > capacity) {
      final leastRecentlyUsed = _cache.keys.first;
      _cache.remove(leastRecentlyUsed);
    }
  }

  SupportContact? getById(String id) {
    final contact = _cache.remove(id);

    if (contact == null) {
      return null;
    }

    _cache[id] = contact;

    return contact;
  }
}
