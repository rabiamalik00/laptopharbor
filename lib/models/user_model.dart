class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String profileImageUrl;
  final bool isAdmin;
  final bool isDisabled;
  final DateTime createdAt;
  final DateTime lastLoginAt;

  const UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.profileImageUrl,
    required this.isAdmin,
    required this.isDisabled,
    required this.createdAt,
    required this.lastLoginAt,
  });

  UserModel copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? phone,
    String? profileImageUrl,
    bool? isAdmin,
    bool? isDisabled,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      isAdmin: isAdmin ?? this.isAdmin,
      isDisabled: isDisabled ?? this.isDisabled,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'profileImageUrl': profileImageUrl,
      'isAdmin': isAdmin,
      'isDisabled': isDisabled,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic value) {
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      if (value != null && value.toString().isNotEmpty) {
        return DateTime.tryParse(value.toString()) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return UserModel(
      uid: (map['uid'] ?? '').toString(),
      fullName: (map['fullName'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      profileImageUrl: (map['profileImageUrl'] ??
              'https://ui-avatars.com/api/?background=0A2540&color=fff&name=User')
          .toString(),
      isAdmin: map['isAdmin'] == true,
      isDisabled: map['isDisabled'] == true,
      createdAt: parseDate(map['createdAt']),
      lastLoginAt: parseDate(map['lastLoginAt']),
    );
  }
}
