import 'package:flutter_test/flutter_test.dart';
import 'package:smart_notes/core/sanitizers/input_sanitizer.dart';
import 'package:smart_notes/core/validators/auth_validators.dart';

void main() {
  test('email validation works', () {
    expect(AuthValidators.validateEmail('student@gmail.com').isValid, isTrue);
    expect(AuthValidators.validateEmail('invalid').isValid, isFalse);
  });

  test('sanitizer removes scripts', () {
    final result = InputSanitizer.sanitize("<script>alert('x')</script>Hi");
    expect(result.contains('script'), isFalse);
    expect(result.contains('Hi'), isTrue);
  });
}
