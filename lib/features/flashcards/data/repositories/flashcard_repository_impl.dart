import 'package:zenmind/features/flashcards/data/models/flashcard_model.dart';
import 'package:zenmind/features/flashcards/data/models/flashcard_tema_model.dart';
import 'package:zenmind/features/flashcards/data/services/flashcard_api_service.dart';
import 'package:zenmind/features/flashcards/data/services/flashcard_local_service.dart';
import 'package:zenmind/features/flashcards/data/services/flashcard_saved_service.dart';
import 'package:zenmind/features/flashcards/domain/entities/flashcard.dart';
import 'package:zenmind/features/flashcards/domain/entities/flashcard_tema.dart';
import 'package:zenmind/features/flashcards/domain/repositories/flashcard_repository.dart';

class FlashcardRepositoryImpl implements FlashcardRepository {
  static const int _cacheSize = 5;

  final FlashcardApiService _flashcardApiService;
  final FlashcardLocalService _flashcardLocalService;
  final FlashcardSavedService _flashcardSavedService;

  FlashcardRepositoryImpl({
    required this._flashcardApiService,
    required this._flashcardLocalService,
    required this._flashcardSavedService,
  });

  @override
  Future<List<FlashcardTema>> getTemas() async {
    try {
      final temas = await _flashcardApiService.getTemas();

      await _flashcardLocalService.saveTemas(temas.take(_cacheSize).toList());

      return temas;
    } catch (e) {
      return await _flashcardLocalService.getTemas();
    }
  }

  @override
  Future<List<Flashcard>> getCardsByTema(String temaId) async {
    try {
      final tema = await _flashcardApiService.getTema(temaId);
      return tema.cards;
    } catch (e) {
      return await _flashcardLocalService.getCardsByTema(temaId);
    }
  }

  @override
  Future<List<String>> getSavedTemaIds() {
    return _flashcardSavedService.getSavedIds();
  }

  @override
  Future<void> toggleSavedTema(FlashcardTema tema) async {
    await _flashcardSavedService.toggleSaved(tema.id);

    final savedIds = await _flashcardSavedService.getSavedIds();
    if (!savedIds.contains(tema.id)) return;

    await _flashcardLocalService.saveTemas([
      FlashcardTemaModel(
        id: tema.id,
        titulo: tema.titulo,
        categoria: tema.categoria,
        iconType: tema.iconType,
        cardsCount: tema.cardsCount,
      ),
    ]);

    try {
      final full = await _flashcardApiService.getTema(tema.id);
      await _flashcardLocalService.saveCardsOfTema(
        full.cards.cast<FlashcardModel>(),
      );
    } catch (_) {}
  }
}
