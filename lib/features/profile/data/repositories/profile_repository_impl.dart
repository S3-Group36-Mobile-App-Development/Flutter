import 'dart:convert';
import 'dart:isolate';

import 'package:dio/dio.dart';

import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../models/institution_model.dart';
import '../models/profile_model.dart';
import '../services/profile_api_service.dart';
import '../services/profile_local_service.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  static const Duration vigenciaCatalogo = Duration(days: 7);
  static const int _maxIntentos = 3;

  final ProfileApiService _apiService;
  final ProfileLocalService _localService;


  List<Institution>? _catalogoEnMemoria;


  Future<ProfileSyncReport>? _syncEnCurso;

  ProfileRepositoryImpl({
    required ProfileApiService apiService,
    required ProfileLocalService localService,
  }) : _apiService = apiService,
       _localService = localService;


  @override
  Future<Profile?> getCachedProfile(String userId) async {
    final json = await _localService.readProfile(userId);
    return json == null ? null : ProfileModel.fromJson(json);
  }

  @override
  Future<Profile> fetchProfile(String userId) async {
    final json = await _apiService.getProfile();
    final servidor = ProfileModel.fromJson(json);

    final pendientes = await _localService.readPending(userId);
    final perfil = _aplicarPendientes(servidor, pendientes);

    await _localService.saveProfile(userId, ProfileModel.toJson(perfil));
    return perfil;
  }

  Profile _aplicarPendientes(Profile base, Map<String, dynamic> pendientes) {
    var perfil = base;

    final cambiosPerfil = pendientes['perfil'] as Map<String, dynamic>?;
    if (cambiosPerfil != null) {
      perfil = perfil.copyWith(
        nombreVisible: cambiosPerfil['nombreVisible'] as String?,
        consentimientoDatos: cambiosPerfil['consentimientoDatos'] as bool?,
      );
    }

    final institucion = pendientes['institucion'] as Map<String, dynamic>?;
    if (institucion != null) {
      perfil = perfil.copyWith(
        institucionId: institucion['institucionId']?.toString(),
        institucionNombre: institucion['institucionNombre'] as String?,
        departamentoId: institucion['departamentoId']?.toString(),
        departamentoNombre: institucion['departamentoNombre'] as String?,
      );
    }

    return perfil;
  }


  @override
  Future<List<Institution>> getInstitutions({bool forceRefresh = false}) async {
    if (!forceRefresh && _catalogoEnMemoria != null) {
      return _catalogoEnMemoria!;
    }

    final guardadoEn = await _localService.readInstitutionsSavedAt();
    final vigente =
        guardadoEn != null &&
        DateTime.now().difference(guardadoEn) < vigenciaCatalogo;

    if (!forceRefresh && vigente) {
      final local = await _leerCatalogoLocal();
      if (local != null) return _catalogoEnMemoria = local;
    }

    try {
      final data = await _apiService.getInstitutions();


      final resultado = await _prepararCatalogoEnIsolate(data);

      await _localService.saveInstitutionsRaw(resultado.raw);
      return _catalogoEnMemoria = resultado.instituciones;
    } catch (_) {
      final local = await _leerCatalogoLocal();
      if (local != null) return _catalogoEnMemoria = local;
      rethrow;
    }
  }

  Future<List<Institution>?> _leerCatalogoLocal() async {
    final raw = await _localService.readInstitutionsRaw();
    if (raw == null) return null;

    try {
      return await _parsearCatalogoEnIsolate(raw);
    } catch (_) {
      return null;
    }
  }


  @override
  Future<ProfileSyncReport> saveChanges({
    required String userId,
    required Profile updated,
    required ProfileChanges changes,
    required bool online,
  }) async {
    await _localService.saveProfile(userId, ProfileModel.toJson(updated));

    final pendientes = await _localService.readPending(userId);

    if (changes.perfil.isNotEmpty) {
      final anteriores = Map<String, dynamic>.from(
        pendientes['perfil'] as Map? ?? const {},
      );
      anteriores.addAll(changes.perfil);
      pendientes['perfil'] = anteriores;
    }

    if (changes.institucion != null) {
      pendientes['institucion'] = changes.institucion;
    }

    await _localService.savePending(userId, pendientes);

    if (!online) return const ProfileSyncReport(completado: false);
    return syncPendingChanges(userId);
  }

  @override
  Future<bool> hasPendingChanges(String userId) async {
    return (await _localService.readPending(userId)).isNotEmpty;
  }

  @override
  Future<ProfileSyncReport> syncPendingChanges(String userId) {
    return _syncEnCurso ??= _sincronizar(
      userId,
    ).whenComplete(() => _syncEnCurso = null);
  }

  Future<ProfileSyncReport> _sincronizar(String userId) async {
    final pendientes = await _localService.readPending(userId);
    if (pendientes.isEmpty) return const ProfileSyncReport(completado: true);

    var consentimientoActivado = false;
    var rechazado = false;

    final cambiosPerfil = pendientes['perfil'] as Map<String, dynamic>?;
    if (cambiosPerfil != null && cambiosPerfil.isNotEmpty) {
      final resultado = await _enviar(
        () => _apiService.updateProfile(cambiosPerfil),
      );
      if (resultado == _Envio.fallo) {
        return const ProfileSyncReport(completado: false);
      }
      rechazado |= resultado == _Envio.rechazado;
      consentimientoActivado =
          resultado == _Envio.ok && cambiosPerfil['consentimientoDatos'] == true;

      pendientes.remove('perfil');
      await _localService.savePending(userId, pendientes);
    }

    final institucion = pendientes['institucion'] as Map<String, dynamic>?;
    if (institucion != null) {
      final institucionId = int.tryParse(
        institucion['institucionId']?.toString() ?? '',
      );
      final departamentoId = int.tryParse(
        institucion['departamentoId']?.toString() ?? '',
      );

      if (institucionId != null) {
        final resultado = await _enviar(
          () => _apiService.assignInstitution(
            institucionId: institucionId,
            departamentoId: departamentoId,
          ),
        );
        if (resultado == _Envio.fallo) {
          return ProfileSyncReport(
            completado: false,
            consentimientoActivado: consentimientoActivado,
          );
        }
        rechazado |= resultado == _Envio.rechazado;
      }

      pendientes.remove('institucion');
      await _localService.savePending(userId, pendientes);
    }

    try {
      await fetchProfile(userId);
    } catch (_) {}

    return ProfileSyncReport(
      completado: true,
      consentimientoActivado: consentimientoActivado,
      rechazadoPorServidor: rechazado,
    );
  }

  Future<_Envio> _enviar(Future<void> Function() accion) async {
    for (var intento = 0; intento < _maxIntentos; intento++) {
      try {
        await accion();
        return _Envio.ok;
      } on DioException catch (error) {
        if (_esRechazoDefinitivo(error)) return _Envio.rechazado;
        if (intento == _maxIntentos - 1) return _Envio.fallo;
        await Future<void>.delayed(Duration(seconds: 1 << intento));
      } catch (_) {
        return _Envio.fallo;
      }
    }
    return _Envio.fallo;
  }

  bool _esRechazoDefinitivo(DioException error) {
    final codigo = error.response?.statusCode;
    if (codigo == null) return false;
    return codigo == 400 || codigo == 404 || codigo == 409 || codigo == 422;
  }

  @override
  Future<void> deleteAccount(String userId) async {
    await _apiService.deleteAccount();
    await _localService.clearUser(userId);
  }

  @override
  Future<void> clearLocal(String userId) => _localService.clearUser(userId);
}

enum _Envio { ok, rechazado, fallo }

class _CatalogoPreparado {
  final String raw;
  final List<Institution> instituciones;

  const _CatalogoPreparado(this.raw, this.instituciones);
}

Future<_CatalogoPreparado> _prepararCatalogoEnIsolate(List<dynamic> data) {
  return Isolate.run(() => _prepararCatalogo(data));
}

Future<List<Institution>> _parsearCatalogoEnIsolate(String raw) {
  return Isolate.run(() => InstitutionModel.listFromJsonString(raw));
}

_CatalogoPreparado _prepararCatalogo(List<dynamic> data) {
  return _CatalogoPreparado(
    jsonEncode(data),
    InstitutionModel.listFromJson(data),
  );
}
