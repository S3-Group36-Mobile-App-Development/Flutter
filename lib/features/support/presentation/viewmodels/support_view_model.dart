import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zenmind/core/services/conectivity_service.dart';
import 'package:zenmind/features/support/domain/entities/emergency_line.dart';
import 'package:zenmind/features/support/domain/entities/support_contact.dart';
import 'package:zenmind/features/support/domain/repositories/support_repository.dart';

class SupportViewModel extends ChangeNotifier {
  final SupportRepository _repository;
  final ConnectivityService _connectivityService;

  SupportViewModel({
    required this._repository,
    required this._connectivityService,
  });

  List<SupportContact> _contacts = [];
  List<SupportContact> get contacts => _contacts;

  List<EmergencyLine> _lines = [];
  List<EmergencyLine> get lines => _lines;

  List<String> _favoriteIds = [];
  List<String> get favoriteIds => _favoriteIds;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  bool _isOnline = false;
  bool get isOnline => _isOnline;

  String? _message;
  String? get message => _message;

  bool _hasError = false;
  bool get hasError => _hasError;

  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _messageTimer;

  bool isFavorite(String id) => _favoriteIds.contains(id);

  Future<void> initialize() async {
    try {
      _isOnline = await _connectivityService.isConnected;
    } catch (_) {
      _isOnline = false;
    }

    _connectivitySubscription = _connectivityService.onConnectivityChanged
        .listen(
          _onConnectivityChanged,
          onError: (_) {
            _isOnline = false;
            notifyListeners();
          },
        );

    if (_isOnline) {
      await _syncPendingContacts();
    }

    await load();
  }

  void _onConnectivityChanged(bool connected) {
    final wasOffline = !_isOnline;
    _isOnline = connected;

    if (wasOffline && connected) {
      _message = 'Conexión recuperada. Sincronizando tus contactos.';
      _hasError = false;
      _scheduleMessageDismiss();
      _syncPendingContacts().then((_) => load());
    }

    notifyListeners();
  }

  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      _contacts = await _repository.getContacts();
      _favoriteIds = await _repository.getFavoriteIds();
      _lines = await _repository.getEmergencyLines();
      _hasError = false;
    } catch (e) {
      _message = 'No se pudieron cargar los contactos de apoyo.';
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveContact({
    required String nombre,
    required String telefono,
    String? relacion,
    bool esContactoPanico = false,
  }) async {
    if (_isSaving) return false;

    _isSaving = true;
    _hasError = false;
    _message = null;
    notifyListeners();

    final contact = SupportContact(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: nombre.trim(),
      telefono: telefono.trim(),
      relacion: (relacion == null || relacion.trim().isEmpty)
          ? null
          : relacion.trim(),
      esContactoPanico: esContactoPanico,
    );

    try {
      await _repository.saveContact(contact);
      _message = _isOnline
          ? 'Contacto guardado correctamente.'
          : 'Sin conexión. El contacto se guardará localmente y se enviará cuando regrese el internet.';
      _hasError = false;
      _scheduleMessageDismiss();
      await load();
      return true;
    } catch (e) {
      _message = 'No se pudo guardar el contacto.';
      _hasError = true;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateContact({
    required SupportContact original,
    required String nombre,
    required String telefono,
    String? relacion,
    bool? esContactoPanico,
  }) async {
    if (_isSaving) return false;

    _isSaving = true;
    _hasError = false;
    _message = null;
    notifyListeners();

    final contact = SupportContact(
      id: original.id,
      usuarioId: original.usuarioId,
      nombre: nombre.trim(),
      telefono: telefono.trim(),
      relacion: (relacion == null || relacion.trim().isEmpty)
          ? null
          : relacion.trim(),
      esContactoPanico: esContactoPanico ?? original.esContactoPanico,
    );

    try {
      await _repository.updateContact(contact);
      _message = 'Contacto actualizado correctamente.';
      _hasError = false;
      _scheduleMessageDismiss();
      await load();
      return true;
    } catch (e) {
      _message =
          'Sin conexión. Los cambios se guardaron localmente y se enviarán cuando regrese el internet.';
      _hasError = false;
      _scheduleMessageDismiss();
      await load();
      return true;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<SupportContact?> loadContactForEdit(String contactId) async {
    try {
      return await _repository.getContactForEdit(contactId);
    } catch (e) {
      _message = 'No se pudo abrir el contacto para editar.';
      _hasError = true;
      notifyListeners();
      return null;
    }
  }

  Future<void> toggleFavorite(String contactId) async {
    await _repository.toggleFavorite(contactId);
    _favoriteIds = await _repository.getFavoriteIds();
    notifyListeners();
  }

  Future<void> call(String telefono) async {
    final uri = Uri(scheme: 'tel', path: telefono);

    try {
      final launched = await launchUrl(uri);
      if (!launched) {
        _message = 'No se pudo abrir la aplicación de llamadas.';
        _hasError = true;
        notifyListeners();
      }
    } catch (e) {
      _message = 'No se pudo iniciar la llamada.';
      _hasError = true;
      notifyListeners();
    }
  }

  Future<void> _syncPendingContacts() async {
    try {
      await _repository.syncPendingContacts();
    } catch (_) {}
  }

  void _scheduleMessageDismiss() {
    _messageTimer?.cancel();
    _messageTimer = Timer(const Duration(seconds: 10), () {
      _message = null;
      _hasError = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
