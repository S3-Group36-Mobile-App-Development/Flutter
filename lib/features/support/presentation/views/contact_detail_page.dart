import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zenmind/core/theme/app_colors.dart';
import 'package:zenmind/features/support/domain/entities/support_contact.dart';

import '../viewmodels/support_view_model.dart';
import 'contact_form_page.dart';

class ContactDetailPage extends StatelessWidget {
  final String contactId;
  final SupportViewModel viewModel;

  const ContactDetailPage({
    super.key,
    required this.contactId,
    required this.viewModel,
  });

  SupportContact? get _contact {
    for (final contact in viewModel.contacts) {
      if (contact.id == contactId) return contact;
    }
    return null;
  }

  Future<void> _onEditPressed(BuildContext context) async {
    final fresh = await viewModel.loadContactForEdit(contactId);

    if (!context.mounted) return;

    if (fresh == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            viewModel.message ?? 'No se pudo abrir el contacto para editar.',
            style: GoogleFonts.livvic(color: Colors.white),
          ),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ContactFormPage(viewModel: viewModel, contact: fresh),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _onEditPressed(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            final contact = _contact;

            if (contact == null) {
              return Center(
                child: Text(
                  'Este contacto ya no está disponible.',
                  style: GoogleFonts.livvic(
                    fontSize: 15,
                    color: AppColors.coffe,
                  ),
                ),
              );
            }

            return Column(
              children: [
                if (!viewModel.isOnline) _buildOfflineBanner(),
                Expanded(child: _buildBody(context, contact)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SupportContact contact) {
    final isFavorite = viewModel.isFavorite(contact.id);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              Center(
                child: Container(
                  height: 96,
                  width: 96,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.clay.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 48,
                    color: AppColors.coffe,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                contact.nombre,
                textAlign: TextAlign.center,
                style: GoogleFonts.shortStack(
                  fontSize: 24,
                  color: AppColors.coffe,
                ),
              ),
              if (contact.relacion?.isNotEmpty == true) ...[
                const SizedBox(height: 4),
                Text(
                  contact.relacion!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.livvic(
                    fontSize: 14,
                    color: AppColors.coffe,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                contact.telefono,
                textAlign: TextAlign.center,
                style: GoogleFonts.livvic(fontSize: 16, color: AppColors.coffe),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => viewModel.toggleFavorite(contact.id),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.coffe,
                  side: const BorderSide(color: AppColors.coffe),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: Icon(
                  isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                ),
                label: Text(
                  isFavorite ? 'Quitar de favoritos' : 'Marcar como favorito',
                  style: GoogleFonts.shortStack(fontSize: 15),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton.icon(
              onPressed: () => viewModel.call(contact.telefono),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.clay,
                foregroundColor: AppColors.coffe,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.phone_in_talk_rounded, size: 26),
              label: Text(
                'Llamar',
                style: GoogleFonts.shortStack(fontSize: 20),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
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
              'Sin conexión. La edición se quedará guardada localmente hasta que regrese el internet.',
              style: GoogleFonts.livvic(fontSize: 13, color: AppColors.coffe),
            ),
          ),
        ],
      ),
    );
  }
}
