

class Department {
  final String id;
  final String nombre;

  const Department({required this.id, required this.nombre});
}

class Institution {
  final String id;
  final String nombre;
  final String? tipo;
  final List<Department> departamentos;

  const Institution({
    required this.id,
    required this.nombre,
    this.tipo,
    this.departamentos = const [],
  });
}

const Object _sinCambio = Object();

class Profile {
  final String id;
  final String email;
  final String nombreVisible;
  final String? fotoPerfilUrl;
  final bool consentimientoDatos;
  final DateTime? creadoEn;

  final String? institucionId;
  final String? institucionNombre;
  final String? departamentoId;
  final String? departamentoNombre;

  final int rachaActual;
  final int rachaMejor;
  final DateTime? fechaUltimoCheckin;

  const Profile({
    required this.id,
    required this.email,
    required this.nombreVisible,
    this.fotoPerfilUrl,
    required this.consentimientoDatos,
    this.creadoEn,
    this.institucionId,
    this.institucionNombre,
    this.departamentoId,
    this.departamentoNombre,
    this.rachaActual = 0,
    this.rachaMejor = 0,
    this.fechaUltimoCheckin,
  });

  bool get tieneCarrera => departamentoId != null;

  Profile copyWith({
    String? nombreVisible,
    bool? consentimientoDatos,
    Object? institucionId = _sinCambio,
    Object? institucionNombre = _sinCambio,
    Object? departamentoId = _sinCambio,
    Object? departamentoNombre = _sinCambio,
  }) {
    return Profile(
      id: id,
      email: email,
      nombreVisible: nombreVisible ?? this.nombreVisible,
      fotoPerfilUrl: fotoPerfilUrl,
      consentimientoDatos: consentimientoDatos ?? this.consentimientoDatos,
      creadoEn: creadoEn,
      institucionId: identical(institucionId, _sinCambio)
          ? this.institucionId
          : institucionId as String?,
      institucionNombre: identical(institucionNombre, _sinCambio)
          ? this.institucionNombre
          : institucionNombre as String?,
      departamentoId: identical(departamentoId, _sinCambio)
          ? this.departamentoId
          : departamentoId as String?,
      departamentoNombre: identical(departamentoNombre, _sinCambio)
          ? this.departamentoNombre
          : departamentoNombre as String?,
      rachaActual: rachaActual,
      rachaMejor: rachaMejor,
      fechaUltimoCheckin: fechaUltimoCheckin,
    );
  }
}


class ProfileChanges {
  final Map<String, dynamic> perfil;
  final Map<String, dynamic>? institucion;

  const ProfileChanges({this.perfil = const {}, this.institucion});

  bool get isEmpty => perfil.isEmpty && institucion == null;
}

class ProfileSyncReport {
  final bool completado;
  final bool consentimientoActivado;
  final bool rechazadoPorServidor;

  const ProfileSyncReport({
    required this.completado,
    this.consentimientoActivado = false,
    this.rechazadoPorServidor = false,
  });
}
