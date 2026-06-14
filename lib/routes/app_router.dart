import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/domain/entities/user_entity.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/notes/domain/entities/note_entity.dart';
import '../features/notes/presentation/pages/note_editor_page.dart';
import '../features/notes/presentation/pages/notes_list_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: _AuthRefreshListenable(ref),
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      if (isLoading) return null;

      final user = authState.valueOrNull;
      final isAuthRoute =
          state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (user == null && !isAuthRoute) return '/login';
      if (user != null && isAuthRoute) return '/notes';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, _) => const RegisterPage(),
      ),
      GoRoute(
        path: '/notes',
        builder: (_, _) => const NotesListPage(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, _) => const NoteEditorPage(),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final note = state.extra as NoteEntity?;
              return NoteEditorPage(existingNote: note);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/profile',
        builder: (_, _) => const ProfilePage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, _) => const SettingsPage(),
      ),
    ],
  );
});

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(this._ref) {
    _ref.listen<AsyncValue<UserEntity?>>(
      authStateProvider,
      (_, _) => notifyListeners(),
    );
  }

  final Ref _ref;
}
