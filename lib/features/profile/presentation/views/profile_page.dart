import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/profile.dart';
import '../viewmodels/profile_view_model.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/profile_widgets.dart';

class ProfilePage extends StatefulWidget {
  final ProfileViewModel viewModel;

  const ProfilePage({super.key, required this.viewModel});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  ProfileViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_mostrarMensaje);
  }

  @override
  void dispose() {
    _vm.removeListener(_mostrarMensaje);
    super.dispose();
  }

  void _mostrarMensaje() {
    final mensaje = _vm.message;
    if (mensaje == null || !mounted) return;
    _vm.clearMessage();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensaje, style: GoogleFonts.livvic()),
          backgroundColor: AppColors.coffe,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.ivory,
        surfaceTintColor: AppColors.ivory,
        automaticallyImplyLeading: false,
        title: Text(
          'P E R F I L',
          style: GoogleFonts.shortStack(
            fontSize: 22,
            letterSpacing: 2,
            color: AppColors.clay,
          ),
        ),
      ),
      body: AnimatedBuilder(
        animation: _vm,
        builder: (context, _) {
          if (_vm.isLoading && _vm.profile == null && !_vm.isGuest) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.clay),
            );
          }

          return RefreshIndicator(
            color: AppColors.clay,
            onRefresh: _vm.refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: _vm.isGuest ? _contenidoInvitado() : _contenidoUsuario(),
            ),
          );
        },
      ),
    );
  }


  List<Widget> _contenidoUsuario() {
    final perfil = _vm.profile;
    if (perfil == null) {
      return [
        const SizedBox(height: 80),
        Text(
          'No pudimos cargar tu perfil. Desliza hacia abajo para intentar de nuevo.',
          textAlign: TextAlign.center,
          style: GoogleFonts.livvic(fontSize: 15, color: AppColors.coffe),
        ),
      ];
    }

    return [
      ..._banners(),
      const SizedBox(height: 8),
      ProfileHeader(
        nombre: perfil.nombreVisible,
        email: perfil.email,
        subtitulo: perfil.creadoEn == null
            ? null
            : 'En ZenMind desde ${_mesAnio(perfil.creadoEn!)}',
      ),
      const SizedBox(height: 20),
      StreakCard(actual: _vm.currentStreak, mejor: _vm.bestStreak),
      const SizedBox(height: 14),
      ProfileSection(
        titulo: 'I N F O R M A C I Ó N',
        accion: IconButton(
          icon: const Icon(Icons.edit_outlined, color: AppColors.clay),
          tooltip: 'Editar perfil',
          onPressed: _vm.isSaving ? null : () => _editar(perfil),
        ),
        child: Column(
          children: [
            ProfileInfoRow(
              icono: Icons.person_outline,
              etiqueta: 'Nombre visible',
              valor: perfil.nombreVisible,
            ),
            ProfileInfoRow(
              icono: Icons.account_balance_outlined,
              etiqueta: 'Institución',
              valor: perfil.institucionNombre ?? 'Sin definir',
            ),
            ProfileInfoRow(
              icono: Icons.school_outlined,
              etiqueta: 'Carrera',
              valor: perfil.departamentoNombre ?? 'Sin definir',
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      ProfileSection(
        titulo: 'P R I V A C I D A D',
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: AppColors.clay,
          value: perfil.consentimientoDatos,
          onChanged: _vm.isSaving ? null : _vm.setConsent,
          title: Text(
            'Compartir mis datos de forma anónima',
            style: GoogleFonts.livvic(fontSize: 15, color: AppColors.coffe),
          ),
          subtitle: Text(
            'Tu actividad se usa solo en estadísticas agregadas por carrera '
            '(grupos de 5 o más). Nunca se comparte tu nombre ni tu correo.',
            style: GoogleFonts.livvic(
              fontSize: 12,
              color: AppColors.coffe.withValues(alpha: 0.75),
            ),
          ),
        ),
      ),
      const SizedBox(height: 24),
      _botonPrincipal(
        texto: 'C E R R A R  S E S I Ó N',
        icono: Icons.logout,
        onPressed: _vm.isSaving ? null : _cerrarSesion,
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: _vm.isSaving ? null : _eliminarCuenta,
        child: Text(
          'Eliminar mi cuenta',
          style: GoogleFonts.livvic(
            fontSize: 14,
            color: const Color(0xFFB3261E),
          ),
        ),
      ),
    ];
  }

  List<Widget> _banners() {
    return [
      if (!_vm.isOnline)
        const ProfileStatusBanner(
          icono: Icons.wifi_off,
          texto:
              'Sin conexión. Puedes editar tu perfil: los cambios se guardan '
              'en tu teléfono y se envían cuando vuelva el internet.',
          color: AppColors.peach,
        ),
      if (_vm.hasPendingChanges)
        const ProfileStatusBanner(
          icono: Icons.cloud_upload_outlined,
          texto: 'Tienes cambios pendientes por sincronizar.',
          color: AppColors.eucalyptus,
        ),
    ];
  }

  List<Widget> _contenidoInvitado() {
    return [
      const SizedBox(height: 8),
      const ProfileHeader(
        nombre: 'Invitado',
        subtitulo: 'Tu progreso solo se guarda en este teléfono',
      ),
      const SizedBox(height: 20),
      StreakCard(actual: _vm.currentStreak, mejor: _vm.bestStreak),
      const SizedBox(height: 14),
      ProfileSection(
        titulo: 'C R E A  T U  C U E N T A',
        child: Padding(
          padding: const EdgeInsets.only(right: 8, top: 4),
          child: Text(
            'Con una cuenta puedes guardar tu progreso en la nube, elegir tu '
            'carrera y no perder tu racha si cambias de teléfono.',
            style: GoogleFonts.livvic(fontSize: 14, color: AppColors.coffe),
          ),
        ),
      ),
      const SizedBox(height: 24),
      _botonPrincipal(
        texto: 'I N I C I A R  S E S I Ó N',
        icono: Icons.login,
        onPressed: _vm.logout, // Sale del modo invitado y vuelve a Bienvenida.
      ),
    ];
  }


  Future<void> _editar(Profile perfil) async {
    final resultado = await EditProfileSheet.show(
      context,
      viewModel: _vm,
      profile: perfil,
    );
    if (resultado == null) return;

    await _vm.saveEdits(
      nombreVisible: resultado.nombreVisible,
      institution: resultado.institution,
      department: resultado.department,
    );
  }

  Future<void> _cerrarSesion() async {
    if (_vm.hasPendingChanges) {
      final confirmar = await _confirmar(
        titulo: '¿Cerrar sesión?',
        texto:
            'Tienes cambios del perfil que todavía no se han enviado. '
            'Si cierras sesión ahora se perderán.',
        accion: 'Cerrar sesión',
      );
      if (!confirmar) return;
    }
    await _vm.logout();
    if (mounted) Navigator.of(context).popUntil((ruta) => ruta.isFirst);
  }

  Future<void> _eliminarCuenta() async {
    final confirmar = await _confirmar(
      titulo: '¿Eliminar tu cuenta?',
      texto:
          'Se borrarán tu perfil, tus check-ins, sesiones y protocolos. '
          'Esta acción no se puede deshacer.',
      accion: 'Eliminar',
      destructiva: true,
    );
    if (!confirmar) return;

    final eliminada = await _vm.deleteAccount();
    if (eliminada && mounted) {
      Navigator.of(context).popUntil((ruta) => ruta.isFirst);
    }
  }

  Future<bool> _confirmar({
    required String titulo,
    required String texto,
    required String accion,
    bool destructiva = false,
  }) async {
    final respuesta = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.ivory,
        title: Text(titulo, style: GoogleFonts.shortStack(color: AppColors.coffe)),
        content: Text(texto, style: GoogleFonts.livvic(color: AppColors.coffe)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancelar', style: GoogleFonts.livvic(color: AppColors.coffe)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              accion,
              style: GoogleFonts.livvic(
                color: destructiva ? const Color(0xFFB3261E) : AppColors.clay,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    return respuesta ?? false;
  }

  Widget _botonPrincipal({
    required String texto,
    required IconData icono,
    required VoidCallback? onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icono, color: AppColors.coffe),
      label: Text(
        texto,
        style: GoogleFonts.shortStack(fontSize: 15, color: AppColors.coffe),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.clay,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  static const List<String> _meses = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
    'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  String _mesAnio(DateTime fecha) {
    final local = fecha.toLocal();
    return '${_meses[local.month - 1]} de ${local.year}';
  }
}
