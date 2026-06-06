import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../shared/enums/book_type.dart';
import 'user_model.dart';

class BookModel {
  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.type,
    required this.owner,
    required this.coverColor,
    required this.description,
    this.localImagePath,
    this.fileUrl,
    this.location,
    this.rating = 0.0,
    this.status = 'available',
  });

  final String id;
  final String title;
  final String author;
  final String category;
  final BookType type;
  final UserModel owner;
  final Color coverColor;
  final String description;
  final String? localImagePath;
  final String? fileUrl;
  final LatLng? location;
  final double rating;
  final String status;

  factory BookModel.fromJson(Map<String, dynamic> json, UserModel owner) {
    return BookModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      category: json['category'] ?? '',
      type: BookType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => BookType.paper,
      ),
      owner: owner,
      coverColor: Color(json['coverColor'] ?? 0xFF000000),
      description: json['description'] ?? '',
      localImagePath: json['localImagePath'],
      fileUrl: json['file_url'],
      location: json['latitude'] != null && json['longitude'] != null
          ? LatLng(json['latitude'], json['longitude'])
          : null,
      rating: (json['rating'] ?? 0.0).toDouble(),
      status: json['status'] ?? 'available',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'category': category,
      'type': type.name,
      'owner_id': owner.id,
      'coverColor': coverColor.toARGB32(),
      'description': description,
      'localImagePath': localImagePath,
      'file_url': fileUrl,
      'latitude': location?.latitude,
      'longitude': location?.longitude,
      'rating': rating,
      'status': status,
    };
  }
}
