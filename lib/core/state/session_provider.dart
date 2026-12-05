import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/user_profile.dart';
import '../localization/app_locale.dart';
import '../storage/locale_storage.dart';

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

  /// Loads persisted UI locale (`en`, `ta`, `si`) on cold launch.
  Future<void> loadSavedLocale() async {
    final stored = await ref.read(localeStorageProvider).readLocaleCode();
    if (stored == null || stored.isEmpty) return;
    final normalized = AppLocale.fromCode(stored).code;
    if (state.localeCode != normalized) {
      state = state.copyWith(localeCode: normalized);
    }
  }

  /// Updates the active locale immediately and persists it to `'selected_locale'`.
  void setLocale(String localeCode) {
    final normalized = AppLocale.fromCode(localeCode).code;
    state = state.copyWith(
      localeCode: normalized,
      user: state.user?.copyWith(preferredLanguage: normalized),
    );
    unawaited(ref.read(localeStorageProvider).saveLocaleCode(normalized));
  }

  void enterGuestMode() {
    state = state.copyWith(
      isAuthenticated: false,
      isGuest: true,
      user: UserProfile.guest(preferredLanguage: state.localeCode),
    );
  }

  void setAuthenticatedUser(UserProfile user) {
    final effectiveLocale =
        (user.preferredLanguage.isNotEmpty &&
            (user.preferredLanguage == 'en' ||
                user.preferredLanguage == 'ta' ||
                user.preferredLanguage == 'si'))
        ? user.preferredLanguage
        : state.localeCode;
    state = state.copyWith(
      isAuthenticated: true,
      isGuest: false,
      localeCode: effectiveLocale,
      user: user.copyWith(
        isAuthenticated: true,
        isGuest: false,
        preferredLanguage: effectiveLocale,
      ),
    );
  }

  void setIntendedRoute(String route) {
    if (isSafeInternalRoute(route)) {
      state = state.copyWith(intendedRoute: route);
    }
  }

  void clearIntendedRoute() {
    state = state.copyWith(clearIntendedRoute: true);
  }

  void signOut() {
    state = SessionState(localeCode: state.localeCode);
  }

  /// Ensures post-auth deep-link replay never redirects to external URLs or auth loops.
  static bool isSafeInternalRoute(String? route) {
    if (route == null || route.isEmpty) return false;
    if (!route.startsWith('/') || route.startsWith('//')) return false;
    if (route.contains('://')) return false;
    final uri = Uri.tryParse(route);
    if (uri == null) return false;
    final path = uri.path;
    if (path == '/start' ||
        path == '/language' ||
        path == '/welcome' ||
        path == '/auth') {
      return false;
    }
    return true;
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(
  SessionNotifier.new,
);
