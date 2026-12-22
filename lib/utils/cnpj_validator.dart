class CnpjValidator {
  /// Remove tudo que não for dígito numérico (0-9).
  static String clean(String input) {
    return input.replaceAll(RegExp(r'\D'), '');
  }

  /// Valida matematicamente um CNPJ (14 dígitos + dígitos verificadores).
  static bool isValid(String? input) {
    if (input == null) return false;

    final cnpj = clean(input);
    if (cnpj.length != 14) return false;

    // Bloqueia sequências repetidas (ex.: 00000000000000, 11111111111111)
    if (RegExp(r'^(\d)\1{13}$').hasMatch(cnpj)) return false;

    final digits = cnpj.split('').map(int.parse).toList();

    // Cálculo do 1º dígito verificador
    const weights1 = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    final sum1 = _weightedSum(digits, weights1);
    final check1 = _calculateDigit(sum1);
    if (digits[12] != check1) return false;

    // Cálculo do 2º dígito verificador
    const weights2 = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    final sum2 = _weightedSum(digits, weights2);
    final check2 = _calculateDigit(sum2);
    return digits[13] == check2;
  }

  /// Formata 14 dígitos para o padrão XX.XXX.XXX/XXXX-XX.
  static String format(String input) {
    final cnpj = clean(input);
    if (cnpj.length != 14) return input;
    return '${cnpj.substring(0, 2)}.'
        '${cnpj.substring(2, 5)}.'
        '${cnpj.substring(5, 8)}/'
        '${cnpj.substring(8, 12)}-'
        '${cnpj.substring(12, 14)}';
  }

  /// Validator pronto para usar direto no TextFormField do Flutter.
  static String? formValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Informe o CNPJ da organização.';
    }
    if (!isValid(value)) {
      return 'CNPJ inválido. Verifique os 14 números digitados.';
    }
    return null;
  }

  static int _weightedSum(List<int> digits, List<int> weights) {
    var sum = 0;
    for (var i = 0; i < weights.length; i++) {
      sum += digits[i] * weights[i];
    }
    return sum;
  }

  static int _calculateDigit(int sum) {
    final remainder = sum % 11;
    return remainder < 2 ? 0 : 11 - remainder;
  }
}