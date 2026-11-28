import 'dart:convert';

import '../../domain/entities/profile.dart';

class InstitutionModel {
  InstitutionModel._();

  static List<Institution> listFromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return listFromJson(decoded);
  }

  static List<Institution> listFromJson(List<dynamic> data) {
    final instituciones = <Institution>[];

    for (final item in data) {
      if (item is! Map) continue;

      final departamentos = <Department>[];
      final rawDepartamentos = item['departamentos'];
      if (rawDepartamentos is List) {
        for (final d in rawDepartamentos) {
          if (d is! Map || d['id'] == null) continue;
          departamentos.add(
            Department(
              id: d['id'].toString(),
              nombre: d['nombre']?.toString() ?? '',
            ),
          );
        }
      }

      departamentos.sort((a, b) => a.nombre.compareTo(b.nombre));

      if (item['id'] == null) continue;
      instituciones.add(
        Institution(
          id: item['id'].toString(),
          nombre: item['nombre']?.toString() ?? '',
          tipo: item['tipo']?.toString(),
          departamentos: departamentos,
        ),
      );
    }

    instituciones.sort((a, b) => a.nombre.compareTo(b.nombre));
    return instituciones;
  }
}
