import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import 'parq_legal_documents.dart';

class ProfileContent extends ConsumerWidget {
  final VoidCallback? onNavigateToSettings;

  const ProfileContent({super.key, this.onNavigateToSettings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final vehicles = authState.vehicles;

    final driverName = (user?.fullName.isNotEmpty ?? false)
        ? user!.fullName
        : 'Registered Driver';
    final driverEmail = (user?.email.isNotEmpty ?? false)
        ? user!.email
        : 'driver@parq.com';
    final driverPhone = (user?.phoneNumber?.isNotEmpty ?? false)
        ? user!.phoneNumber!
        : 'Not provided';
    final memberSince = user?.createdAt != null
        ? '${user!.createdAt!.day}/${user.createdAt!.month}/${user.createdAt!.year}'
        : 'Active';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 16.0),
      child: Column(
        children: [
          // Header Card (Profile Avatar & Name)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.09),
                  Colors.white.withOpacity(0.02),
                ],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00E5FF), Color(0xFF007799)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E5FF).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      driverName.isNotEmpty ? driverName[0].toUpperCase() : 'P',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              driverName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified,
                            color: Color(0xFF00E5FF),
                            size: 15,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        driverEmail,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E5FF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF00E5FF).withOpacity(0.3),
                    ),
                  ),
                  child: const Text(
                    'Driver',
                    style: TextStyle(
                      color: Color(0xFF00E5FF),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Scrollable Profile Details
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Contact & Verification Section
                  _buildSectionHeader('CONTACT & REGION'),
                  _buildDetailCard([
                    _buildInfoRow(
                      Icons.phone_iphone_outlined,
                      'Phone Number',
                      driverPhone,
                    ),
                    const Divider(color: Colors.white10, height: 16),
                    _buildInfoRow(
                      Icons.location_city_outlined,
                      'Coverage City',
                      'Pune, Maharashtra',
                    ),
                    const Divider(color: Colors.white10, height: 16),
                    _buildInfoRow(
                      Icons.calendar_today_outlined,
                      'Member Since',
                      memberSince,
                    ),
                  ]),

                  const SizedBox(height: 16),

                  // Verification & KYC Documents Section
                  _buildSectionHeader('VERIFICATION & KYC DOCUMENTS'),
                  _buildDetailCard([
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              (user?.isVerified ?? false)
                                  ? Icons.verified
                                  : ((user?.hasSubmittedDocuments ?? false)
                                      ? Icons.pending_actions_rounded
                                      : Icons.warning_amber_rounded),
                              color: (user?.isVerified ?? false)
                                  ? const Color(0xFF00E5FF)
                                  : ((user?.hasSubmittedDocuments ?? false)
                                      ? Colors.orangeAccent
                                      : Colors.amber),
                              size: 16,
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'KYC Status',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: ((user?.isVerified ?? false)
                                    ? const Color(0xFF00E5FF)
                                    : ((user?.hasSubmittedDocuments ?? false)
                                        ? Colors.orangeAccent
                                        : Colors.amber))
                                .withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: ((user?.isVerified ?? false)
                                      ? const Color(0xFF00E5FF)
                                      : ((user?.hasSubmittedDocuments ?? false)
                                          ? Colors.orangeAccent
                                          : Colors.amber))
                                  .withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            (user?.isVerified ?? false)
                                ? 'Verified'
                                : ((user?.hasSubmittedDocuments ?? false)
                                    ? 'Under Review'
                                    : 'Documents Pending'),
                            style: TextStyle(
                              color: (user?.isVerified ?? false)
                                  ? const Color(0xFF00E5FF)
                                  : ((user?.hasSubmittedDocuments ?? false)
                                      ? Colors.orangeAccent
                                      : Colors.amber),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white10, height: 16),
                    _buildDocumentRow(
                      icon: Icons.badge_outlined,
                      label: 'Driving Licence',
                      isUploaded: user?.drivingLicenseUrl?.isNotEmpty ?? false,
                      imageUrl: user?.drivingLicenseUrl,
                      subtitle: (user?.drivingLicenseNumber?.isNotEmpty ?? false)
                          ? user!.drivingLicenseNumber!
                          : null,
                    ),
                    const Divider(color: Colors.white10, height: 16),
                    _buildDocumentRow(
                      icon: (user?.idDocumentType == 'PAN')
                          ? Icons.credit_card_rounded
                          : Icons.fingerprint_rounded,
                      label: 'ID Proof (${user?.idDocumentType ?? 'Aadhaar'})',
                      isUploaded: user?.idDocumentUrl?.isNotEmpty ?? false,
                      imageUrl: user?.idDocumentUrl,
                      subtitle: (user?.idDocumentNumber?.isNotEmpty ?? false)
                          ? user!.idDocumentNumber!
                          : null,
                    ),
                  ]),

                  const SizedBox(height: 16),

                  // Vehicle Section
                  _buildSectionHeader('REGISTERED VEHICLES'),
                  if (vehicles.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withOpacity(0.06)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.directions_car_outlined,
                              color: Colors.white70,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Standard 4-Wheeler',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Auto-configured for Pune Parking navigation',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.5),
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...vehicles.map(
                      (v) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.03),
                          borderRadius: BorderRadius.circular(14),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.06)),
                        ),
                        child: Row(
                          children: [
                            if (v.vehiclePhotoUrl != null &&
                                v.vehiclePhotoUrl!.isNotEmpty)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  v.vehiclePhotoUrl!,
                                  width: 44,
                                  height: 44,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(
                                    v.vehicleType.toLowerCase().contains('bike')
                                        ? Icons.two_wheeler
                                        : Icons.directions_car,
                                    color: const Color(0xFF00E5FF),
                                    size: 20,
                                  ),
                                ),
                              )
                            else
                              Icon(
                                v.vehicleType.toLowerCase().contains('bike')
                                    ? Icons.two_wheeler
                                    : Icons.directions_car,
                                color: const Color(0xFF00E5FF),
                                size: 20,
                              ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    v.makeModel.isNotEmpty
                                        ? v.makeModel
                                        : v.vehicleType,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    v.licensePlate,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (v.vehiclePhotoUrl != null &&
                                v.vehiclePhotoUrl!.isNotEmpty)
                              Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00E5FF).withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFF00E5FF).withOpacity(0.3),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check,
                                        color: Color(0xFF00E5FF), size: 10),
                                    SizedBox(width: 2),
                                    Text(
                                      'Plate Attached',
                                      style: TextStyle(
                                          color: Color(0xFF00E5FF), fontSize: 9),
                                    ),
                                  ],
                                ),
                              ),
                            if (v.isDefault)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Default',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 9),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Quick Shortcuts Section
                  _buildSectionHeader('DRIVER SERVICES & SHORTCUTS'),
                  _buildDetailCard([
                    InkWell(
                      onTap: () => context.push('/bookings'),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.confirmation_number_outlined,
                                color: Color(0xFF00E5FF), size: 16),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'My Bookings & Tickets',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: Colors.white.withOpacity(0.4),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(color: Colors.white10, height: 16),
                    InkWell(
                      onTap: () => context.push('/qr-scan'),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.qr_code_scanner_rounded,
                                color: Color(0xFF10B981), size: 16),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Parking Gate QR Scanner',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: Colors.white.withOpacity(0.4),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(color: Colors.white10, height: 16),
                    InkWell(
                      onTap: () => context.push('/host-listing'),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.add_business_rounded,
                                color: Color(0xFFF59E0B), size: 16),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Host Your Parking Space',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: Colors.white.withOpacity(0.4),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ]),

                  const SizedBox(height: 16),

                  // Quick Legal & Compliance Links
                  _buildSectionHeader('SECURITY & LEGAL'),
                  _buildDetailCard([
                    InkWell(
                      onTap: () => ParqLegalDocuments.showPrivacyPolicy(context),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.privacy_tip_outlined,
                                color: Color(0xFF00E5FF), size: 16),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Privacy Policy',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: Colors.white.withOpacity(0.4),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(color: Colors.white10, height: 16),
                    InkWell(
                      onTap: () => ParqLegalDocuments.showTermsOfService(context),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.description_outlined,
                                color: Color(0xFF00E5FF), size: 16),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Terms of Service',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: Colors.white.withOpacity(0.4),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ]),

                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0, top: 4.0),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white.withOpacity(0.45),
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildDetailCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white54, size: 16),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.65),
            fontSize: 11,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentRow({
    required IconData icon,
    required String label,
    required bool isUploaded,
    String? imageUrl,
    String? subtitle,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.white54, size: 16),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.65),
                fontSize: 11,
              ),
            ),
            if (subtitle != null && subtitle.isNotEmpty)
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                ),
              ),
          ],
        ),
        const Spacer(),
        if (imageUrl != null && imageUrl.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                imageUrl,
                width: 24,
                height: 24,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: isUploaded
                ? const Color(0xFF00E5FF).withOpacity(0.12)
                : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isUploaded
                  ? const Color(0xFF00E5FF).withOpacity(0.3)
                  : Colors.white10,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isUploaded ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 11,
                color: isUploaded ? const Color(0xFF00E5FF) : Colors.white38,
              ),
              const SizedBox(width: 4),
              Text(
                isUploaded ? 'Image Uploaded' : 'Not Uploaded',
                style: TextStyle(
                  color: isUploaded ? const Color(0xFF00E5FF) : Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
