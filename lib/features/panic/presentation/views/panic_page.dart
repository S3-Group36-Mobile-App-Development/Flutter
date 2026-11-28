import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zenmind/core/theme/app_colors.dart';
import 'package:zenmind/core/utils/contact_validators.dart';

import '../viewmodels/panic_view_model.dart';

class PanicPage extends StatefulWidget {
  final PanicViewModel viewModel;

  const PanicPage({super.key, required this.viewModel});

  @override
  State<PanicPage> createState() => _PanicPageState();
}

class _PanicPageState extends State<PanicPage> {
  late final PanicViewModel _viewModel;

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

  Future<void> _openContactForm() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _ContactFormPage(viewModel: _viewModel),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.ivory,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Eliminar contacto',
            textAlign: TextAlign.center,
            style: GoogleFonts.shortStack(fontSize: 18, color: AppColors.coffe),
          ),
          content: Text(
            '¿Seguro que quieres quitar a esta persona de tu botón de pánico?',
            textAlign: TextAlign.center,
            style: GoogleFonts.livvic(fontSize: 15, color: AppColors.coffe),
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'Cancelar',
                style: GoogleFonts.livvic(color: AppColors.coffe),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                'Eliminar',
                style: GoogleFonts.livvic(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _viewModel.deleteContact();
    }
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
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            if (_viewModel.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.clay),
              );
            }

            return Column(
              children: [
                const SizedBox(height: 8),
                Text(
                  'P Á N I C O',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.shortStack(
                    fontSize: 18,
                    color: AppColors.coffe,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Alguien a quien llamar cuando lo necesites',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.livvic(
                    fontSize: 14,
                    color: AppColors.coffe,
                  ),
                ),
                const SizedBox(height: 12),
                if (!_viewModel.isOnline) _buildOfflineBanner(),
                if (_viewModel.message != null) _buildMessageBanner(),
                Expanded(
                  child: _viewModel.hasContact
                      ? _buildContactView()
                      : _buildEmptyState(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.contact_phone_rounded,
              size: 56,
              color: AppColors.clay,
            ),
            const SizedBox(height: 16),
            Text(
              'Todavía no tienes un contacto guardado.\n'
              'Agrega a alguien de confianza para llamarlo con un toque.',
              textAlign: TextAlign.center,
              style: GoogleFonts.livvic(fontSize: 15, color: AppColors.coffe),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _openContactForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.clay,
                  foregroundColor: AppColors.coffe,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.add),
                label: Text(
                  'Agregar contacto',
                  style: GoogleFonts.shortStack(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactView() {
    final contact = _viewModel.contact!;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: Column(
            children: [
              Text(
                contact.nombre,
                textAlign: TextAlign.center,
                style: GoogleFonts.shortStack(
                  fontSize: 22,
                  color: AppColors.coffe,
                ),
              ),
              if (contact.relacion != null && contact.relacion!.isNotEmpty) ...[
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
              const SizedBox(height: 6),
              Text(
                contact.telefono,
                textAlign: TextAlign.center,
                style: GoogleFonts.livvic(fontSize: 16, color: AppColors.coffe),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: GestureDetector(
              onTap: _viewModel.callContact,
              child: Container(
                height: 280,
                width: 280,
                decoration: const BoxDecoration(
                  color: AppColors.clay,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ClipOval(
                        child: Image.asset(
                          'lib/core/assets/images/panic_button.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Llamar',
                      style: GoogleFonts.shortStack(
                        fontSize: 24,
                        color: AppColors.coffe,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openContactForm,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.coffe,
                    side: const BorderSide(color: AppColors.coffe),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.edit),
                  label: Text(
                    'Editar',
                    style: GoogleFonts.shortStack(fontSize: 15),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _confirmDelete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.coffe,
                    side: const BorderSide(color: AppColors.coffe),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(
                    'Quitar',
                    style: GoogleFonts.shortStack(fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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
              'No tienes conexión',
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

class _ContactFormPage extends StatefulWidget {
  final PanicViewModel viewModel;

  const _ContactFormPage({required this.viewModel});

  @override
  State<_ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends State<_ContactFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreController;
  late final TextEditingController _telefonoController;
  late final TextEditingController _relacionController;

  bool get _isEditing => widget.viewModel.hasContact;

  @override
  void initState() {
    super.initState();
    final contact = widget.viewModel.contact;
    _nombreController = TextEditingController(text: contact?.nombre ?? '');
    _telefonoController = TextEditingController(text: contact?.telefono ?? '');
    _relacionController = TextEditingController(text: contact?.relacion ?? '');
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    _relacionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final ok = await widget.viewModel.saveContact(
      nombre: _nombreController.text,
      telefono: _telefonoController.text,
      relacion: _relacionController.text,
    );

    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            widget.viewModel.message ?? 'No se pudo guardar el contacto.',
            style: GoogleFonts.livvic(color: Colors.white),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        backgroundColor: AppColors.ivory,
        foregroundColor: AppColors.coffe,
        title: Text(
          _isEditing ? 'Editar contacto' : 'Nuevo contacto',
          style: GoogleFonts.shortStack(fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  children: [
                    Text(
                      '¿A quién llamamos?',
                      style: GoogleFonts.shortStack(
                        fontSize: 16,
                        color: AppColors.coffe,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nombreController,
                      maxLength: 50,
                      validator: ContactValidators.name,
                      style: GoogleFonts.livvic(
                        fontSize: 16,
                        color: AppColors.coffe,
                      ),
                      decoration: _inputDecoration('Ej. Mamá'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Número de teléfono',
                      style: GoogleFonts.shortStack(
                        fontSize: 16,
                        color: AppColors.coffe,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _telefonoController,
                      keyboardType: TextInputType.phone,
                      maxLength: 20,
                      validator: ContactValidators.phone,
                      style: GoogleFonts.livvic(
                        fontSize: 16,
                        color: AppColors.coffe,
                      ),
                      decoration: _inputDecoration('Ej. 3001234567'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Relación (opcional)',
                      style: GoogleFonts.shortStack(
                        fontSize: 16,
                        color: AppColors.coffe,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _relacionController,
                      maxLength: 30,
                      validator: ContactValidators.relation,
                      style: GoogleFonts.livvic(
                        fontSize: 16,
                        color: AppColors.coffe,
                      ),
                      decoration: _inputDecoration('Ej. Terapeuta, hermano...'),
                    ),
                  ],
                ),
              ),
            ),
            _buildSaveButton(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    final isSaving = widget.viewModel.isSaving;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: isSaving ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.clay,
            foregroundColor: AppColors.coffe,
            disabledBackgroundColor: AppColors.clay.withValues(alpha: 0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: isSaving
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.coffe,
                  ),
                )
              : Text(
                  _isEditing ? 'Guardar cambios' : 'Guardar contacto',
                  style: GoogleFonts.shortStack(fontSize: 18),
                ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      counterText: '',
      hintStyle: GoogleFonts.livvic(
        fontSize: 16,
        color: AppColors.coffe.withValues(alpha: 0.5),
      ),
      filled: true,
      fillColor: AppColors.peach.withValues(alpha: 0.4),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.clay.withValues(alpha: 0.4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.clay),
      ),
    );
  }
}
