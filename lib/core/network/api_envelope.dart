import 'package:flutter/foundation.dart';

/// Paginated list envelope matching API v2.4 (`page`, `pageSize`, `hasMore`).
@immutable
final class ListEnvelope<T> {
  const ListEnvelope({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.hasMore,
    this.totalCount,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final bool hasMore;
  final int? totalCount;

  factory ListEnvelope.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return ListEnvelope<T>(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(itemFromJson)
          .toList(growable: false),
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? rawItems.length,
      hasMore: json['hasMore'] as bool? ?? false,
      totalCount: (json['totalCount'] as num?)?.toInt(),
    );
  }
}

/// Standard command acknowledgment returned by state-mutating endpoints.
@immutable
final class CommandReceipt {
  const CommandReceipt({
    required this.id,
    required this.status,
    this.rowVersion,
    this.correlationId,
    this.timestampUtc,
  });

  final String id;
  final String status;
  final int? rowVersion;
  final String? correlationId;
  final DateTime? timestampUtc;

  factory CommandReceipt.fromJson(Map<String, dynamic> json) {
    final rawTimestamp = json['timestampUtc'] as String?;
    return CommandReceipt(
      id: json['id'] as String? ?? json['resourceId'] as String? ?? '',
      status: json['status'] as String? ?? '',
      rowVersion: (json['rowVersion'] as num?)?.toInt(),
      correlationId: json['correlationId'] as String?,
      timestampUtc: rawTimestamp != null
          ? DateTime.tryParse(rawTimestamp)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'status': status,
    if (rowVersion != null) 'rowVersion': rowVersion,
    if (correlationId != null) 'correlationId': correlationId,
    if (timestampUtc != null)
      'timestampUtc': timestampUtc!.toUtc().toIso8601String(),
  };
}
