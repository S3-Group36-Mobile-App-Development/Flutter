import 'package:zenmind/core/constants/api_config.dart';
import 'package:zenmind/core/network/api_client.dart';
import 'package:zenmind/core/network/api_endpoints.dart';
import 'package:zenmind/core/storage/secure_storage_service.dart';

class TelemetryService {
  final ApiClient _apiClient;

  TelemetryService({ApiClient? apiClient})
    : _apiClient =
          apiClient ??
          ApiClient(
            baseUrl: ApiConfig.baseUrl,
            secureStorage: SecureStorageService(),
          );

  Future<void> registrarUsoBoton({
    required String boton,
    String? usuarioId,
  }) async {
    try {
      await _apiClient.post<dynamic>(
        ApiEndpoints.telemetriaEventos,
        data: {
          'plataforma': 'flutter',
          'tipoEvento': 'uso_funcionalidad',
          'nombrePantalla': boton,
          if (usuarioId != null) 'usuarioId': int.tryParse(usuarioId),
        },
      );
    } catch (_) {}
  }
}