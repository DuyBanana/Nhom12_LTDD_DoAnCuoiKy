import 'package:flutter/material.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.school,
    required this.area,
    required this.avatarColor,
    required this.rating,
    required this.distance,
    this.communityPoints = 0,
    this.fcmToken,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String email;
  final String school;
  final String area;
  final Color avatarColor;
  final double rating;
  final String distance;
  final int communityPoints;
  final String? fcmToken;
  final String? avatarUrl;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      school: json['school'] ?? '',
      area: json['area'] ?? '',
      avatarColor: _parseColor(json['avatar_color'] ?? json['avatarColor']),
      rating: (json['rating'] ?? 0.0).toDouble(),
      distance: json['distance'] ?? '',
      communityPoints: json['community_points'] ?? json['communityPoints'] ?? 0,
      fcmToken: json['fcm_token'] ?? json['fcmToken'],
      avatarUrl: json['avatar_url'] ?? json['avatarUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'school': school,
      'area': area,
      'avatar_color': avatarColor.toARGB32(),
      'rating': rating,
      'distance': distance,
      'community_points': communityPoints,
      'fcm_token': fcmToken,
      'avatar_url': avatarUrl,
    };
  }

  static Color _parseColor(dynamic value) {
    if (value is int) return Color(value);
    if (value is String) {
      final normalized = value.replaceAll('#', '').replaceFirst('0x', '');
      final colorValue = int.tryParse(normalized, radix: 16);
      if (colorValue != null) {
        return Color(normalized.length <= 6 ? 0xFF000000 | colorValue : colorValue);
      }
    }
    return Colors.teal;
  }
}
