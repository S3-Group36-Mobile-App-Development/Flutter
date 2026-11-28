import '../../core/constants/api_config.dart';
import '../../core/localDataBase/app_database.dart';
import '../../core/network/api_client.dart';
import '../../core/services/conectivity_service.dart';
import '../../core/storage/secure_storage_service.dart';
import 'data/repositories/support_repository_impl.dart';
import 'data/services/support_api_service.dart';
import 'data/services/support_cache_service.dart';
import 'data/services/support_favorites_service.dart';
import 'data/services/support_local_service.dart';
import 'presentation/viewmodels/support_view_model.dart';

Future<SupportViewModel> buildSupportViewModel() async {
  final apiClient = ApiClient(
    baseUrl: ApiConfig.baseUrl,
    secureStorage: SecureStorageService(),
  );

  final database = await AppDatabase.open();

  final repository = SupportRepositoryImpl(
    supportApiService: SupportApiService(apiClient: apiClient),
    supportLocalService: SupportLocalService(localdatabase: database),
    supportCacheService: SupportCacheService(),
    supportFavoritesService: SupportFavoritesService(),
  );

  return SupportViewModel(
    repository: repository,
    connectivityService: ConnectivityService(),
  );
}
