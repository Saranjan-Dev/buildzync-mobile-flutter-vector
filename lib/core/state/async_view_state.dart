import 'package:flutter/foundation.dart';

/// Explicit UI state representation required by `flutter_rules.md` §2:
/// `loading`, `empty`, `error`, `permissionDenied`, `staleVersion`, and `ready`.
@immutable
sealed class AsyncViewState<T> {
  const AsyncViewState();

  const factory AsyncViewState.loading() = ViewLoading<T>;
  const factory AsyncViewState.empty({String? message}) = ViewEmpty<T>;
  const factory AsyncViewState.ready(T data) = ViewReady<T>;
  const factory AsyncViewState.error(String message, {String? traceId}) =
      ViewError<T>;
  const factory AsyncViewState.permissionDenied({String? message}) =
      ViewPermissionDenied<T>;
  const factory AsyncViewState.staleVersion({String? message}) =
      ViewStaleVersion<T>;
}

final class ViewLoading<T> extends AsyncViewState<T> {
  const ViewLoading();
}

final class ViewEmpty<T> extends AsyncViewState<T> {
  const ViewEmpty({this.message});

  final String? message;
}

final class ViewReady<T> extends AsyncViewState<T> {
  const ViewReady(this.data);

  final T data;
}

final class ViewError<T> extends AsyncViewState<T> {
  const ViewError(this.message, {this.traceId});

  final String message;
  final String? traceId;
}

final class ViewPermissionDenied<T> extends AsyncViewState<T> {
  const ViewPermissionDenied({this.message});

  final String? message;
}

final class ViewStaleVersion<T> extends AsyncViewState<T> {
  const ViewStaleVersion({this.message});

  final String? message;
}
