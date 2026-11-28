import 'package:zenmind/core/network/api_client.dart';
import 'package:zenmind/core/network/api_endpoints.dart';
import 'package:zenmind/features/flashcards/data/models/flashcard_tema_model.dart';

class FlashcardApiService {
  final ApiClient _apiClient;

  FlashcardApiService({required this._apiClient});

  Future<List<FlashcardTemaModel>> getTemas() async {
    final response = await _apiClient.get<List<dynamic>>(
      ApiEndpoints.getFlashcardTemas,
    );

    final data = response.data!;
    final List<FlashcardTemaModel> temas = [];
    for (final item in data) {
      temas.add(FlashcardTemaModel.fromJson(item as Map<String, dynamic>));
    }
    return temas;
  }

  Future<FlashcardTemaModel> getTema(String id) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.getFlashcardTema(id),
    );

    return FlashcardTemaModel.fromJson(response.data!);
  }
}
