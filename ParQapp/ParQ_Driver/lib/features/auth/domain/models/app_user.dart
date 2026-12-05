class AppUser {
  final String id;
  final String email;
  final String fullName;
  final String? phoneNumber;
  final String role;
  final String? avatarUrl;
  final String? drivingLicenseNumber;
  final String? drivingLicenseUrl;
  final String idDocumentType;
  final String? idDocumentNumber;
  final String? idDocumentUrl;
  final String verificationStatus;
  final DateTime? createdAt;

  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.phoneNumber,
    this.role = 'driver',
    this.avatarUrl,
    this.drivingLicenseNumber,
    this.drivingLicenseUrl,
    this.idDocumentType = 'Aadhaar',
    this.idDocumentNumber,
    this.idDocumentUrl,
    this.verificationStatus = 'pending',
    this.createdAt,
  });

  bool get isVerified => verificationStatus.toLowerCase() == 'verified';
  bool get hasSubmittedDocuments =>
      (drivingLicenseUrl?.isNotEmpty ?? false) ||
      (idDocumentUrl?.isNotEmpty ?? false) ||
      (drivingLicenseNumber?.isNotEmpty ?? false);

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      fullName: json['full_name'] as String? ??
          (json['first_name'] != null
              ? '${json['first_name']} ${json['last_name'] ?? ''}'.trim()
              : ''),
      phoneNumber: json['phone_number'] as String?,
      role: json['role'] as String? ?? 'driver',
      avatarUrl: json['avatar_url'] as String?,
      drivingLicenseNumber: json['driving_license_number'] as String?,
      drivingLicenseUrl: json['driving_license_url'] as String?,
      idDocumentType: json['id_document_type'] as String? ?? 'Aadhaar',
      idDocumentNumber: json['id_document_number'] as String?,
      idDocumentUrl: json['id_document_url'] as String?,
      verificationStatus: json['verification_status'] as String? ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'role': role,
      'avatar_url': avatarUrl,
      'driving_license_number': drivingLicenseNumber,
      'driving_license_url': drivingLicenseUrl,
      'id_document_type': idDocumentType,
      'id_document_number': idDocumentNumber,
      'id_document_url': idDocumentUrl,
      'verification_status': verificationStatus,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  AppUser copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? role,
    String? avatarUrl,
    String? drivingLicenseNumber,
    String? drivingLicenseUrl,
    String? idDocumentType,
    String? idDocumentNumber,
    String? idDocumentUrl,
    String? verificationStatus,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      drivingLicenseNumber: drivingLicenseNumber ?? this.drivingLicenseNumber,
      drivingLicenseUrl: drivingLicenseUrl ?? this.drivingLicenseUrl,
      idDocumentType: idDocumentType ?? this.idDocumentType,
      idDocumentNumber: idDocumentNumber ?? this.idDocumentNumber,
      idDocumentUrl: idDocumentUrl ?? this.idDocumentUrl,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
