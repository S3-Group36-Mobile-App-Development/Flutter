import 'package:zenmind/features/support/domain/entities/emergency_line.dart';

class EmergencyLineModel extends EmergencyLine {
  const EmergencyLineModel({
    required super.id,
    required super.nombre,
    required super.telefono,
    super.pais,
    super.descripcion,
  });

  factory EmergencyLineModel.fromJson(Map<String, dynamic> json) {
    return EmergencyLineModel(
      id: json['id'].toString(),
      nombre: json['nombre'] as String,
      telefono: json['telefono'] as String,
      pais: json['pais'] as String?,
      descripcion: json['descripcion'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'telefono': telefono,
      'pais': pais,
      'descripcion': descripcion,
    };
  }

  factory EmergencyLineModel.fromEntity(EmergencyLine line) {
    return EmergencyLineModel(
      id: line.id,
      nombre: line.nombre,
      telefono: line.telefono,
      pais: line.pais,
      descripcion: line.descripcion,
    );
  }
}
