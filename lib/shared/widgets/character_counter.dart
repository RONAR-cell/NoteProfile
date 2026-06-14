import 'package:flutter/material.dart';

class CharacterCounter extends StatelessWidget {
  const CharacterCounter({
    super.key,
    required this.label,
    required this.current,
    required this.max,
  });

  final String label;
  final int current;
  final int max;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overLimit = current > max;
    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        '$label: $current / $max',
        style: theme.textTheme.bodySmall?.copyWith(
          color: overLimit ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
