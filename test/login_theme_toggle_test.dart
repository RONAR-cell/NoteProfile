import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_notes/core/theme/theme_notifier.dart';
import 'package:smart_notes/features/auth/presentation/pages/login_page.dart';

void main() {
  testWidgets('login page exposes the shared theme toggle', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeModeProvider.overrideWith((ref) => ThemeModeNotifier(prefs)),
        ],
        child: const MaterialApp(home: LoginPage()),
      ),
    );
    await tester.pump();

    expect(find.byTooltip('Switch to dark mode'), findsOneWidget);
  });
}
