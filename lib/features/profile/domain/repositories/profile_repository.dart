import 'dart:typed_data';

import '../../../../core/utils/result.dart';
import '../entities/profile_entity.dart';

abstract class ProfileRepository {
  Stream<ProfileEntity?> watchProfile(String uid);
  Future<Result<ProfileEntity>> updateProfile(ProfileEntity profile);
  Future<Result<String>> uploadProfilePhoto({
    required String uid,
    required Uint8List bytes,
    required String extension,
    required int fileSizeBytes,
  });
}
