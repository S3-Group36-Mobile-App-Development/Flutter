import '../../core/constants/api_config.dart';
import '../../core/network/api_client.dart';
import '../../core/services/conectivity_service.dart';
import '../../core/storage/secure_storage_service.dart';
import '../authentication/presentation/viewmodels/auth_view_model.dart';
import '../cuestionario/cuestionario_factory.dart';
import 'data/repositories/profile_repository_impl.dart';
import 'data/services/profile_api_service.dart';
import 'data/services/profile_local_service.dart';
import 'presentation/viewmodels/profile_view_model.dart';

ProfileViewModel buildProfileViewModel({required AuthViewModel authViewModel}) {
  final apiClient = ApiClient(
    baseUrl: ApiConfig.baseUrl,
    secureStorage: SecureStorageService(),
  );

  final repository = ProfileRepositoryImpl(
    apiService: ProfileApiService(apiClient: apiClient),
    localService: ProfileLocalService(),
  );

  return ProfileViewModel(
    repository: repository,
    connectivityService: ConnectivityService(),
    authViewModel: authViewModel,
    localStreakProvider: (usuarioId) async {
      final cuestionario = await obtenerCuestionarioRepository();
      return cuestionario.rachaLocal(usuarioId);
    },
    onConsentGranted: (usuarioId) async {
      final cuestionario = await obtenerCuestionarioRepository();
      await cuestionario.activarConsentimiento(usuarioId);
    },
  );
}
