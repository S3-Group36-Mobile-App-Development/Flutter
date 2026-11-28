import 'package:zenmind/features/flashcards/data/models/flashcard_model.dart';
import 'package:zenmind/features/flashcards/domain/entities/flashcard_tema.dart';

class FlashcardTemaModel extends FlashcardTema {
  const FlashcardTemaModel({
    required super.id,
    required super.titulo,
    required super.categoria,
    super.iconType,
    super.cardsCount,
    super.cards,
  });

  factory FlashcardTemaModel.fromJson(Map<String, dynamic> json) {
    final rawCards = json['cards'] as List<dynamic>?;
    final cards = rawCards == null
        ? const <FlashcardModel>[]
        : rawCards
              .map((c) => FlashcardModel.fromJson(c as Map<String, dynamic>))
              .toList();

    return FlashcardTemaModel(
      id: json['id'].toString(),
      titulo: json['titulo'] as String,
      categoria: json['categoria'] as String,
      iconType: json['iconType'] as String?,
      cardsCount: (json['cardsCount'] as num?)?.toInt() ?? cards.length,
      cards: cards,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'categoria': categoria,
      'iconType': iconType,
      'cardsCount': cardsCount,
    };
  }
}
