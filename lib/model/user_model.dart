enum AuthState { loggedIn, loggedOut, pending }

class UserModel {
  String? uid; // Firebase UID
  String shopName; // Shop Name
  String email; // Email Address
  // NOTE: passwords are NEVER stored in Firestore. Firebase Auth is the sole
  // credential store. Do not reintroduce a password field here.
  String? shopAddress; // Shop Address
  String? shopTagline; // Short tagline shown under the shop name on invoices
  String? profileImgUrl; // Profile Image URL (nullable)
  bool? isTermsAccepted; // Checkbox for Terms of Service
  String? role; // User role: 'admin', 'client', etc.
  DateTime? createdAt; // Account creation timestamp
  DateTime? updatedAt; // Account update timestamp
  AuthState
      authState; // Current authentication state (loggedIn, loggedOut, pending)

  UserModel({
    this.uid,
    required this.shopName,
    required this.email,
    this.shopAddress,
    this.shopTagline,
    this.profileImgUrl,
    this.isTermsAccepted,
    this.role = 'client', // Default role is client
    this.createdAt,
    this.updatedAt,
    this.authState = AuthState.loggedOut, // Default is logged out
  });

  // Convert to JSON (Save to Firebase)
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'shopName': shopName,
      'email': email,
      'shopAddress': shopAddress,
      'shopTagline': shopTagline,
      'profileImgUrl': profileImgUrl,
      'isTermsAccepted': isTermsAccepted,
      'role': role,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'authState': authState.toString(),
    };
  }

  // Convert from JSON (Fetch from Firebase)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'],
      shopName: json['shopName'],
      email: json['email'],
      shopAddress: json['shopAddress'],
      shopTagline: json['shopTagline'],
      profileImgUrl: json['profileImgUrl'],
      isTermsAccepted: json['isTermsAccepted'],
      role: json['role'],
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      authState: AuthState.values.firstWhere(
        (e) => e.toString() == json['authState'],
        orElse: () => AuthState.loggedOut,
      ),
    );
  }

  // CopyWith method for creating updated instances
  UserModel copyWith({
    String? uid,
    String? shopName,
    String? email,
    String? shopAddress,
    String? shopTagline,
    String? profileImgUrl,
    bool? isTermsAccepted,
    String? role,
    DateTime? createdAt,
    DateTime? updatedAt,
    AuthState? authState,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      shopName: shopName ?? this.shopName,
      email: email ?? this.email,
      shopAddress: shopAddress ?? this.shopAddress,
      shopTagline: shopTagline ?? this.shopTagline,
      profileImgUrl: profileImgUrl ?? this.profileImgUrl,
      isTermsAccepted: isTermsAccepted ?? this.isTermsAccepted,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      authState: authState ?? this.authState,
    );
  }

  updatePhotoURL(String downloadUrl) {
    profileImgUrl = downloadUrl;
  }
}
