import 'package:zenmind/features/support/domain/entities/support_contact.dart';

class SupportContactModel extends SupportContact {
  const SupportContactModel({
    required super.id,
    super.usuarioId,
    required super.nombre,
    required super.telefono,
    super.relacion,
    super.esContactoPanico,
  });

  factory SupportContactModel.fromJson(Map<String, dynamic> json) {
    final panico = json['esContactoPanico'];

    return SupportContactModel(
      id: json['id'].toString(),
      usuarioId: json['usuarioId']?.toString(),
      nombre: json['nombre'] as String,
      telefono: json['telefono'] as String,
      relacion: json['relacion'] as String?,
      esContactoPanico: panico is bool ? panico : panico == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuarioId': usuarioId,
      'nombre': nombre,
      'telefono': telefono,
      'relacion': relacion,
      'esContactoPanico': esContactoPanico ? 1 : 0,
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'nombre': nombre,
      'telefono': telefono,
      'relacion': relacion,
      'esContactoPanico': esContactoPanico,
    };
  }

  factory SupportContactModel.fromEntity(SupportContact contact) {
    return SupportContactModel(
      id: contact.id,
      usuarioId: contact.usuarioId,
      nombre: contact.nombre,
      telefono: contact.telefono,
      relacion: contact.relacion,
      esContactoPanico: contact.esContactoPanico,
    );
  }
}
