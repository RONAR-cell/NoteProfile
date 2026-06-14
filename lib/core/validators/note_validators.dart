import '../constants/app_constants.dart';
import 'validation_result.dart';

class NoteValidators {
  NoteValidators._();

  static ValidationResult validateTitle(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return const ValidationResult(isValid: false, error: 'Title is required');
    }
    if (trimmed.length < AppConstants.noteTitleMinLength) {
      return ValidationResult(
        isValid: false,
        error:
            'Title must be at least ${AppConstants.noteTitleMinLength} characters',
      );
    }
    if (trimmed.length > AppConstants.noteTitleMaxLength) {
      return ValidationResult(
        isValid: false,
        error:
            'Title must be at most ${AppConstants.noteTitleMaxLength} characters',
      );
    }
    return const ValidationResult(isValid: true);
  }

  static ValidationResult validateContent(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return const ValidationResult(
        isValid: false,
        error: 'Content cannot be empty or spaces only',
      );
    }
    if (trimmed.length < AppConstants.noteContentMinLength) {
      return const ValidationResult(
        isValid: false,
        error: 'Content is required',
      );
    }
    if (trimmed.length > AppConstants.noteContentMaxLength) {
      return ValidationResult(
        isValid: false,
        error:
            'Content must be at most ${AppConstants.noteContentMaxLength} characters',
      );
    }
    return const ValidationResult(isValid: true);
  }

  static ValidationResult validateNoteForm({
    required String title,
    required String content,
  }) {
    final titleResult = validateTitle(title);
    if (!titleResult.isValid) return titleResult;
    return validateContent(content);
  }
}
