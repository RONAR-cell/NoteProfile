class ValidationResult {
  const ValidationResult({required this.isValid, this.error});

  final bool isValid;
  final String? error;
}
