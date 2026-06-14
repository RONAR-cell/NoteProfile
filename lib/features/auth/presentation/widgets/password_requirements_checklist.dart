import 'package:flutter/material.dart';

import '../../../../core/validators/auth_validators.dart';

class PasswordRequirementsChecklist extends StatelessWidget {
  const PasswordRequirementsChecklist({
    super.key,
    required this.password,
  });

  final String password;

  @override
  Widget build(BuildContext context) {
    final reqs = AuthValidators.checkPasswordRequirements(password);
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Password Requirements',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          _RequirementRow(
            met: reqs.hasMinLength && reqs.hasMaxLength,
            label: 'At least 8 characters',
          ),
          _RequirementRow(
            met: reqs.hasUppercase,
            label: 'Contains an uppercase letter',
          ),
          _RequirementRow(
            met: reqs.hasLowercase,
            label: 'Contains a lowercase letter',
          ),
          _RequirementRow(
            met: reqs.hasNumber,
            label: 'Contains a number',
          ),
          _RequirementRow(
            met: reqs.hasSpecialChar,
            label: 'Contains a special character',
          ),
        ],
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({required this.met, required this.label});

  final bool met;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Row(
        key: ValueKey('$met-$label'),
        children: [
          Icon(
            met ? Icons.check_circle : Icons.cancel,
            size: 18,
            color: met ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}
