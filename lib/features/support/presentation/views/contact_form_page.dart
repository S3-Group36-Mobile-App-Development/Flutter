import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zenmind/core/theme/app_colors.dart';
import 'package:zenmind/core/utils/contact_validators.dart';
import 'package:zenmind/features/support/domain/entities/support_contact.dart';

import '../viewmodels/support_view_model.dart';

class ContactFormPage extends StatefulWidget {
  final SupportViewModel viewModel;
  final SupportContact? contact;

  const ContactFormPage({super.key, required this.viewModel, this.contact});

  @override
  State<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends State<ContactFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreController;
  late final TextEditingController _telefonoController;
  late final TextEditingController _relacionController;
  late bool _esContactoPanico;

  bool get _isEditing => widget.contact != null;

  @override
  void initState() {
    super.initState();
    final contact = widget.contact;
    _nombreController = TextEditingController(text: contact?.nombre ?? '');
    _telefonoController = TextEditingController(text: contact?.telefono ?? '');
    _relacionController = TextEditingController(text: contact?.relacion ?? '');
    _esContactoPanico = contact?.esContactoPanico ?? false;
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

    final bool ok;
    if (_isEditing) {
      ok = await widget.viewModel.updateContact(
        original: widget.contact!,
        nombre: _nombreController.text,
        telefono: _telefonoController.text,
        relacion: _relacionController.text,
        esContactoPanico: _esContactoPanico,
      );
    } else {
      ok = await widget.viewModel.saveContact(
        nombre: _nombreController.text,
        telefono: _telefonoController.text,
        relacion: _relacionController.text,
        esContactoPanico: _esContactoPanico,
      );
    }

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
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) {
            return Column(
              children: [
                if (!widget.viewModel.isOnline) _buildOfflineBanner(),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                      children: [
                        Text(
                          'Nombre',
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
                          decoration: _inputDecoration('Ej. +50588887777'),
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
                          decoration: _inputDecoration(
                            'Ej. Familiar, amigo...',
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildPanicSwitch(),
                      ],
                    ),
                  ),
                ),
                _buildSaveButton(),
                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPanicSwitch() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.peach.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.clay.withValues(alpha: 0.4)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Usar en el botón de pánico',
              style: GoogleFonts.livvic(fontSize: 15, color: AppColors.coffe),
            ),
          ),
          Switch(
            value: _esContactoPanico,
            activeThumbColor: AppColors.clay,
            onChanged: (value) => setState(() => _esContactoPanico = value),
          ),
        ],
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
              'Sin conexión. El contacto se guardará localmente hasta que regrese el internet.',
              style: GoogleFonts.livvic(fontSize: 13, color: AppColors.coffe),
            ),
          ),
        ],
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
