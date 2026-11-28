class ContactValidators {
  ContactValidators._();

  static final RegExp _phoneRegExp = RegExp(r'^\+?[\d\s-]{7,20}$');

  static String? name(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Ingresa un nombre.';
    }

    if (text.length < 2) {
      return 'El nombre debe tener al menos 2 caracteres.';
    }

    if (text.length > 50) {
      return 'El nombre es demasiado largo.';
    }

    return null;
  }

  static String? phone(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Ingresa un teléfono.';
    }

    if (!_phoneRegExp.hasMatch(text)) {
      return 'Ingresa un teléfono válido.';
    }

    return null;
  }

  static String? relation(String? value) {
    final text = value?.trim() ?? '';

    if (text.length > 30) {
      return 'La relación es demasiado larga.';
    }

    return null;
  }
}
