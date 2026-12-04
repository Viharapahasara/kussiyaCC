/// App එකේ user profile data තියාගන්න model class එක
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

  /// Firestore එකට save කරන්න Map එකක් හදනවා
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

  /// Firestore Map එකෙන් ProfileData object එකක් හදනවා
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