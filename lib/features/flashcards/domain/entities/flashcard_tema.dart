import 'package:zenmind/features/flashcards/domain/entities/flashcard.dart';

class FlashcardTema {
  final String id;
  final String titulo;
  final String categoria;
  final String? iconType;
  final int cardsCount;
  final List<Flashcard> cards;

  const FlashcardTema({
    required this.id,
    required this.titulo,
    required this.categoria,
    this.iconType,
    this.cardsCount = 0,
    this.cards = const [],
  });
}
