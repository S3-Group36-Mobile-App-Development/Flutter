import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zenmind/core/theme/app_colors.dart';
import 'package:zenmind/features/support/domain/entities/emergency_line.dart';
import 'package:zenmind/features/support/domain/entities/support_contact.dart';

import '../viewmodels/support_view_model.dart';
import 'contact_detail_page.dart';
import 'contact_form_page.dart';

class SupportPage extends StatefulWidget {
  final SupportViewModel viewModel;

  const SupportPage({super.key, required this.viewModel});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  late final SupportViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel;
    _viewModel.initialize();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openCreate() {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ContactFormPage(viewModel: _viewModel)),
    );
  }

  Future<void> _openDetail(SupportContact contact) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ContactDetailPage(contactId: contact.id, viewModel: _viewModel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        backgroundColor: AppColors.ivory,
        foregroundColor: AppColors.coffe,
        title: Text('Volver', style: GoogleFonts.shortStack(fontSize: 18)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        backgroundColor: AppColors.clay,
        foregroundColor: AppColors.coffe,
        icon: const Icon(Icons.person_add_alt_1),
        label: Text('Nuevo', style: GoogleFonts.shortStack(fontSize: 16)),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            if (_viewModel.isLoading &&
                _viewModel.contacts.isEmpty &&
                _viewModel.lines.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.clay),
              );
            }

            return Column(
              children: [
                const SizedBox(height: 8),
                Text(
                  'R E D  D E  A P O Y O',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.shortStack(
                    fontSize: 18,
                    color: AppColors.coffe,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Personas y líneas a las que puedes recurrir',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.livvic(
                    fontSize: 14,
                    color: AppColors.coffe,
                  ),
                ),
                const SizedBox(height: 12),
                if (!_viewModel.isOnline) _buildOfflineBanner(),
                if (_viewModel.message != null) _buildMessageBanner(),
                Expanded(child: _buildList()),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList() {
    final contacts = _viewModel.contacts;
    final lines = _viewModel.lines;

    if (contacts.isEmpty && lines.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: AppColors.clay,
      onRefresh: _viewModel.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        children: [
          if (contacts.isNotEmpty) ...[
            _buildSectionTitle('Tus contactos'),
            const SizedBox(height: 12),
            for (final contact in contacts) ...[
              _buildContactCard(contact),
              const SizedBox(height: 12),
            ],
          ],
          if (lines.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildSectionTitle('Líneas de emergencia'),
            const SizedBox(height: 12),
            for (final line in lines) ...[
              _buildLineCard(line),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: GoogleFonts.shortStack(fontSize: 16, color: AppColors.coffe),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.groups_rounded, size: 56, color: AppColors.clay),
            const SizedBox(height: 16),
            Text(
              'Todavía no tienes contactos de apoyo.\n'
              'Agrega a alguien de confianza con el botón de abajo.',
              textAlign: TextAlign.center,
              style: GoogleFonts.livvic(fontSize: 15, color: AppColors.coffe),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(SupportContact contact) {
    final isFavorite = _viewModel.isFavorite(contact.id);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _openDetail(contact),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.peach.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.clay.withValues(alpha: 0.4)),
        ),
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              height: 46,
              width: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.clay.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.person_rounded, color: AppColors.coffe),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          contact.nombre,
                          style: GoogleFonts.shortStack(
                            fontSize: 17,
                            color: AppColors.coffe,
                          ),
                        ),
                      ),
                      if (isFavorite) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: AppColors.clay,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    contact.relacion?.isNotEmpty == true
                        ? '${contact.relacion} · ${contact.telefono}'
                        : contact.telefono,
                    style: GoogleFonts.livvic(
                      fontSize: 13,
                      color: AppColors.coffe,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.coffe),
          ],
        ),
      ),
    );
  }

  Widget _buildLineCard(EmergencyLine line) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _viewModel.call(line.telefono),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.leucal.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.clay.withValues(alpha: 0.4)),
        ),
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              height: 46,
              width: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.clay.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                color: AppColors.coffe,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.nombre,
                    style: GoogleFonts.shortStack(
                      fontSize: 16,
                      color: AppColors.coffe,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    line.descripcion?.isNotEmpty == true
                        ? '${line.telefono} · ${line.descripcion}'
                        : line.telefono,
                    style: GoogleFonts.livvic(
                      fontSize: 13,
                      color: AppColors.coffe,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.phone_rounded, color: AppColors.coffe),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange),
        color: Colors.orange.withValues(alpha: 0.08),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: Colors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'No tienes conexión. Los contactos se guardarán localmente mientras regresa el internet.',
              style: GoogleFonts.livvic(fontSize: 13, color: AppColors.coffe),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBanner() {
    final hasError = _viewModel.hasError;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hasError ? Colors.red : AppColors.clay),
        color: hasError
            ? Colors.red.withValues(alpha: 0.08)
            : AppColors.peach.withValues(alpha: 0.4),
      ),
      child: Row(
        children: [
          Icon(
            hasError ? Icons.error_outline : Icons.info_outline,
            color: hasError ? Colors.red : AppColors.coffe,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _viewModel.message!,
              style: GoogleFonts.livvic(fontSize: 13, color: AppColors.coffe),
            ),
          ),
        ],
      ),
    );
  }
}
