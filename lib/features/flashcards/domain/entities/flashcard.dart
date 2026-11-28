class Flashcard {
  final String id;
  final String? temaId;
  final String titulo;
  final String contenido;
  final String? fuente;
  final int likeCount;
  final int dislikeCount;

  const Flashcard({
    required this.id,
    this.temaId,
    required this.titulo,
    required this.contenido,
    this.fuente,
    this.likeCount = 0,
    this.dislikeCount = 0,
  });
}
