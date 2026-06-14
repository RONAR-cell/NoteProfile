import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/error_messages.dart';
import '../../../../core/sanitizers/input_sanitizer.dart';
import '../../../../core/validators/profile_validators.dart';
import '../../domain/entities/profile_entity.dart';
import '../models/profile_model.dart';

class ProfileRemoteDataSource {
  ProfileRemoteDataSource(this._supabase);

  final SupabaseClient _supabase;

  Stream<ProfileEntity?> watchProfile(String uid) {
    return _supabase
        .from(AppConstants.profilesTable)
        .stream(primaryKey: ['id'])
        .eq('id', uid)
        .map((rows) {
          if (rows.isEmpty) return null;
          return ProfileModel.fromSupabase(rows.first);
        });
  }

  Future<ProfileEntity> updateProfile(ProfileEntity profile) async {
    final name = InputSanitizer.sanitize(profile.fullName);
    final validation = ProfileValidators.validateFullName(name);
    if (!validation.isValid) {
      throw ProfileException(
        validation.error ?? ErrorMessages.profileUpdateFailed,
      );
    }

    if (InputSanitizer.containsMaliciousPayload(profile.fullName)) {
      throw ProfileException(ErrorMessages.profileUpdateFailed);
    }

    final now = DateTime.now();
    final model = ProfileModel(
      uid: profile.uid,
      fullName: name,
      email: InputSanitizer.sanitizeEmail(profile.email),
      photoUrl: profile.photoUrl,
      createdAt: profile.createdAt,
      updatedAt: now,
    );

    await _supabase
        .from(AppConstants.profilesTable)
        .upsert(model.toSupabaseMap());

    if (_supabase.auth.currentUser?.id == profile.uid) {
      await _supabase.auth.updateUser(
        UserAttributes(
          data: {
            'full_name': name,
            if (profile.photoUrl != null) 'photo_url': profile.photoUrl,
          },
        ),
      );
    }

    return model;
  }

  Future<String> uploadProfilePhoto({
    required String uid,
    required Uint8List bytes,
    required String extension,
    required int fileSizeBytes,
  }) async {
    final validation = ProfileValidators.validateImage(
      extension: extension,
      fileSizeBytes: fileSizeBytes,
    );
    if (!validation.isValid) {
      throw ProfileException(
        validation.error ?? ErrorMessages.imageUploadFailed,
      );
    }

    final ext = extension.toLowerCase().replaceAll('.', '');
    final contentType = ProfileValidators.imageContentType(ext);
    if (contentType == null) {
      throw ProfileException(ErrorMessages.imageUploadFailed);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = '$uid/profile_$timestamp.$ext';
    try {
      await _supabase.storage
          .from(AppConstants.profilePhotosBucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: contentType),
          );
    } on StorageException catch (error) {
      throw ProfileException(_mapStorageError(error));
    }
    return _supabase.storage
        .from(AppConstants.profilePhotosBucket)
        .getPublicUrl(path);
  }

  String _mapStorageError(StorageException error) {
    final message = error.message.trim();
    if (message.isEmpty) return ErrorMessages.imageUploadFailed;

    final normalized = message.toLowerCase();
    if (normalized.contains('bucket not found') ||
        normalized.contains('not found')) {
      return 'Profile photo storage is not configured. Apply the Supabase migration for the profile-photos bucket.';
    }
    if (normalized.contains('row-level security') ||
        normalized.contains('permission') ||
        normalized.contains('unauthorized')) {
      return 'You do not have permission to upload this profile photo. Sign in again and try once more.';
    }
    if (normalized.contains('mime') || normalized.contains('file type')) {
      return 'Unsupported file type. Use JPG, JPEG, or PNG.';
    }
    return '${ErrorMessages.imageUploadFailed} $message';
  }
}

class ProfileException implements Exception {
  ProfileException(this.message);
  final String message;
}
