import 'package:flutter/foundation.dart';

/// Authenticated Project Owner or unauthenticated Guest profile.
@immutable
final class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.address = '',
    this.nicNumber = '',
    this.cidaOwnerId = '',
    this.profilePhoto,
    this.preferredLanguage = 'en',
    this.isAuthenticated = false,
    this.isGuest = true,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String nicNumber;
  final String cidaOwnerId;
  final String? profilePhoto;
  final String preferredLanguage;
  final bool isAuthenticated;
  final bool isGuest;

  factory UserProfile.guest({String preferredLanguage = 'en'}) => UserProfile(
    id: '',
    name: 'Guest',
    email: '',
    phone: '',
    preferredLanguage: preferredLanguage,
    isAuthenticated: false,
    isGuest: true,
  );

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String? ?? json['userId'] as String? ?? '',
      name: json['name'] as String? ?? json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      nicNumber: json['nicNumber'] as String? ?? '',
      cidaOwnerId: json['cidaOwnerId'] as String? ?? '',
      profilePhoto:
          json['profilePhoto'] as String? ?? json['profilePhotoUrl'] as String?,
      preferredLanguage:
          json['preferredLanguage'] as String? ??
          json['preferredLocale'] as String? ??
          'en',
      isAuthenticated: json['isAuthenticated'] as bool? ?? true,
      isGuest: json['isGuest'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'address': address,
    'nicNumber': nicNumber,
    'cidaOwnerId': cidaOwnerId,
    if (profilePhoto != null) 'profilePhoto': profilePhoto,
    'preferredLanguage': preferredLanguage,
    'isAuthenticated': isAuthenticated,
    'isGuest': isGuest,
  };

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? nicNumber,
    String? cidaOwnerId,
    String? profilePhoto,
    String? preferredLanguage,
    bool? isAuthenticated,
    bool? isGuest,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      nicNumber: nicNumber ?? this.nicNumber,
      cidaOwnerId: cidaOwnerId ?? this.cidaOwnerId,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          email == other.email &&
          phone == other.phone &&
          address == other.address &&
          nicNumber == other.nicNumber &&
          cidaOwnerId == other.cidaOwnerId &&
          profilePhoto == other.profilePhoto &&
          preferredLanguage == other.preferredLanguage &&
          isAuthenticated == other.isAuthenticated &&
          isGuest == other.isGuest;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    email,
    phone,
    address,
    nicNumber,
    cidaOwnerId,
    profilePhoto,
    preferredLanguage,
    isAuthenticated,
    isGuest,
  );
}
