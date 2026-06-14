import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/security/login_rate_limiter.dart';
import '../../../../core/security/registration_rate_limiter.dart';
import '../../../../services/supabase_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';

final loginRateLimiterProvider = Provider<LoginRateLimiter>(
  (ref) => LoginRateLimiter(),
);

final registrationRateLimiterProvider = Provider<RegistrationRateLimiter>(
  (ref) => RegistrationRateLimiter(),
);

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(ref.watch(supabaseClientProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authRemoteDataSourceProvider),
    ref.watch(loginRateLimiterProvider),
    ref.watch(registrationRateLimiterProvider),
  );
});

final authStateProvider = StreamProvider<UserEntity?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = Provider<UserEntity?>((ref) {
  return ref.watch(authRepositoryProvider).currentUser;
});
