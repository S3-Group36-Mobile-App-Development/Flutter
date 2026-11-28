import '../../core/constants/api_config.dart';
import '../../core/localDataBase/app_database.dart';
import '../../core/network/api_client.dart';
import '../../core/services/conectivity_service.dart';
import '../../core/storage/secure_storage_service.dart';
import 'data/repositories/flashcard_repository_impl.dart';
import 'data/services/flashcard_api_service.dart';
import 'data/services/flashcard_local_service.dart';
import 'data/services/flashcard_saved_service.dart';
import 'presentation/viewmodels/flashcard_view_model.dart';

Future<FlashcardViewModel> buildFlashcardViewModel() async {
  final apiClient = ApiClient(
    baseUrl: ApiConfig.baseUrl,
    secureStorage: SecureStorageService(),
  );

  final database = await AppDatabase.open();

  final repository = FlashcardRepositoryImpl(
    flashcardApiService: FlashcardApiService(apiClient: apiClient),
    flashcardLocalService: FlashcardLocalService(localdatabase: database),
    flashcardSavedService: FlashcardSavedService(),
  );

  return FlashcardViewModel(
    repository: repository,
    connectivityService: ConnectivityService(),
  );
}
