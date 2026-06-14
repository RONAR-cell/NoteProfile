import 'package:flutter_test/flutter_test.dart';
import 'package:smart_notes/features/notes/data/models/note_model.dart';
import 'package:smart_notes/features/profile/data/models/profile_model.dart';

void main() {
  group('NoteModel Supabase serialization', () {
    test('maps snake_case Supabase row fields to note model', () {
      final note = NoteModel.fromSupabase({
        'id': 'note-1',
        'user_id': 'user-1',
        'title': 'Plan',
        'content': 'Ship Supabase migration',
        'created_at': '2026-06-12T10:00:00.000Z',
        'updated_at': '2026-06-12T11:00:00.000Z',
        'reminder_at': '2026-06-13T09:00:00.000Z',
        'notification_id': 42,
      });

      expect(note.id, 'note-1');
      expect(note.userId, 'user-1');
      expect(note.reminderAt, DateTime.parse('2026-06-13T09:00:00.000Z'));
      expect(note.notificationId, 42);
    });

    test('writes snake_case Supabase fields without generated id', () {
      final note = NoteModel(
        id: 'note-1',
        userId: 'user-1',
        title: 'Plan',
        content: 'Ship Supabase migration',
        createdAt: DateTime.utc(2026, 6, 12, 10),
        updatedAt: DateTime.utc(2026, 6, 12, 11),
      );

      expect(note.toSupabaseMap(), {
        'user_id': 'user-1',
        'title': 'Plan',
        'content': 'Ship Supabase migration',
        'created_at': '2026-06-12T10:00:00.000Z',
        'updated_at': '2026-06-12T11:00:00.000Z',
        'reminder_at': null,
        'notification_id': null,
      });
    });
  });

  group('ProfileModel Supabase serialization', () {
    test('maps snake_case Supabase row fields to profile model', () {
      final profile = ProfileModel.fromSupabase({
        'id': 'user-1',
        'full_name': 'Ada Lovelace',
        'email': 'ada@example.com',
        'photo_url': 'https://example.com/photo.png',
        'created_at': '2026-06-12T10:00:00.000Z',
        'updated_at': '2026-06-12T11:00:00.000Z',
      });

      expect(profile.uid, 'user-1');
      expect(profile.fullName, 'Ada Lovelace');
      expect(profile.photoUrl, 'https://example.com/photo.png');
    });

    test('writes snake_case Supabase fields', () {
      final profile = ProfileModel(
        uid: 'user-1',
        fullName: 'Ada Lovelace',
        email: 'ada@example.com',
        photoUrl: null,
        createdAt: DateTime.utc(2026, 6, 12, 10),
        updatedAt: DateTime.utc(2026, 6, 12, 11),
      );

      expect(profile.toSupabaseMap(), {
        'id': 'user-1',
        'full_name': 'Ada Lovelace',
        'email': 'ada@example.com',
        'photo_url': null,
        'created_at': '2026-06-12T10:00:00.000Z',
        'updated_at': '2026-06-12T11:00:00.000Z',
      });
    });
  });
}
