import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/auth_repository.dart';
import 'api_auth_repository.dart';
import 'stub_auth_repository.dart';

/// Toggle via `--dart-define=USE_LIVE_AUTH_API=true` (or change the default
/// to `true`) to swap the temporary stub for the .NET JWT backend in 1 line.
const bool useLiveAuthApi = bool.fromEnvironment(
  'USE_LIVE_AUTH_API',
  defaultValue: false,
);

/// Single provider binding [AuthRepository] for the entire application.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (useLiveAuthApi) {
    return ApiAuthRepository(ref.watch(apiClientProvider));
  }
  return StubAuthRepository();
});
