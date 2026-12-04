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
  });

  final String author;
  final String project;
  final double rating;
  final String date;
  final String comment;
  final bool isVerifiedOwner;

  factory ContractorReview.fromJson(Map<String, dynamic> json) {
    return ContractorReview(
      author: json['author'] as String? ?? '',
      project: json['project'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      date: json['date'] as String? ?? '',
      comment: json['comment'] as String? ?? '',
      isVerifiedOwner: json['isVerifiedOwner'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'author': author,
    'project': project,
    'rating': rating,
    'date': date,
    'comment': comment,
    'isVerifiedOwner': isVerifiedOwner,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContractorReview &&
          runtimeType == other.runtimeType &&
          author == other.author &&
          project == other.project &&
          rating == other.rating &&
          date == other.date &&
          comment == other.comment &&
          isVerifiedOwner == other.isVerifiedOwner;

  @override
  int get hashCode =>
      Object.hash(author, project, rating, date, comment, isVerifiedOwner);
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
    return Contractor(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      location: json['location'] as String? ?? '',
      services: parseStringList(json['services']),
      verificationBadge: json['verificationBadge'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      portfolioPhotos: parseStringList(json['portfolioPhotos']),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      experienceYears: json['experienceYears'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      isSaved: json['isSaved'] as bool? ?? false,
      cidaGrade: json['cidaGrade'] as String? ?? '',
      businessRegNo: json['businessRegNo'] as String? ?? '',
      onTimeRate: json['onTimeRate'] as String? ?? '',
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
