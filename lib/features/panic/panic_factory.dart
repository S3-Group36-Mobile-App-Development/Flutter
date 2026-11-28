import '../../core/localDataBase/app_database.dart';
import '../../core/services/conectivity_service.dart';
import 'data/repositories/panic_repository.dart';
import 'data/services/panic_local_service.dart';
import 'presentation/viewmodels/panic_view_model.dart';

Future<PanicViewModel> buildPanicViewModel() async {
  final database = await AppDatabase.open();

  final repository = PanicRepository(
    panicLocalService: PanicLocalService(localdatabase: database),
  );

  return PanicViewModel(
    repository: repository,
    connectivityService: ConnectivityService(),
  );
}
