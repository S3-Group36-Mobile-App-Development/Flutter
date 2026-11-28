import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zenmind/core/services/conectivity_service.dart';
import 'package:zenmind/features/panic/data/repositories/panic_repository.dart';
import 'package:zenmind/features/panic/domain/entities/emergency_contact.dart';

class PanicViewModel extends ChangeNotifier {
  final PanicRepository _repository;
  final ConnectivityService _connectivityService;

  PanicViewModel({
    required this._repository,
    required this._connectivityService,
  });

  EmergencyContact? _contact;
  EmergencyContact? get contact => _contact;
  bool get hasContact => _contact != null;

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

    await loadContact();
  }

  void _onConnectivityChanged(bool connected) {
    final wasOffline = !_isOnline;
    _isOnline = connected;

    if (wasOffline && connected) {
      _message = 'Conexión recuperada.';
      _hasError = false;
      _scheduleMessageDismiss();
    }

    notifyListeners();
  }

  Future<void> loadContact() async {
    if (_isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      _contact = await _repository.getContact();
      _hasError = false;
    } catch (e) {
      _message = 'No se pudo cargar tu contacto de emergencia.';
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
  }) async {
    if (_isSaving) return false;

    _isSaving = true;
    _hasError = false;
    _message = null;
    notifyListeners();

    final contact = EmergencyContact(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: nombre.trim(),
      telefono: telefono.trim(),
      relacion: (relacion == null || relacion.trim().isEmpty)
          ? null
          : relacion.trim(),
    );

    try {
      await _repository.saveContact(contact);
      _contact = contact;
      _message = 'Contacto de emergencia guardado.';
      _hasError = false;
      _scheduleMessageDismiss();
      return true;
    } catch (e) {
      _message = 'No se pudo guardar tu contacto de emergencia.';
      _hasError = true;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteContact() async {
    try {
      await _repository.deleteContact();
      _contact = null;
      _message = 'Contacto de emergencia eliminado.';
      _hasError = false;
      notifyListeners();
      return true;
    } catch (e) {
      _message = 'No se pudo eliminar tu contacto de emergencia.';
      _hasError = true;
      notifyListeners();
      return false;
    }
  }

  Future<void> callContact() async {
    if (_contact == null) return;

    final uri = Uri(scheme: 'tel', path: _contact!.telefono);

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

  // Oculta el mensaje automáticamente tras 10 segundos.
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
