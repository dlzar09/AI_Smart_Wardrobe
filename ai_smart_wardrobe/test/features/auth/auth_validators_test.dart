import 'package:ai_smart_wardrobe/features/auth/domain/entities/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthValidators', () {
    test('email', () {
      expect(AuthValidators.email(''), isNotNull);
      expect(AuthValidators.email('sara@'), isNotNull);
      expect(AuthValidators.email('sara.karim@hey.com'), isNull);
      expect(AuthValidators.email('  sara@hey.com '), isNull);
    });

    test('new password needs 8+ characters and a number', () {
      expect(AuthValidators.newPassword('short1'), isNotNull);
      expect(AuthValidators.newPassword('longenough'), isNotNull);
      expect(AuthValidators.newPassword('longenough1'), isNull);
    });

    test('full name', () {
      expect(AuthValidators.fullName(' '), isNotNull);
      expect(AuthValidators.fullName('Sara Karim'), isNull);
    });
  });
}
