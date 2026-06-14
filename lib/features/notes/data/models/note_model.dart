import '../../domain/entities/note_entity.dart';

class NoteModel extends NoteEntity {
  const NoteModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.content,
    required super.createdAt,
    required super.updatedAt,
    super.reminderAt,
    super.notificationId,
  });

  factory NoteModel.fromSupabase(Map<String, dynamic> data) {
    return NoteModel(
      id: data['id'] as String,
      userId: data['user_id'] as String,
      title: data['title'] as String,
      content: data['content'] as String,
      createdAt: DateTime.parse(data['created_at'] as String),
      updatedAt: DateTime.parse(data['updated_at'] as String),
      reminderAt: data['reminder_at'] != null
          ? DateTime.parse(data['reminder_at'] as String)
          : null,
      notificationId: data['notification_id'] as int?,
    );
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'user_id': userId,
      'title': title,
      'content': content,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'reminder_at': reminderAt?.toUtc().toIso8601String(),
      'notification_id': notificationId,
    };
  }

  NoteEntity toEntity() => this;
}
