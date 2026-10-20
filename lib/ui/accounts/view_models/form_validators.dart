String? validateEmail(String? value) {
  final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  final email = value?.trim() ?? '';
  return emailPattern.hasMatch(email) ? null : 'Informe um e-mail válido.';
}

String normalizeEmail(String value) => value.trim().toLowerCase();
