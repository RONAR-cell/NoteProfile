import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/sanitizers/input_sanitizer.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/validators/auth_validators.dart';
import '../../../../core/validators/profile_validators.dart';
import '../../../../shared/widgets/loading_button.dart';
import '../../../../shared/widgets/validated_text_field.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../providers/auth_providers.dart';
import '../widgets/password_requirements_checklist.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmFocusNode = FocusNode();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  String? _emailError;
  String? _nameError;
  String? _confirmError;

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmFocusNode.dispose();
    super.dispose();
  }

  void _validateEmail(String value) {
    setState(() => _emailError = AuthValidators.validateEmail(value).error);
  }

  void _validateName(String value) {
    setState(() => _nameError = ProfileValidators.validateFullName(value).error);
  }

  void _validateConfirm() {
    setState(() {
      _confirmError = AuthValidators.validateConfirmPassword(
        _passwordController.text,
        _confirmController.text,
      ).error;
    });
  }

  void _onPasswordChanged(String _) {
    setState(() {});
    if (_confirmController.text.isNotEmpty) _validateConfirm();
  }

  bool get _passwordRequirementsMet =>
      AuthValidators.checkPasswordRequirements(_passwordController.text).isAllMet;

  bool get _passwordsMatch =>
      _passwordController.text.isNotEmpty &&
      _passwordController.text == _confirmController.text;

  bool get _isFormValid {
    return AuthValidators.validateRegisterForm(
          email: _emailController.text,
          password: _passwordController.text,
          confirmPassword: _confirmController.text,
        ).isValid &&
        ProfileValidators.validateFullName(_nameController.text).isValid &&
        _passwordRequirementsMet &&
        _passwordsMatch;
  }

  Future<void> _register() async {
    if (_isLoading) return;

    _validateEmail(_emailController.text);
    _validateName(_nameController.text);
    _validateConfirm();
    if (!_isFormValid) return;

    setState(() => _isLoading = true);
    final repo = ref.read(authRepositoryProvider);
    final name = InputSanitizer.sanitize(_nameController.text);
    final result = await repo.register(
      email: InputSanitizer.sanitizeEmail(_emailController.text),
      password: _passwordController.text,
      displayName: name,
    );

    if (!mounted) return;

    switch (result) {
      case Success():
        setState(() => _isLoading = false);
        context.go('/notes');
      case ErrorResult(:final failure):
        setState(() => _isLoading = false);
        final needsEmailConfirm =
            failure.message == AuthDataSourceException.emailConfirmationRequired;
        final lower = failure.message.toLowerCase();
        final isRateLimited = lower.contains('sign-up attempts') ||
            (lower.contains('wait') && lower.contains('register'));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            duration: isRateLimited
                ? const Duration(seconds: 6)
                : const Duration(seconds: 4),
            backgroundColor: needsEmailConfirm
                ? Theme.of(context).colorScheme.primary
                : null,
          ),
        );
        if (needsEmailConfirm) {
          context.go('/login');
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final confirmMatch = _confirmController.text.isEmpty
        ? null
        : _passwordsMatch;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Join Smart Notes',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                ValidatedTextField(
                  controller: _nameController,
                  focusNode: _nameFocusNode,
                  label: 'Full Name',
                  errorText: _nameError,
                  onChanged: _validateName,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _emailFocusNode.requestFocus(),
                ),
                const SizedBox(height: 16),
                ValidatedTextField(
                  controller: _emailController,
                  focusNode: _emailFocusNode,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  errorText: _emailError,
                  onChanged: _validateEmail,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _passwordFocusNode.requestFocus(),
                ),
                const SizedBox(height: 16),
                ValidatedTextField(
                  controller: _passwordController,
                  focusNode: _passwordFocusNode,
                  label: 'Password',
                  obscureText: _obscurePassword,
                  onChanged: _onPasswordChanged,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _confirmFocusNode.requestFocus(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                const SizedBox(height: 12),
                PasswordRequirementsChecklist(
                  password: _passwordController.text,
                ),
                const SizedBox(height: 16),
                ValidatedTextField(
                  controller: _confirmController,
                  focusNode: _confirmFocusNode,
                  label: 'Confirm Password',
                  obscureText: _obscureConfirm,
                  errorText: _confirmError,
                  onChanged: (_) => _validateConfirm(),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _register(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
                if (_confirmController.text.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        confirmMatch == true ? Icons.check_circle : Icons.cancel,
                        size: 18,
                        color: confirmMatch == true ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        confirmMatch == true
                            ? 'Passwords match'
                            : 'Passwords do not match',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
                LoadingButton(
                  onPressed: _isFormValid && !_isLoading ? _register : null,
                  isLoading: _isLoading,
                  label: 'Register',
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Already have an account? Sign in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
