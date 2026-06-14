import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/error_messages.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/validators/profile_validators.dart';
import '../../../../shared/widgets/loading_button.dart';
import '../../../../shared/widgets/validated_text_field.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/profile_entity.dart';
import '../providers/profile_providers.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _nameController = TextEditingController();
  final _picker = ImagePicker();
  Uint8List? _previewImageBytes;
  String? _selectedExtension;
  int? _selectedFileSize;
  String? _latestPhotoUrl;
  String? _nameError;
  ProfileImageValidation? _imageValidation;
  bool _isLoading = false;
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _initializeName(ProfileEntity? profile, UserEntity? user) {
    if (_initialized) return;
    if (profile != null) {
      _nameController.text = profile.fullName;
      _initialized = true;
    } else if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      _nameController.text = user.displayName!;
      _initialized = true;
    }
  }

  void _validateName(String value) {
    setState(
      () => _nameError = ProfileValidators.validateFullName(value).error,
    );
  }

  bool get _isFormValid {
    final nameValid = ProfileValidators.validateFullName(
      _nameController.text,
    ).isValid;
    final imageValid =
        _previewImageBytes == null || (_imageValidation?.isValid ?? false);
    return nameValid && imageValid;
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (picked == null) return;

    final ext = ProfileValidators.resolveImageExtension(
      fileName: picked.name,
      filePath: picked.path,
      mimeType: picked.mimeType,
    );
    final size = await picked.length();
    final bytes = await picked.readAsBytes();
    final validation = ProfileValidators.validateImage(
      extension: ext,
      fileSizeBytes: size,
    );

    setState(() {
      _previewImageBytes = bytes;
      _selectedExtension = ext;
      _selectedFileSize = size;
      _imageValidation = validation;
    });
  }

  Future<void> _save() async {
    _validateName(_nameController.text);
    if (!_isFormValid) return;

    final user = ref.read(currentUserProvider);
    final profileAsync = ref.read(profileStreamProvider).value;
    if (user == null) return;

    setState(() => _isLoading = true);
    final repo = ref.read(profileRepositoryProvider);

    String? photoUrl = profileAsync?.photoUrl;
    if (_previewImageBytes != null &&
        _selectedExtension != null &&
        _selectedFileSize != null &&
        (_imageValidation?.isValid ?? false)) {
      final uploadResult = await repo.uploadProfilePhoto(
        uid: user.uid,
        bytes: _previewImageBytes!,
        extension: _selectedExtension!,
        fileSizeBytes: _selectedFileSize!,
      );
      switch (uploadResult) {
        case Success(:final data):
          photoUrl = data;
        case ErrorResult(:final failure):
          if (mounted) {
            setState(() => _isLoading = false);
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(failure.message)));
          }
          return;
      }
    }

    final profile = ProfileEntity(
      uid: user.uid,
      fullName: _nameController.text,
      email: user.email,
      photoUrl: photoUrl,
      createdAt: profileAsync?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final result = await repo.updateProfile(profile);
    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case Success():
        setState(() {
          _latestPhotoUrl = profile.photoUrl;
          _previewImageBytes = null;
          _selectedExtension = null;
          _selectedFileSize = null;
          _imageValidation = null;
        });
        ref.invalidate(profileStreamProvider);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profile updated')));
      case ErrorResult(:final failure):
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileStreamProvider);
    final user = ref.watch(currentUserProvider);

    _initializeName(profileAsync.value, user);

    final photoUrl =
        _latestPhotoUrl ?? profileAsync.value?.photoUrl ?? user?.photoUrl;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(ErrorMessages.generic)),
        data: (_) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 56,
                      backgroundImage: _previewImageBytes != null
                          ? MemoryImage(_previewImageBytes!)
                          : (photoUrl != null ? NetworkImage(photoUrl) : null)
                                as ImageProvider?,
                      child: _previewImageBytes == null && photoUrl == null
                          ? const Icon(Icons.person, size: 48)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: IconButton.filled(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.camera_alt_outlined),
                      ),
                    ),
                  ],
                ),
              ),
              if (_imageValidation != null) ...[
                const SizedBox(height: 16),
                _ValidationChip(
                  valid: _imageValidation!.fileTypeValid,
                  label: _imageValidation!.fileTypeLabel ?? '',
                ),
                _ValidationChip(
                  valid: _imageValidation!.fileSizeValid,
                  label: _imageValidation!.fileSizeLabel ?? '',
                ),
              ],
              const SizedBox(height: 24),
              ValidatedTextField(
                controller: _nameController,
                label: 'Full Name',
                errorText: _nameError,
                onChanged: (v) {
                  _validateName(v);
                  setState(() {});
                },
              ),
              CharacterCounterInline(
                current: _nameController.text.length,
                max: AppConstants.fullNameMaxLength,
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.email_outlined),
                title: const Text('Email'),
                subtitle: Text(user?.email ?? ''),
              ),
              const SizedBox(height: 24),
              LoadingButton(
                onPressed: _isFormValid && !_isLoading ? _save : null,
                isLoading: _isLoading,
                label: 'Save Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ValidationChip extends StatelessWidget {
  const _ValidationChip({required this.valid, required this.label});

  final bool valid;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            valid ? Icons.check_circle : Icons.cancel,
            size: 18,
            color: valid ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}

class CharacterCounterInline extends StatelessWidget {
  const CharacterCounterInline({
    super.key,
    required this.current,
    required this.max,
  });

  final int current;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        '$current / $max',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
