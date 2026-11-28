class EmergencyContact {
  final String id;
  final String nombre;
  final String telefono;
  final String? relacion;

  EmergencyContact({
    required this.id,
    required this.nombre,
    required this.telefono,
    this.relacion,
  });
}
