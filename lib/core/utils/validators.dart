class Validators {
  Validators._();

  static String? username(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your username.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your password.';
    }
    return null;
  }

  static String? orderId(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter an order ID.';
    }
    final id = int.tryParse(trimmed);
    if (id == null || id <= 0) {
      return 'Enter a valid numeric order ID.';
    }
    return null;
  }
}
