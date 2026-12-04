import 'dart:convert';
import 'package:flutter/painting.dart';

class ProfileData {
  ProfileData({
    this.firstName = '',
    this.lastName = '',
    this.age,
    this.username = '',
    this.photoUrl,
    this.bio = '',
    this.profileCompleted = false,
  });

  String firstName;
  String lastName;
  int? age;
  String username;
  String? photoUrl;
  String bio;
  bool profileCompleted;

  String get fullName => '$firstName $lastName'.trim();

  /// Google URL එකක් හෝ Base64 text එකක් දෙකෙන්ම ImageProvider එක හදනවා
  static ImageProvider? imageFrom(String? value) {
    if (value == null || value.isEmpty) return null;
    if (value.startsWith('data:image')) {
      return MemoryImage(base64Decode(value.split(',').last));
    }
    return NetworkImage(value);
  }

  ProfileData copyWith({
    String? firstName,
    String? lastName,
    int? age,
    String? username,
    String? photoUrl,
    String? bio,
    bool? profileCompleted,
  }) => ProfileData(
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    age: age ?? this.age,
    username: username ?? this.username,
    photoUrl: photoUrl ?? this.photoUrl,
    bio: bio ?? this.bio,
    profileCompleted: profileCompleted ?? this.profileCompleted,
  );

  Map<String, dynamic> toMap() => {
    'firstName': firstName.trim(),
    'lastName': lastName.trim(),
    'age': age,
    'username': username.trim().toLowerCase(),
    'photoUrl': photoUrl,
    'bio': bio.trim(),
    'profileCompleted': true,
    'updatedAt': DateTime.now().toIso8601String(),
  };

  factory ProfileData.fromMap(Map<String, dynamic> map) => ProfileData(
    firstName: (map['firstName'] ?? '') as String,
    lastName: (map['lastName'] ?? '') as String,
    age: (map['age'] as num?)?.toInt(),
    username: (map['username'] ?? '') as String,
    photoUrl: map['photoUrl'] as String?,
    bio: (map['bio'] ?? '') as String,
    profileCompleted: map['profileCompleted'] == true,
  );
}