class AppUser {
  const AppUser({
    required this.uid,
    required this.displayName,
    required this.gender,
    required this.birthDate,
    required this.city,
    required this.bio,
    this.photoUrl,
  });

  final String uid;
  final String displayName;
  final String gender; // "male" or "female"
  final DateTime birthDate;
  final String city;
  final String bio;
  final String? photoUrl;

  int get age {
    final now = DateTime.now();
    var result = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      result--;
    }
    return result;
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'displayName': displayName,
        'gender': gender,
        'birthDate': birthDate.toUtc().toIso8601String(),
        'city': city,
        'bio': bio,
        'photoUrl': photoUrl,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      };

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        uid: map['uid'] as String,
        displayName: map['displayName'] as String? ?? 'Member',
        gender: map['gender'] as String? ?? '',
        birthDate: DateTime.tryParse(map['birthDate'] as String? ?? '') ??
            DateTime(2000, 1, 1),
        city: map['city'] as String? ?? '',
        bio: map['bio'] as String? ?? '',
        photoUrl: map['photoUrl'] as String?,
      );
}
