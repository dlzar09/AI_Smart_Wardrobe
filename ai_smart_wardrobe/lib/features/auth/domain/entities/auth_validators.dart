/// Form rules shared by sign-in and sign-up. Each returns an error message,
/// or `null` when the value is valid.
abstract final class AuthValidators {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final _digitPattern = RegExp(r'\d');

  static String? fullName(String value) =>
      value.trim().length < 2 ? 'Enter your full name' : null;

  static String? email(String value) {
    if (value.trim().isEmpty) return 'Enter your email';
    if (!_emailPattern.hasMatch(value.trim())) return 'Enter a valid email';
    return null;
  }

  /// Sign-in only checks that a password was typed.
  static String? existingPassword(String value) =>
      value.isEmpty ? 'Enter your password' : null;

  /// Sign-up rule from the design: "8+ characters with at least one number".
  static String? newPassword(String value) {
    if (value.length < 8 || !_digitPattern.hasMatch(value)) {
      return 'Use 8+ characters with at least one number';
    }
    return null;
  }
}
