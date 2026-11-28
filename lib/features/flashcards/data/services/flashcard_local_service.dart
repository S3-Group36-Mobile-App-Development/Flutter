import 'package:sqflite/sqflite.dart';
import 'package:zenmind/core/localDataBase/app_database.dart';
import 'package:zenmind/features/flashcards/data/models/flashcard_model.dart';
import 'package:zenmind/features/flashcards/data/models/flashcard_tema_model.dart';

class FlashcardLocalService {
  final AppDatabase _localdatabase;

  FlashcardLocalService({required this._localdatabase});

  Future<void> saveTemas(List<FlashcardTemaModel> temas) async {
    final batch = _localdatabase.database.batch();
    for (final tema in temas) {
      batch.insert(
        'flashcard_temas',
        tema.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<FlashcardTemaModel>> getTemas() async {
    final response = await _localdatabase.database.query('flashcard_temas');

    final List<FlashcardTemaModel> temas = [];
    for (final item in response) {
      temas.add(FlashcardTemaModel.fromJson(Map<String, dynamic>.from(item)));
    }
    return temas;
  }

  Future<void> saveCardsOfTema(List<FlashcardModel> cards) async {
    final batch = _localdatabase.database.batch();
    for (final card in cards) {
      batch.insert(
        'flashcards',
        card.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<FlashcardModel>> getCardsByTema(String temaId) async {
    final response = await _localdatabase.database.query(
      'flashcards',
      where: 'temaId = ?',
      whereArgs: [temaId],
    );

    final List<FlashcardModel> cards = [];
    for (final item in response) {
      cards.add(FlashcardModel.fromJson(Map<String, dynamic>.from(item)));
    }
    return cards;
  }
}
