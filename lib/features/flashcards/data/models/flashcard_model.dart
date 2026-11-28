import 'package:zenmind/features/flashcards/domain/entities/flashcard.dart';

class FlashcardModel extends Flashcard {
  const FlashcardModel({
    required super.id,
    super.temaId,
    required super.titulo,
    required super.contenido,
    super.fuente,
    super.likeCount,
    super.dislikeCount,
  });

  factory FlashcardModel.fromJson(Map<String, dynamic> json) {
    return FlashcardModel(
      id: json['id'].toString(),
      temaId: json['temaId']?.toString(),
      titulo: json['titulo'] as String,
      contenido: json['contenido'] as String,
      fuente: json['fuente'] as String?,
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      dislikeCount: (json['dislikeCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'temaId': temaId,
      'titulo': titulo,
      'contenido': contenido,
      'fuente': fuente,
      'likeCount': likeCount,
      'dislikeCount': dislikeCount,
    };
  }

  factory FlashcardModel.fromEntity(Flashcard flashcard) {
    return FlashcardModel(
      id: flashcard.id,
      temaId: flashcard.temaId,
      titulo: flashcard.titulo,
      contenido: flashcard.contenido,
      fuente: flashcard.fuente,
      likeCount: flashcard.likeCount,
      dislikeCount: flashcard.dislikeCount,
    );
  }
}
