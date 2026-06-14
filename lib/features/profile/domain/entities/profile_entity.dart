import 'package:equatable/equatable.dart';

class ProfileEntity extends Equatable {
  const ProfileEntity({
    required this.uid,
    required this.fullName,
    required this.email,
    this.photoUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProfileEntity copyWith({
    String? fullName,
    String? photoUrl,
    DateTime? updatedAt,
    bool clearPhotoUrl = false,
  }) {
    return ProfileEntity(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [uid, fullName, email, photoUrl, createdAt, updatedAt];
}
