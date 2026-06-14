import 'package:flutter_test/flutter_test.dart';
import 'package:smart_notes/core/sanitizers/input_sanitizer.dart';
import 'package:smart_notes/core/validators/auth_validators.dart';
import 'package:smart_notes/core/validators/note_validators.dart';
import 'package:smart_notes/core/validators/profile_validators.dart';

void main() {
  group('AuthValidators', () {
    test('accepts valid email', () {
      expect(AuthValidators.validateEmail('student@gmail.com').isValid, isTrue);
    });

    test('rejects invalid email', () {
      expect(AuthValidators.validateEmail('student@gmail').isValid, isFalse);
      expect(AuthValidators.validateEmail('@gmail.com').isValid, isFalse);
      expect(AuthValidators.validateEmail('').isValid, isFalse);
    });

    test('password requirements checklist', () {
      final reqs = AuthValidators.checkPasswordRequirements('Abcdef1!');
      expect(reqs.isAllMet, isTrue);
    });
  });

  group('NoteValidators', () {
    test('rejects spaces-only content', () {
      expect(NoteValidators.validateContent('   ').isValid, isFalse);
    });

    test('accepts valid note', () {
      expect(
        NoteValidators.validateNoteForm(
          title: 'My Note',
          content: 'Hello',
        ).isValid,
        isTrue,
      );
    });
  });

  group('InputSanitizer', () {
    test('removes script tags', () {
      final sanitized = InputSanitizer.sanitize(
        "<script>alert('test')</script>Hello",
      );
      expect(sanitized.contains('<script>'), isFalse);
      expect(sanitized.contains('Hello'), isTrue);
    });

    test('detects malicious payloads', () {
      expect(
        InputSanitizer.containsMaliciousPayload('javascript:alert(1)'),
        isTrue,
      );
    });
  });

  group('ProfileValidators', () {
    test('validates image type and size', () {
      final valid = ProfileValidators.validateImage(
        extension: 'png',
        fileSizeBytes: 1024,
      );
      expect(valid.isValid, isTrue);

      final invalid = ProfileValidators.validateImage(
        extension: 'exe',
        fileSizeBytes: 1024,
      );
      expect(invalid.isValid, isFalse);
    });

    test('maps jpg and jpeg files to the storage bucket jpeg content type', () {
      expect(ProfileValidators.imageContentType('jpg'), 'image/jpeg');
      expect(ProfileValidators.imageContentType('jpeg'), 'image/jpeg');
      expect(ProfileValidators.imageContentType('.JPG'), 'image/jpeg');
      expect(ProfileValidators.imageContentType('png'), 'image/png');
    });

    test('resolves image extension from file name, path, or mime type', () {
      expect(
        ProfileValidators.resolveImageExtension(
          fileName: 'avatar.JPG',
          filePath: '/cache/image_picker_123',
          mimeType: null,
        ),
        'jpg',
      );
      expect(
        ProfileValidators.resolveImageExtension(
          fileName: '',
          filePath: '/cache/scaled_image_picker',
          mimeType: 'image/jpeg',
        ),
        'jpeg',
      );
      expect(
        ProfileValidators.resolveImageExtension(
          fileName: '',
          filePath: '/cache/profile.png',
          mimeType: null,
        ),
        'png',
      );
    });
  });
}
