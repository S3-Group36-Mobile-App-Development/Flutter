import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/profile.dart';
import '../viewmodels/profile_view_model.dart';

class EditProfileResult {
  final String nombreVisible;
  final Institution? institution;
  final Department? department;

  const EditProfileResult({
    required this.nombreVisible,
    this.institution,
    this.department,
  });
}

class EditProfileSheet extends StatefulWidget {
  final ProfileViewModel viewModel;
  final Profile profile;

  const EditProfileSheet({
    super.key,
    required this.viewModel,
    required this.profile,
  });

  static Future<EditProfileResult?> show(
    BuildContext context, {
    required ProfileViewModel viewModel,
    required Profile profile,
  }) {
    return showModalBottomSheet<EditProfileResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.ivory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => EditProfileSheet(viewModel: viewModel, profile: profile),
    );
  }

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  static const int _maxNombre = 40;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreController;

  String? _institucionId;
  String? _departamentoId;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(
      text: widget.profile.nombreVisible,
    );
    _institucionId = widget.profile.institucionId;
    _departamentoId = widget.profile.departamentoId;
    widget.viewModel.ensureInstitutionsLoaded();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Institution? _buscarInstitucion(List<Institution> lista, String? id) {
    if (id == null) return null;
    for (final i in lista) {
      if (i.id == id) return i;
    }
    return null;
  }

  Department? _buscarDepartamento(Institution? institucion, String? id) {
    if (institucion == null || id == null) return null;
    for (final d in institucion.departamentos) {
      if (d.id == id) return d;
    }
    return null;
  }

  void _guardar(List<Institution> instituciones) {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final institucion = _buscarInstitucion(instituciones, _institucionId);
    final departamento = _buscarDepartamento(institucion, _departamentoId);

    Navigator.of(context).pop(
      EditProfileResult(
        nombreVisible: _nombreController.text.trim(),
        institution: institucion,
        department: departamento,
      ),
    );
  }

  InputDecoration _decoracion(String etiqueta) {
    return InputDecoration(
      labelText: etiqueta,
      labelStyle: GoogleFonts.livvic(color: AppColors.coffe),
      filled: true,
      fillColor: AppColors.leucal,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inferior = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + inferior),
      child: AnimatedBuilder(
        animation: widget.viewModel,
        builder: (context, _) {
          final instituciones = widget.viewModel.institutions;
          final institucion = _buscarInstitucion(instituciones, _institucionId);
          final departamentos = institucion?.departamentos ?? const [];

          final departamentoValido =
              _buscarDepartamento(institucion, _departamentoId) != null
              ? _departamentoId
              : null;

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'E D I T A R  P E R F I L',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.shortStack(
                      fontSize: 18,
                      color: AppColors.clay,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nombreController,
                    maxLength: _maxNombre,
                    textCapitalization: TextCapitalization.words,
                    style: GoogleFonts.livvic(color: AppColors.coffe),
                    decoration: _decoracion('Nombre visible'),
                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return 'Escribe cómo quieres que te llamemos.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  if (instituciones.isEmpty)
                    _AvisoCatalogo(online: widget.viewModel.isOnline)
                  else ...[
                    DropdownButtonFormField<String>(
                      initialValue: institucion?.id,
                      isExpanded: true,
                      decoration: _decoracion('Institución'),
                      items: instituciones
                          .map(
                            (i) => DropdownMenuItem(
                              value: i.id,
                              child: Text(
                                i.nombre,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (id) => setState(() {
                        _institucionId = id;
                        _departamentoId = null;
                      }),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      key: ValueKey('carrera-${institucion?.id}'),
                      initialValue: departamentoValido,
                      isExpanded: true,
                      decoration: _decoracion('Carrera'),
                      hint: Text(
                        institucion == null
                            ? 'Primero elige la institución'
                            : 'Elige tu carrera',
                      ),
                      items: departamentos
                          .map(
                            (d) => DropdownMenuItem(
                              value: d.id,
                              child: Text(
                                d.nombre,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: departamentos.isEmpty
                          ? null
                          : (id) => setState(() => _departamentoId = id),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tu carrera solo se usa en estadísticas anónimas por '
                      'grupos de 5 o más estudiantes, y solo si das tu '
                      'consentimiento.',
                      style: GoogleFonts.livvic(
                        fontSize: 12,
                        color: AppColors.coffe.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => _guardar(instituciones),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.clay,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      'G U A R D A R',
                      style: GoogleFonts.shortStack(
                        fontSize: 16,
                        color: AppColors.coffe,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AvisoCatalogo extends StatelessWidget {
  final bool online;

  const _AvisoCatalogo({required this.online});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.peach,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        online
            ? 'Todavía no hay instituciones disponibles. Puedes guardar tu '
                  'nombre y elegir tu carrera más adelante.'
            : 'Conéctate a internet para cargar la lista de instituciones '
                  'y carreras. Tu nombre sí se puede guardar sin conexión.',
        style: GoogleFonts.livvic(fontSize: 13, color: AppColors.coffe),
      ),
    );
  }
}
