import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/user_profile.dart';

/// Root Owner session state holding auth boundary, locale, and deep-link replay.
@immutable
final class SessionState {
  const SessionState({
    this.isAuthenticated = false,
    this.isGuest = false,
    this.localeCode = 'en',
    this.intendedRoute,
    this.user,
  });

  final bool isAuthenticated;
  final bool isGuest;

  /// Supported codes: `'en'` (English), `'ta'` (தமிழ்), `'si'` (සිංහල).
  final String localeCode;
  final String? intendedRoute;
  final UserProfile? user;

  SessionState copyWith({
    bool? isAuthenticated,
    bool? isGuest,
    String? localeCode,
    String? intendedRoute,
    bool clearIntendedRoute = false,
    UserProfile? user,
    bool clearUser = false,
  }) {
    return SessionState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isGuest: isGuest ?? this.isGuest,
      localeCode: localeCode ?? this.localeCode,
      intendedRoute: clearIntendedRoute
          ? null
          : (intendedRoute ?? this.intendedRoute),
      user: clearUser ? null : (user ?? this.user),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionState &&
          runtimeType == other.runtimeType &&
          isAuthenticated == other.isAuthenticated &&
          isGuest == other.isGuest &&
          localeCode == other.localeCode &&
          intendedRoute == other.intendedRoute &&
          user == other.user;

  @override
  int get hashCode =>
      Object.hash(isAuthenticated, isGuest, localeCode, intendedRoute, user);
}

final class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState();

  void setLocale(String localeCode) {
    state = state.copyWith(localeCode: localeCode);
  }

  void enterGuestMode() {
    state = state.copyWith(
      isAuthenticated: false,
      isGuest: true,
      user: UserProfile.guest(preferredLanguage: state.localeCode),
    );
  }

  void setAuthenticatedUser(UserProfile user) {
    state = state.copyWith(
      isAuthenticated: true,
      isGuest: false,
      user: user.copyWith(isAuthenticated: true, isGuest: false),
    );
  }

  void setIntendedRoute(String route) {
    state = state.copyWith(intendedRoute: route);
  }

  void clearIntendedRoute() {
    state = state.copyWith(clearIntendedRoute: true);
  }

  void signOut() {
    state = SessionState(localeCode: state.localeCode);
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(
  SessionNotifier.new,
);
