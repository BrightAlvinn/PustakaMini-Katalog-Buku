/// Model profil pengguna yang disimpan di Cloud Firestore (`users/{uid}`).
class UserProfile {
  final String uid;
  final String displayName;
  final String email;
  final String libraryName;
  final bool isDemoUser;
  final DateTime createdAt;

  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.libraryName = 'Perpustakaan Pribadi',
    this.isDemoUser = false,
    required this.createdAt,
  });

  UserProfile copyWith({
    String? displayName,
    String? email,
    String? libraryName,
    bool? isDemoUser,
  }) {
    return UserProfile(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      libraryName: libraryName ?? this.libraryName,
      isDemoUser: isDemoUser ?? this.isDemoUser,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'libraryName': libraryName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: (map['uid'] ?? '').toString(),
      displayName: (map['displayName'] ?? 'Pengguna PustakaMini').toString(),
      email: (map['email'] ?? '').toString(),
      libraryName: (map['libraryName'] ?? 'Perpustakaan Pribadi').toString(),
      isDemoUser: map['isDemoUser'] == true,
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
