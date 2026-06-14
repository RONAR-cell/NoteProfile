import 'dart:typed_data';

import '../../../../core/constants/error_messages.dart';
import '../../../../core/utils/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  Stream<ProfileEntity?> watchProfile(String uid) {
    return _remote.watchProfile(uid);
  }

  @override
  Future<Result<ProfileEntity>> updateProfile(ProfileEntity profile) async {
    try {
      final updated = await _remote.updateProfile(profile);
      return Success(updated);
    } on ProfileException catch (e) {
      return ErrorResult(Failure(e.message));
    } catch (_) {
      return const ErrorResult(Failure(ErrorMessages.profileUpdateFailed));
    }
  }

  @override
  Future<Result<String>> uploadProfilePhoto({
    required String uid,
    required Uint8List bytes,
    required String extension,
    required int fileSizeBytes,
  }) async {
    try {
      final url = await _remote.uploadProfilePhoto(
        uid: uid,
        bytes: bytes,
        extension: extension,
        fileSizeBytes: fileSizeBytes,
      );
      return Success(url);
    } on ProfileException catch (e) {
      return ErrorResult(Failure(e.message));
    } catch (error) {
      return ErrorResult(Failure('${ErrorMessages.imageUploadFailed} $error'));
    }
  }
}
