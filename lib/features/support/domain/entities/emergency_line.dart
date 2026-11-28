class EmergencyLine {
  final String id;
  final String nombre;
  final String telefono;
  final String? pais;
  final String? descripcion;

  const EmergencyLine({
    required this.id,
    required this.nombre,
    required this.telefono,
    this.pais,
    this.descripcion,
  });
}
