import 'package:flutter/foundation.dart';

import 'enums.dart';

@immutable
final class ContractorProject {
  const ContractorProject({
    required this.title,
    required this.category,
    required this.year,
    required this.size,
    required this.image,
    required this.description,
  });

  final String title;
  final String category;
  final String year;
  final String size;
  final String image;
  final String description;

  factory ContractorProject.fromJson(Map<String, dynamic> json) {
    return ContractorProject(
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      year: json['year'] as String? ?? '',
      size: json['size'] as String? ?? '',
      image: json['image'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'category': category,
    'year': year,
    'size': size,
    'image': image,
    'description': description,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContractorProject &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          category == other.category &&
          year == other.year &&
          size == other.size &&
          image == other.image &&
          description == other.description;

  @override
  int get hashCode =>
      Object.hash(title, category, year, size, image, description);
}

@immutable
final class ContractorReview {
  const ContractorReview({
    required this.author,
    required this.project,
    required this.rating,
    required this.date,
    required this.comment,
    this.isVerifiedOwner = true,
    this.id = '',
    this.projectId = '',
    this.projectType = '',
    this.organisationId = '',
    this.punctualityRating,
    this.qualityRating,
    this.budgetRating,
    this.createdAt,
  });

  final String author;
  final String project;
  final double rating;
  final String date;
  final String comment;
  final bool isVerifiedOwner;
  final String id;
  final String projectId;
  final String projectType;
  final String organisationId;
  final int? punctualityRating;
  final int? qualityRating;
  final int? budgetRating;
  final DateTime? createdAt;

  factory ContractorReview.fromJson(Map<String, dynamic> json) {
    final createdAt = tryParseDateTime(json['createdAt']);
    final explicitDate = json['date'] as String?;
    final resolvedDate = (explicitDate != null && explicitDate.isNotEmpty)
        ? explicitDate
        : (createdAt != null
              ? createdAt.toLocal().toIso8601String().split('T').first
              : '');

    return ContractorReview(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      projectType: json['projectType'] as String? ?? '',
      organisationId: json['organisationId'] as String? ?? '',
      author:
          json['reviewerName'] as String? ??
          json['author'] as String? ??
          'Verified Project Owner',
      project:
          json['projectTitle'] as String? ?? json['project'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      punctualityRating: (json['punctualityRating'] as num?)?.toInt(),
      qualityRating: (json['qualityRating'] as num?)?.toInt(),
      budgetRating: (json['budgetRating'] as num?)?.toInt(),
      date: resolvedDate,
      comment: json['comment'] as String? ?? '',
      isVerifiedOwner:
          json['verifiedByPlatform'] as bool? ??
          json['isVerifiedOwner'] as bool? ??
          true,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    if (projectId.isNotEmpty) 'projectId': projectId,
    if (projectType.isNotEmpty) 'projectType': projectType,
    if (organisationId.isNotEmpty) 'organisationId': organisationId,
    'author': author,
    'project': project,
    'rating': rating,
    if (punctualityRating != null) 'punctualityRating': punctualityRating,
    if (qualityRating != null) 'qualityRating': qualityRating,
    if (budgetRating != null) 'budgetRating': budgetRating,
    'date': date,
    'comment': comment,
    'isVerifiedOwner': isVerifiedOwner,
    if (createdAt != null) 'createdAt': createdAt!.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContractorReview &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          projectType == other.projectType &&
          organisationId == other.organisationId &&
          author == other.author &&
          project == other.project &&
          rating == other.rating &&
          punctualityRating == other.punctualityRating &&
          qualityRating == other.qualityRating &&
          budgetRating == other.budgetRating &&
          date == other.date &&
          comment == other.comment &&
          isVerifiedOwner == other.isVerifiedOwner &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    projectType,
    organisationId,
    author,
    project,
    rating,
    punctualityRating,
    qualityRating,
    budgetRating,
    date,
    comment,
    isVerifiedOwner,
    createdAt,
  );
}

@immutable
final class Contractor {
  const Contractor({
    required this.id,
    required this.name,
    required this.location,
    required this.services,
    required this.verificationBadge,
    required this.thumbnail,
    required this.portfolioPhotos,
    required this.rating,
    required this.reviewCount,
    required this.experienceYears,
    required this.bio,
    this.isSaved = false,
    this.cidaGrade = '',
    this.businessRegNo = '',
    this.onTimeRate = '',
    this.previousProjects = const [],
    this.verifiedReviews = const [],
  });

  final String id;
  final String name;
  final String location;
  final List<String> services;
  final String verificationBadge;
  final String thumbnail;
  final List<String> portfolioPhotos;
  final double rating;
  final int reviewCount;
  final String experienceYears;
  final String bio;
  final bool isSaved;
  final String cidaGrade;
  final String businessRegNo;
  final String onTimeRate;
  final List<ContractorProject> previousProjects;
  final List<ContractorReview> verifiedReviews;

  factory Contractor.fromJson(Map<String, dynamic> json) {
    final rawProjects = json['previousProjects'] as List<dynamic>? ?? const [];
    final rawReviews = json['verifiedReviews'] as List<dynamic>? ?? const [];
    final rawExperience = json['experienceYears'];
    final experienceStr = switch (rawExperience) {
      int v => '$v yrs',
      num v => '${v.toInt()} yrs',
      String s => s,
      _ => '',
    };
    final rawOnTimePct = json['onTimeRatePct'];
    final onTimeRateStr = json['onTimeRate'] as String? ??
        (rawOnTimePct is num ? '${rawOnTimePct.toInt()}%' : '');
    final verificationState = json['verificationState']?.toString();
    final verificationBadge =
        json['verificationBadge'] as String? ??
        json['verifiedScopeLabel'] as String? ??
        (verificationState == 'Verified'
            ? 'CIDA Verified'
            : (verificationState ?? ''));

    return Contractor(
      id: json['id'] as String? ?? json['organisationId'] as String? ?? '',
      name:
          json['name'] as String? ??
          json['tradingName'] as String? ??
          json['legalName'] as String? ??
          '',
      location:
          json['location'] as String? ??
          json['locationSummary'] as String? ??
          json['headOfficeAddress'] as String? ??
          '',
      services: parseStringList(
        json['services'] ?? json['serviceCategories'],
      ),
      verificationBadge: verificationBadge,
      thumbnail:
          json['thumbnail'] as String? ??
          json['thumbnailUrl'] as String? ??
          json['coverImageUrl'] as String? ??
          '',
      portfolioPhotos: parseStringList(json['portfolioPhotos']),
      rating:
          (json['rating'] as num?)?.toDouble() ??
          (json['ratingAvg'] as num?)?.toDouble() ??
          0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      experienceYears: experienceStr,
      bio: json['bio'] as String? ?? '',
      isSaved: json['isSaved'] as bool? ?? false,
      cidaGrade: json['cidaGrade'] as String? ?? '',
      businessRegNo: json['businessRegNo'] as String? ?? '',
      onTimeRate: onTimeRateStr,
      previousProjects: rawProjects
          .whereType<Map<String, dynamic>>()
          .map(ContractorProject.fromJson)
          .toList(growable: false),
      verifiedReviews: rawReviews
          .whereType<Map<String, dynamic>>()
          .map(ContractorReview.fromJson)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'location': location,
    'services': services,
    'verificationBadge': verificationBadge,
    'thumbnail': thumbnail,
    'portfolioPhotos': portfolioPhotos,
    'rating': rating,
    'reviewCount': reviewCount,
    'experienceYears': experienceYears,
    'bio': bio,
    'isSaved': isSaved,
    'cidaGrade': cidaGrade,
    'businessRegNo': businessRegNo,
    'onTimeRate': onTimeRate,
    'previousProjects': previousProjects.map((p) => p.toJson()).toList(),
    'verifiedReviews': verifiedReviews.map((r) => r.toJson()).toList(),
  };

  Contractor copyWith({
    bool? isSaved,
    double? rating,
    int? reviewCount,
    List<ContractorReview>? verifiedReviews,
  }) {
    return Contractor(
      id: id,
      name: name,
      location: location,
      services: services,
      verificationBadge: verificationBadge,
      thumbnail: thumbnail,
      portfolioPhotos: portfolioPhotos,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      experienceYears: experienceYears,
      bio: bio,
      isSaved: isSaved ?? this.isSaved,
      cidaGrade: cidaGrade,
      businessRegNo: businessRegNo,
      onTimeRate: onTimeRate,
      previousProjects: previousProjects,
      verifiedReviews: verifiedReviews ?? this.verifiedReviews,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Contractor &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          location == other.location &&
          listEquals(services, other.services) &&
          verificationBadge == other.verificationBadge &&
          thumbnail == other.thumbnail &&
          listEquals(portfolioPhotos, other.portfolioPhotos) &&
          rating == other.rating &&
          reviewCount == other.reviewCount &&
          experienceYears == other.experienceYears &&
          bio == other.bio &&
          isSaved == other.isSaved &&
          cidaGrade == other.cidaGrade &&
          businessRegNo == other.businessRegNo &&
          onTimeRate == other.onTimeRate &&
          listEquals(previousProjects, other.previousProjects) &&
          listEquals(verifiedReviews, other.verifiedReviews);

  @override
  int get hashCode => Object.hash(
    id,
    name,
    location,
    Object.hashAll(services),
    verificationBadge,
    thumbnail,
    Object.hashAll(portfolioPhotos),
    rating,
    reviewCount,
    experienceYears,
    bio,
    isSaved,
    cidaGrade,
    businessRegNo,
    onTimeRate,
    Object.hashAll(previousProjects),
    Object.hashAll(verifiedReviews),
  );
}
