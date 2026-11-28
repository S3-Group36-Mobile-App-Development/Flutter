import '../../domain/entities/profile.dart';

class ProfileModel {
  ProfileModel._();

  static Profile fromJson(Map<String, dynamic> json) {
    final racha = json['racha'] as Map<String, dynamic>?;
    final institucion = json['institucion'] as Map<String, dynamic>?;
    final departamento = json['departamento'] as Map<String, dynamic>?;

    final fechaUltimo = DateTime.tryParse(
      racha?['fechaUltimoCheckin']?.toString() ?? '',
    );

    return Profile(
      id: json['id'].toString(),
      email: json['email'] as String? ?? '',
      nombreVisible: json['nombreVisible'] as String? ?? '',
      fotoPerfilUrl: json['fotoPerfilUrl'] as String?,
      consentimientoDatos: json['consentimientoDatos'] == true,
      creadoEn: DateTime.tryParse(json['creadoEn']?.toString() ?? ''),
      institucionId: _idOrNull(json['institucionId'] ?? institucion?['id']),
      institucionNombre: institucion?['nombre'] as String?,
      departamentoId: _idOrNull(json['departamentoId'] ?? departamento?['id']),
      departamentoNombre: departamento?['nombre'] as String?,
      rachaActual: _rachaVigente(
        _toInt(racha?['rachaActualDias']),
        fechaUltimo,
      ),
      rachaMejor: _toInt(racha?['rachaMasLargaDias']),
      fechaUltimoCheckin: fechaUltimo,
    );
  }

  static Map<String, dynamic> toJson(Profile profile) {
    return {
      'id': profile.id,
      'email': profile.email,
      'nombreVisible': profile.nombreVisible,
      'fotoPerfilUrl': profile.fotoPerfilUrl,
      'consentimientoDatos': profile.consentimientoDatos,
      'creadoEn': profile.creadoEn?.toIso8601String(),
      'institucionId': profile.institucionId,
      'departamentoId': profile.departamentoId,
      'institucion': profile.institucionId == null
          ? null
          : {'id': profile.institucionId, 'nombre': profile.institucionNombre},
      'departamento': profile.departamentoId == null
          ? null
          : {'id': profile.departamentoId, 'nombre': profile.departamentoNombre},
      'racha': {
        'rachaActualDias': profile.rachaActual,
        'rachaMasLargaDias': profile.rachaMejor,
        'fechaUltimoCheckin': profile.fechaUltimoCheckin?.toIso8601String(),
      },
    };
  }

  static String? _idOrNull(dynamic value) => value?.toString();

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _rachaVigente(int actual, DateTime? ultimo) {
    if (ultimo == null) return actual;

    final ahora = DateTime.now().toUtc();
    final hoy = DateTime.utc(ahora.year, ahora.month, ahora.day);
    final dia = DateTime.utc(ultimo.year, ultimo.month, ultimo.day);

    return hoy.difference(dia).inDays > 1 ? 0 : actual;
  }
}
