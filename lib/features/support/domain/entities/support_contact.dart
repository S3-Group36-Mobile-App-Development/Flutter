class SupportContact {
  final String id;
  final String? usuarioId;
  final String nombre;
  final String telefono;
  final String? relacion;
  final bool esContactoPanico;

  const SupportContact({
    required this.id,
    this.usuarioId,
    required this.nombre,
    required this.telefono,
    this.relacion,
    this.esContactoPanico = false,
  });
}
