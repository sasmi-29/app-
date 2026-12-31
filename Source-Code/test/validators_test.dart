import 'package:flutter_test/flutter_test.dart';
import 'package:tevora/utils/validators.dart';

void main() {
  group('Validators', () {
    test('fullName rejects empty and short names', () {
      expect(Validators.fullName(''), isNotNull);
      expect(Validators.fullName('A'), isNotNull);
      expect(Validators.fullName('Maya Patel'), isNull);
    });

    test('neighbourhood rejects empty and short values', () {
      expect(Validators.neighbourhood(' '), isNotNull);
      expect(Validators.neighbourhood('X'), isNotNull);
      expect(Validators.neighbourhood('Oakridge'), isNull);
    });

    test('email validates format clearly', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('maya@tevora.local'), isNull);
    });

    test('newPassword enforces length, letter, and digit', () {
      expect(Validators.newPassword(''), isNotNull);
      expect(Validators.newPassword('short1'), isNotNull);
      expect(Validators.newPassword('onlyletters'), isNotNull);
      expect(Validators.newPassword('12345678'), isNotNull);
      expect(Validators.newPassword('SafePass1'), isNull);
    });

    test('confirmPassword checks exact match', () {
      expect(Validators.confirmPassword('', 'SafePass1'), isNotNull);
      expect(Validators.confirmPassword('OtherPass2', 'SafePass1'), isNotNull);
      expect(Validators.confirmPassword('SafePass1', 'SafePass1'), isNull);
    });
  });
}
