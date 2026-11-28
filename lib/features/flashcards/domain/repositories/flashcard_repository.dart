import 'package:zenmind/features/flashcards/domain/entities/flashcard.dart';
import 'package:zenmind/features/flashcards/domain/entities/flashcard_tema.dart';

abstract class FlashcardRepository {
  Future<List<FlashcardTema>> getTemas();

  Future<List<Flashcard>> getCardsByTema(String temaId);

  Future<List<String>> getSavedTemaIds();

  Future<void> toggleSavedTema(FlashcardTema tema);
}
