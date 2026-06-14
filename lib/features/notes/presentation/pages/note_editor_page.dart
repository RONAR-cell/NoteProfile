import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/error_messages.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/validators/note_validators.dart';
import '../../../../services/notification_service.dart';
import '../../../../shared/widgets/character_counter.dart';
import '../../../../shared/widgets/loading_button.dart';
import '../../../../shared/widgets/validated_text_field.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/note_entity.dart';
import '../providers/notes_providers.dart';

class NoteEditorPage extends ConsumerStatefulWidget {
  const NoteEditorPage({super.key, this.existingNote});

  final NoteEntity? existingNote;

  @override
  ConsumerState<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends ConsumerState<NoteEditorPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  DateTime? _reminderAt;
  bool _isLoading = false;
  String? _titleError;
  String? _contentError;

  bool get _isEditing => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existingNote?.title ?? '',
    );
    _contentController = TextEditingController(
      text: widget.existingNote?.content ?? '',
    );
    _reminderAt = widget.existingNote?.reminderAt;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _validateTitle(String value) {
    setState(() => _titleError = NoteValidators.validateTitle(value).error);
  }

  void _validateContent(String value) {
    setState(() => _contentError = NoteValidators.validateContent(value).error);
  }

  bool get _isFormValid => NoteValidators.validateNoteForm(
    title: _titleController.text,
    content: _contentController.text,
  ).isValid;

  Future<void> _pickReminder() async {
    final now = DateTime.now();
    final initialDate = _reminderAt ?? now.add(const Duration(hours: 1));

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );
    if (time == null || !mounted) return;

    final scheduled = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (scheduled.isBefore(now)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reminder must be in the future')),
      );
      return;
    }
    setState(() => _reminderAt = scheduled);
  }

  Future<void> _save() async {
    _validateTitle(_titleController.text);
    _validateContent(_contentController.text);
    if (!_isFormValid) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isLoading = true);
    final repo = ref.read(notesRepositoryProvider);
    final notificationService = ref.read(notificationServiceProvider);

    var notificationId = widget.existingNote?.notificationId;
    try {
      if (_reminderAt != null) {
        final granted = await notificationService.requestPermissions();
        if (!granted) {
          if (mounted) {
            setState(() => _isLoading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(ErrorMessages.notificationPermissionDenied),
              ),
            );
          }
          return;
        }
        notificationId ??= DateTime.now().millisecondsSinceEpoch.remainder(
          100000,
        );
        await notificationService.scheduleReminder(
          id: notificationId,
          title: _titleController.text.trim(),
          body: _contentController.text.trim().isEmpty
              ? 'Reminder for ${_titleController.text.trim()}'
              : _contentController.text.trim(),
          scheduledAt: _reminderAt!,
        );
      } else if (notificationId != null) {
        await notificationService.cancelReminder(notificationId);
        notificationId = null;
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to schedule reminder.')),
        );
      }
      return;
    }

    final note = NoteEntity(
      id: widget.existingNote?.id ?? '',
      userId: user.uid,
      title: _titleController.text,
      content: _contentController.text,
      createdAt: widget.existingNote?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      reminderAt: _reminderAt,
      notificationId: notificationId,
    );

    final result = _isEditing
        ? await repo.updateNote(note)
        : await repo.createNote(note);

    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case Success():
        ref.invalidate(notesStreamProvider);
        context.pop();
      case ErrorResult(:final failure):
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMd().add_jm();

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Note' : 'New Note')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ValidatedTextField(
              controller: _titleController,
              label: 'Title',
              errorText: _titleError,
              onChanged: (v) {
                _validateTitle(v);
                setState(() {});
              },
            ),
            CharacterCounter(
              label: 'Title',
              current: _titleController.text.length,
              max: AppConstants.noteTitleMaxLength,
            ),
            const SizedBox(height: 16),
            ValidatedTextField(
              controller: _contentController,
              label: 'Content',
              maxLines: 10,
              errorText: _contentError,
              onChanged: (v) {
                _validateContent(v);
                setState(() {});
              },
            ),
            CharacterCounter(
              label: 'Content',
              current: _contentController.text.length,
              max: AppConstants.noteContentMaxLength,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _pickReminder,
              icon: const Icon(Icons.notifications_outlined),
              label: Text(
                _reminderAt == null
                    ? 'Set Reminder'
                    : 'Reminder: ${dateFormat.format(_reminderAt!)}',
              ),
            ),
            if (_reminderAt != null)
              TextButton(
                onPressed: () => setState(() => _reminderAt = null),
                child: const Text('Remove Reminder'),
              ),
            const SizedBox(height: 24),
            LoadingButton(
              onPressed: _isFormValid && !_isLoading ? _save : null,
              isLoading: _isLoading,
              label: 'Save',
            ),
          ],
        ),
      ),
    );
  }
}
