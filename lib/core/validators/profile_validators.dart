import '../constants/app_constants.dart';
import 'validation_result.dart';

class ProfileImageValidation {
  const ProfileImageValidation({
    required this.isValid,
    this.error,
    this.fileTypeValid = false,
    this.fileSizeValid = false,
    this.fileTypeLabel,
    this.fileSizeLabel,
  });

  final bool isValid;
  final String? error;
  final bool fileTypeValid;
  final bool fileSizeValid;
  final String? fileTypeLabel;
  final String? fileSizeLabel;
}

class ProfileValidators {
  ProfileValidators._();

  static ValidationResult validateFullName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return const ValidationResult(
        isValid: false,
        error: 'Full name is required',
      );
    }
    if (trimmed.length < AppConstants.fullNameMinLength) {
      return ValidationResult(
        isValid: false,
        error:
            'Name must be at least ${AppConstants.fullNameMinLength} characters',
      );
    }
    if (trimmed.length > AppConstants.fullNameMaxLength) {
      return ValidationResult(
        isValid: false,
        error:
            'Name must be at most ${AppConstants.fullNameMaxLength} characters',
      );
    }
    return const ValidationResult(isValid: true);
  }

  static ProfileImageValidation validateImage({
    required String? extension,
    required int? fileSizeBytes,
  }) {
    if (extension == null || fileSizeBytes == null) {
      return const ProfileImageValidation(
        isValid: false,
        error: 'No image selected',
      );
    }

    final ext = extension.toLowerCase().replaceAll('.', '');
    final typeValid = AppConstants.allowedImageExtensions.contains(ext);
    final sizeValid = fileSizeBytes <= AppConstants.profileImageMaxBytes;

    final typeLabel = typeValid
        ? '${ext.toUpperCase()} File'
        : 'Unsupported file type';
    final sizeMb = (fileSizeBytes / (1024 * 1024)).toStringAsFixed(1);
    final sizeLabel = sizeValid ? '$sizeMb MB' : 'File exceeds 5 MB limit';

    if (!typeValid) {
      return ProfileImageValidation(
        isValid: false,
        error: 'Unsupported file type. Use JPG, JPEG, or PNG.',
        fileTypeValid: false,
        fileSizeValid: sizeValid,
        fileTypeLabel: typeLabel,
        fileSizeLabel: sizeLabel,
      );
    }

    if (!sizeValid) {
      return ProfileImageValidation(
        isValid: false,
        error: 'Image must be 5 MB or smaller.',
        fileTypeValid: true,
        fileSizeValid: false,
        fileTypeLabel: typeLabel,
        fileSizeLabel: sizeLabel,
      );
    }

    return ProfileImageValidation(
      isValid: true,
      fileTypeValid: true,
      fileSizeValid: true,
      fileTypeLabel: typeLabel,
      fileSizeLabel: sizeLabel,
    );
  }

  static String? imageContentType(String extension) {
    final ext = extension.toLowerCase().replaceAll('.', '');
    return switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      _ => null,
    };
  }

  static String? resolveImageExtension({
    required String? fileName,
    required String? filePath,
    required String? mimeType,
  }) {
    final mimeExtension = _extensionFromMimeType(mimeType);
    final nameExtension = _extensionFromPath(fileName);
    final pathExtension = _extensionFromPath(filePath);

    if (nameExtension != null) return nameExtension;
    if (pathExtension != null) return pathExtension;
    return mimeExtension;
  }

  static String? _extensionFromPath(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final filename = value.split(RegExp(r'[\\/]')).last;
    final dotIndex = filename.lastIndexOf('.');
    if (dotIndex < 0 || dotIndex == filename.length - 1) return null;

    final ext = filename.substring(dotIndex + 1).toLowerCase();
    return AppConstants.allowedImageExtensions.contains(ext) ? ext : null;
  }

  static String? _extensionFromMimeType(String? mimeType) {
    return switch (mimeType?.toLowerCase()) {
      'image/jpeg' || 'image/jpg' => 'jpeg',
      'image/png' => 'png',
      _ => null,
    };
  }
}
