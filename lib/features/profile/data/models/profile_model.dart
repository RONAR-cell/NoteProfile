import '../../domain/entities/profile_entity.dart';

class ProfileModel extends ProfileEntity {
  const ProfileModel({
    required super.uid,
    required super.fullName,
    required super.email,
    super.photoUrl,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ProfileModel.fromSupabase(Map<String, dynamic> data) {
    return ProfileModel(
      uid: data['id'] as String,
      fullName: data['full_name'] as String,
      email: data['email'] as String,
      photoUrl: data['photo_url'] as String?,
      createdAt: DateTime.parse(data['created_at'] as String),
      updatedAt: DateTime.parse(data['updated_at'] as String),
    );
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': uid,
      'full_name': fullName,
      'email': email,
      'photo_url': photoUrl,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }
}
