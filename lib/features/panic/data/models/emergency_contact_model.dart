import 'package:zenmind/features/panic/domain/entities/emergency_contact.dart';

class EmergencyContactModel extends EmergencyContact {
  EmergencyContactModel({
    required super.id,
    required super.nombre,
    required super.telefono,
    super.relacion,
  });

  factory EmergencyContactModel.fromJson(Map<String, dynamic> json) {
    return EmergencyContactModel(
      id: json['id'].toString(),
      nombre: json['nombre'] as String,
      telefono: json['telefono'] as String,
      relacion: json['relacion'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'telefono': telefono,
      'relacion': relacion,
    };
  }

  factory EmergencyContactModel.fromEntity(EmergencyContact contact) {
    return EmergencyContactModel(
      id: contact.id,
      nombre: contact.nombre,
      telefono: contact.telefono,
      relacion: contact.relacion,
    );
  }
}
