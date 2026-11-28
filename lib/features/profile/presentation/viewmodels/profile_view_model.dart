import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../../core/services/conectivity_service.dart';
import '../../../authentication/domain/entities/user.dart';
import '../../../authentication/presentation/viewmodels/auth_view_model.dart';
import '../../../cuestionario/cuestionario_config.dart';
import '../../../cuestionario/data/models/racha.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';

typedef LocalStreakProvider = Future<Racha> Function(String usuarioId);
typedef ConsentGrantedCallback = Future<void> Function(String usuarioId);

class ProfileViewModel extends ChangeNotifier {
  static const Duration _tiempoParaRefrescar = Duration(minutes: 1);

  final ProfileRepository _repository;
  final ConnectivityService _connectivityService;
  final AuthViewModel _authViewModel;
  final LocalStreakProvider? _localStreakProvider;
  final ConsentGrantedCallback? _onConsentGranted;

  ProfileViewModel({
    required ProfileRepository repository,
    required ConnectivityService connectivityService,
    required AuthViewModel authViewModel,
    LocalStreakProvider? localStreakProvider,
    ConsentGrantedCallback? onConsentGranted,
  }) : _repository = repository,
       _connectivityService = connectivityService,
       _authViewModel = authViewModel,
       _localStreakProvider = localStreakProvider,
       _onConsentGranted = onConsentGranted;


  Profile? _profile;
  Profile? get profile => _profile;

  List<Institution> _institutions = const [];
  List<Institution> get institutions => _institutions;

  Racha _localStreak = Racha.vacia;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  bool _isOnline = true;
  bool get isOnline => _isOnline;

  bool _hasPendingChanges = false;
  bool get hasPendingChanges => _hasPendingChanges;

  String? _message;
  String? get message => _message;

  bool get isGuest => _authViewModel.isGuest;

 int get currentStreak =>
      max(_profile?.rachaActual ?? 0, _localStreak.actual);

  int get bestStreak => max(_profile?.rachaMejor ?? 0, _localStreak.mejor);

  String? get _userId => _authViewModel.user?.id ?? _profile?.id;

  StreamSubscription<bool>? _connectivitySubscription;
  DateTime? _ultimaActualizacion;
  bool _disposed = false;

  Future<void> initialize() async {
    try {
      _isOnline = await _connectivityService.isConnected;
    } catch (_) {
      _isOnline = false;
    }

    _connectivitySubscription = _connectivityService.onConnectivityChanged
        .listen(_onConnectivityChanged, onError: (_) {});

    await load();
  }

  void _onConnectivityChanged(bool connected) {
    final volvio = !_isOnline && connected;
    _isOnline = connected;
    _notify();

    if (volvio && !isGuest) {
      unawaited(_syncAndRefresh(avisar: true));
    }
  }

  Future<void> load() async {
    _isLoading = true;
    _notify();

    if (isGuest) {
      _localStreak = await _leerRachaLocal(CuestionarioConfig.usuarioInvitado);
      _isLoading = false;
      _notify();
      return;
    }

    final userId = _userId;
    if (userId == null) {
      _isLoading = false;
      _notify();
      return;
    }

    final resultados = await Future.wait<Object?>([
      _repository.getCachedProfile(userId),
      _leerRachaLocal(userId),
      _repository.hasPendingChanges(userId),
    ]);

    _profile = (resultados[0] as Profile?) ?? _perfilDesdeSesion();
    _localStreak = resultados[1] as Racha;
    _hasPendingChanges = resultados[2] as bool;
    _isLoading = false;
    _notify();

    unawaited(_cargarInstituciones());

    if (_isOnline) await _syncAndRefresh();
  }

  void onTabVisible() {
    if (isGuest || !_isOnline) return;

    final ultima = _ultimaActualizacion;
    if (ultima != null &&
        DateTime.now().difference(ultima) < _tiempoParaRefrescar) {
      return;
    }
    unawaited(_syncAndRefresh());
  }

  Future<void> refresh() async {
    if (isGuest) {
      _localStreak = await _leerRachaLocal(CuestionarioConfig.usuarioInvitado);
      _notify();
      return;
    }
    if (!_isOnline) {
      _message = 'Sin conexión. Estás viendo la última versión guardada.';
      _notify();
      return;
    }
    await _syncAndRefresh();
    unawaited(_cargarInstituciones(forceRefresh: true));
  }

  Future<void> _syncAndRefresh({bool avisar = false}) async {
    final userId = _userId;
    if (userId == null) return;

    try {
      final reporte = await _repository.syncPendingChanges(userId);
      await _despuesDeSincronizar(userId, reporte, avisar: avisar);

      _profile = await _repository.fetchProfile(userId);
      _localStreak = await _leerRachaLocal(userId);
      _ultimaActualizacion = DateTime.now();
    } catch (_) {
    } finally {
      _hasPendingChanges = await _repository.hasPendingChanges(userId);
      _notify();
    }
  }

  Future<void> _cargarInstituciones({bool forceRefresh = false}) async {
    try {
      _institutions = await _repository.getInstitutions(
        forceRefresh: forceRefresh,
      );
      _notify();
    } catch (_) {
    }
  }

  Future<void> ensureInstitutionsLoaded() async {
    if (_institutions.isNotEmpty) return;
    await _cargarInstituciones(forceRefresh: _isOnline);
  }

  Future<void> saveEdits({
    required String nombreVisible,
    Institution? institution,
    Department? department,
  }) async {
    final actual = _profile;
    final userId = _userId;
    if (actual == null || userId == null) return;

    final perfil = <String, dynamic>{};
    var actualizado = actual;

    final nombre = nombreVisible.trim();
    if (nombre.isNotEmpty && nombre != actual.nombreVisible) {
      perfil['nombreVisible'] = nombre;
      actualizado = actualizado.copyWith(nombreVisible: nombre);
    }

    Map<String, dynamic>? institucion;
    final cambioInstitucion =
        institution != null &&
        (institution.id != actual.institucionId ||
            department?.id != actual.departamentoId);

    if (cambioInstitucion) {
      institucion = {
        'institucionId': institution.id,
        'departamentoId': department?.id,
        'institucionNombre': institution.nombre,
        'departamentoNombre': department?.nombre,
      };
      actualizado = actualizado.copyWith(
        institucionId: institution.id,
        institucionNombre: institution.nombre,
        departamentoId: department?.id,
        departamentoNombre: department?.nombre,
      );
    }

    final cambios = ProfileChanges(perfil: perfil, institucion: institucion);
    if (cambios.isEmpty) return;

    await _guardar(userId, actualizado, cambios);
  }

  Future<void> setConsent(bool value) async {
    final actual = _profile;
    final userId = _userId;
    if (actual == null || userId == null) return;
    if (actual.consentimientoDatos == value) return;

    await _guardar(
      userId,
      actual.copyWith(consentimientoDatos: value),
      ProfileChanges(perfil: {'consentimientoDatos': value}),
    );
  }

  Future<void> _guardar(
    String userId,
    Profile actualizado,
    ProfileChanges cambios,
  ) async {
    _profile = actualizado;
    _isSaving = true;
    _notify();

    try {
      final reporte = await _repository.saveChanges(
        userId: userId,
        updated: actualizado,
        changes: cambios,
        online: _isOnline,
      );

      _hasPendingChanges = await _repository.hasPendingChanges(userId);

      if (reporte.completado) {
        _profile = await _repository.getCachedProfile(userId) ?? actualizado;
        _message = reporte.rechazadoPorServidor
            ? 'El servidor no aceptó algunos cambios.'
            : 'Perfil actualizado.';
      } else {
        _message =
            'Guardado en tu teléfono. Se enviará cuando vuelva la conexión.';
      }

      await _despuesDeSincronizar(userId, reporte);
    } catch (_) {
      _message = 'No se pudo guardar el cambio.';
    } finally {
      _isSaving = false;
      _actualizarUsuarioDeSesion();
      _notify();
    }
  }

  Future<void> _despuesDeSincronizar(
    String userId,
    ProfileSyncReport reporte, {
    bool avisar = false,
  }) async {
    if (reporte.consentimientoActivado && _onConsentGranted != null) {
      try {
        await _onConsentGranted(userId);
      } catch (_) {}
    }

    if (avisar && reporte.completado && _hasPendingChanges) {
      _message = 'Tus cambios del perfil se sincronizaron.';
    }
  }

  Future<bool> deleteAccount() async {
    final userId = _userId;
    if (userId == null) return false;

    if (!_isOnline) {
      _message = 'Necesitas conexión para eliminar tu cuenta.';
      _notify();
      return false;
    }

    _isSaving = true;
    _notify();

    try {
      await _repository.deleteAccount(userId);
      await _authViewModel.logout();
      return true;
    } catch (_) {
      _message = 'No se pudo eliminar la cuenta. Intenta de nuevo.';
      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  Future<void> logout() async {
    final userId = _userId;
    if (userId != null && !isGuest) {
      await _repository.clearLocal(userId);
    }
    await _authViewModel.logout();
  }

  void clearMessage() {
    _message = null;
  }


  Future<Racha> _leerRachaLocal(String usuarioId) async {
    final provider = _localStreakProvider;
    if (provider == null) return Racha.vacia;
    try {
      return await provider(usuarioId);
    } catch (_) {
      return Racha.vacia;
    }
  }

  Profile? _perfilDesdeSesion() {
    final user = _authViewModel.user;
    if (user == null) return null;
    return Profile(
      id: user.id,
      email: user.email,
      nombreVisible: user.nombreVisible,
      fotoPerfilUrl: user.fotoPerfilUrl,
      consentimientoDatos: user.consentimientoDatos,
    );
  }

  void _actualizarUsuarioDeSesion() {
    final p = _profile;
    final user = _authViewModel.user;
    if (p == null || user == null) return;

    if (user.nombreVisible == p.nombreVisible &&
        user.consentimientoDatos == p.consentimientoDatos) {
      return;
    }

    _authViewModel.updateCurrentUser(
      User(
        id: user.id,
        email: user.email,
        nombreVisible: p.nombreVisible,
        fotoPerfilUrl: user.fotoPerfilUrl,
        consentimientoDatos: p.consentimientoDatos,
        idiomaPreferido: user.idiomaPreferido,
      ),
    );
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
