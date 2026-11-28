import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

class ProfileHeader extends StatelessWidget {
  final String nombre;
  final String? email;
  final String? subtitulo;

  const ProfileHeader({
    super.key,
    required this.nombre,
    this.email,
    this.subtitulo,
  });

  String get _iniciales {
    final partes = nombre
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (partes.isEmpty) return '?';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return (partes[0][0] + partes[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 44,
          backgroundColor: AppColors.clay,
          child: Text(
            _iniciales,
            style: GoogleFonts.shortStack(
              fontSize: 30,
              color: AppColors.ivory,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          nombre,
          textAlign: TextAlign.center,
          style: GoogleFonts.shortStack(fontSize: 20, color: AppColors.coffe),
        ),
        if (email != null && email!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            email!,
            style: GoogleFonts.livvic(fontSize: 14, color: AppColors.coffe),
          ),
        ],
        if (subtitulo != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitulo!,
            style: GoogleFonts.livvic(
              fontSize: 13,
              color: AppColors.coffe.withValues(alpha: 0.7),
            ),
          ),
        ],
      ],
    );
  }
}

class StreakCard extends StatelessWidget {
  final int actual;
  final int mejor;

  const StreakCard({super.key, required this.actual, required this.mejor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.peach,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StreakValue(
              icono: Icons.local_fire_department,
              valor: actual,
              etiqueta: 'Racha actual',
            ),
          ),
          Container(
            width: 1,
            height: 48,
            color: AppColors.clay.withValues(alpha: 0.4),
          ),
          Expanded(
            child: _StreakValue(
              icono: Icons.emoji_events_outlined,
              valor: mejor,
              etiqueta: 'Mejor racha',
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakValue extends StatelessWidget {
  final IconData icono;
  final int valor;
  final String etiqueta;

  const _StreakValue({
    required this.icono,
    required this.valor,
    required this.etiqueta,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, color: AppColors.clay, size: 26),
            const SizedBox(width: 6),
            Text(
              '$valor',
              style: GoogleFonts.shortStack(
                fontSize: 26,
                color: AppColors.coffe,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$etiqueta · ${valor == 1 ? 'día' : 'días'}',
          style: GoogleFonts.livvic(fontSize: 13, color: AppColors.coffe),
        ),
      ],
    );
  }
}

class ProfileSection extends StatelessWidget {
  final String titulo;
  final Widget child;
  final Widget? accion;

  const ProfileSection({
    super.key,
    required this.titulo,
    required this.child,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.leucal,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  titulo,
                  style: GoogleFonts.shortStack(
                    fontSize: 15,
                    letterSpacing: 1.5,
                    color: AppColors.coffe,
                  ),
                ),
              ),
              if (accion != null) accion!,
            ],
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}

class ProfileInfoRow extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;

  const ProfileInfoRow({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icono, size: 20, color: AppColors.clay),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  etiqueta,
                  style: GoogleFonts.livvic(
                    fontSize: 12,
                    color: AppColors.coffe.withValues(alpha: 0.7),
                  ),
                ),
                Text(
                  valor,
                  style: GoogleFonts.livvic(
                    fontSize: 15,
                    color: AppColors.coffe,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileStatusBanner extends StatelessWidget {
  final IconData icono;
  final String texto;
  final Color color;

  const ProfileStatusBanner({
    super.key,
    required this.icono,
    required this.texto,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icono, size: 20, color: AppColors.coffe),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: GoogleFonts.livvic(fontSize: 13, color: AppColors.coffe),
            ),
          ),
        ],
      ),
    );
  }
}
