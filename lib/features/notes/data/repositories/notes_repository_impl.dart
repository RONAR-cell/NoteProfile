import '../../../../core/constants/error_messages.dart';
import '../../../../core/utils/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/notes_repository.dart';
import '../datasources/notes_remote_datasource.dart';

class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl(this._remote);

  final NotesRemoteDataSource _remote;

  @override
  Stream<List<NoteEntity>> watchNotes(String userId) {
    return _remote.watchNotes(userId);
  }

  @override
  Future<Result<NoteEntity>> createNote(NoteEntity note) async {
    try {
      final created = await _remote.createNote(note);
      return Success(created);
    } on NotesException catch (e) {
      return ErrorResult(Failure(e.message));
    } catch (_) {
      return const ErrorResult(Failure(ErrorMessages.saveNoteFailed));
    }
  }

  @override
  Future<Result<NoteEntity>> updateNote(NoteEntity note) async {
    try {
      final updated = await _remote.updateNote(note);
      return Success(updated);
    } on NotesException catch (e) {
      return ErrorResult(Failure(e.message));
    } catch (_) {
      return const ErrorResult(Failure(ErrorMessages.saveNoteFailed));
    }
  }

  @override
  Future<Result<void>> deleteNote({
    required String noteId,
    required String userId,
  }) async {
    try {
      await _remote.deleteNote(noteId: noteId, userId: userId);
      return const Success(null);
    } on NotesException catch (e) {
      return ErrorResult(Failure(e.message));
    } catch (_) {
      return const ErrorResult(Failure(ErrorMessages.deleteNoteFailed));
    }
  }
}
