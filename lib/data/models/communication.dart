import 'package:flutter/foundation.dart';

import 'enums.dart';

@immutable
final class ChatThread {
  const ChatThread({
    required this.id,
    required this.projectId,
    required this.channelType,
    required this.title,
    this.messageCount = 0,
    required this.updatedAt,
  });

  final String id;
  final String projectId;
  final String channelType;
  final String title;
  final int messageCount;
  final DateTime updatedAt;

  factory ChatThread.fromJson(Map<String, dynamic> json) {
    return ChatThread(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      channelType: json['channelType']?.toString() ?? 'OwnerContractor',
      title: json['title'] as String? ?? 'Owner - Contractor Chat',
      messageCount: (json['messageCount'] as num?)?.toInt() ?? 0,
      updatedAt: parseDateTimeOrEpoch(json['updatedAt']),
    );
  }
}

@immutable
final class ChatMessage {
  const ChatMessage({
    required this.id,
    this.threadId,
    required this.projectId,
    required this.senderName,
    required this.senderRole,
    required this.text,
    this.attachmentName,
    this.linkedRecordType,
    this.linkedRecordId,
    required this.timestamp,
  });

  final String id;
  final String? threadId;
  final String projectId;
  final String senderName;
  final String senderRole;
  final String text;
  final String? attachmentName;
  final String? linkedRecordType;
  final String? linkedRecordId;
  final DateTime timestamp;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String? ?? '',
      threadId: json['threadId'] as String?,
      projectId: json['projectId'] as String? ?? '',
      senderName: json['senderName'] as String? ?? '',
      senderRole: json['senderRole']?.toString() ?? '',
      text: json['text'] as String? ?? '',
      attachmentName:
          json['attachmentName'] as String? ??
          json['attachmentUrl'] as String? ??
          json['attachmentFileAssetId'] as String?,
      linkedRecordType: json['linkedRecordType'] as String?,
      linkedRecordId: json['linkedRecordId'] as String?,
      timestamp: parseDateTimeOrEpoch(json['timestamp'] ?? json['sentAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    if (threadId != null) 'threadId': threadId,
    'projectId': projectId,
    'senderName': senderName,
    'senderRole': senderRole,
    'text': text,
    if (attachmentName != null) 'attachmentName': attachmentName,
    if (linkedRecordType != null) 'linkedRecordType': linkedRecordType,
    if (linkedRecordId != null) 'linkedRecordId': linkedRecordId,
    'timestamp': timestamp.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatMessage &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          senderName == other.senderName &&
          senderRole == other.senderRole &&
          text == other.text &&
          attachmentName == other.attachmentName &&
          linkedRecordType == other.linkedRecordType &&
          linkedRecordId == other.linkedRecordId &&
          timestamp == other.timestamp;

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    senderName,
    senderRole,
    text,
    attachmentName,
    linkedRecordType,
    linkedRecordId,
    timestamp,
  );
}

@immutable
final class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.targetRoute,
    this.relatedEntityId,
    required this.timestamp,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final NotificationCategory category;
  final String targetRoute;
  final String? relatedEntityId;
  final DateTime timestamp;
  final bool isRead;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message:
          json['message'] as String? ?? json['body'] as String? ?? '',
      category: NotificationCategory.fromJson(json['category']),
      targetRoute: json['targetRoute'] as String? ?? '',
      relatedEntityId:
          json['relatedEntityId'] as String? ?? json['projectId'] as String?,
      timestamp: parseDateTimeOrEpoch(json['timestamp'] ?? json['createdAt']),
      isRead: json['isRead'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'message': message,
    'category': category.name,
    'targetRoute': targetRoute,
    if (relatedEntityId != null) 'relatedEntityId': relatedEntityId,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'isRead': isRead,
  };

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      category: category,
      targetRoute: targetRoute,
      relatedEntityId: relatedEntityId,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppNotification &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          message == other.message &&
          category == other.category &&
          targetRoute == other.targetRoute &&
          relatedEntityId == other.relatedEntityId &&
          timestamp == other.timestamp &&
          isRead == other.isRead;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    message,
    category,
    targetRoute,
    relatedEntityId,
    timestamp,
    isRead,
  );
}
