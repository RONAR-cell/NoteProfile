import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/error_messages.dart';
import '../../../../core/sanitizers/input_sanitizer.dart';
import '../../../../core/validators/note_validators.dart';
import '../../domain/entities/note_entity.dart';
import '../models/note_model.dart';

class NotesRemoteDataSource {
  NotesRemoteDataSource(this._supabase);

  final SupabaseClient _supabase;

  Stream<List<NoteEntity>> watchNotes(String userId) {
    return _supabase
        .from(AppConstants.notesTable)
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map((rows) {
          final notes = rows.map(NoteModel.fromSupabase).toList();
          notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          return notes;
        });
  }

  Future<NoteEntity> createNote(NoteEntity note) {
    return _saveNote(note, isCreate: true);
  }

  Future<NoteEntity> updateNote(NoteEntity note) {
    return _saveNote(note, isCreate: false);
  }

  Future<NoteEntity> _saveNote(
    NoteEntity note, {
    required bool isCreate,
  }) async {
    final title = InputSanitizer.sanitize(note.title);
    final content = InputSanitizer.sanitizeMultiline(note.content);

    final validation = NoteValidators.validateNoteForm(
      title: title,
      content: content,
    );
    if (!validation.isValid) {
      throw NotesException(validation.error ?? ErrorMessages.saveNoteFailed);
    }

    if (InputSanitizer.containsMaliciousPayload(note.title) ||
        InputSanitizer.containsMaliciousPayload(note.content)) {
      throw NotesException(ErrorMessages.saveNoteFailed);
    }

    final now = DateTime.now();
    final model = NoteModel(
      id: note.id,
      userId: note.userId,
      title: title,
      content: content,
      createdAt: isCreate ? now : note.createdAt,
      updatedAt: now,
      reminderAt: note.reminderAt,
      notificationId: note.notificationId,
    );

    if (isCreate) {
      final row = await _supabase
          .from(AppConstants.notesTable)
          .insert(model.toSupabaseMap())
          .select()
          .single();
      return NoteModel.fromSupabase(row);
    }

    final row = await _supabase
        .from(AppConstants.notesTable)
        .update(model.toSupabaseMap())
        .eq('id', note.id)
        .eq('user_id', note.userId)
        .select()
        .maybeSingle();
    if (row == null) {
      throw NotesException(ErrorMessages.saveNoteFailed);
    }
    return NoteModel.fromSupabase(row);
  }

  Future<void> deleteNote({
    required String noteId,
    required String userId,
  }) async {
    final row = await _supabase
        .from(AppConstants.notesTable)
        .delete()
        .eq('id', noteId)
        .eq('user_id', userId)
        .select('id')
        .maybeSingle();
    if (row == null) {
      throw NotesException(ErrorMessages.deleteNoteFailed);
    }
  }
}

class NotesException implements Exception {
  NotesException(this.message);
  final String message;
}
