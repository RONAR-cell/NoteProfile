import '../../../../core/utils/result.dart';
import '../entities/note_entity.dart';

abstract class NotesRepository {
  Stream<List<NoteEntity>> watchNotes(String userId);
  Future<Result<NoteEntity>> createNote(NoteEntity note);
  Future<Result<NoteEntity>> updateNote(NoteEntity note);
  Future<Result<void>> deleteNote({required String noteId, required String userId});
}
