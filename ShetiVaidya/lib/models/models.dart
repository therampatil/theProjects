import 'package:flutter/material.dart';

/// Represents an authenticated farmer profile.
class FarmerUser {
  const FarmerUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.taluka,
    required this.walletBalance,
  });

  final String id;
  final String name;
  final String phone;
  final String address;
  final String taluka;
  final int walletBalance;

  String get village => taluka.isEmpty ? address : '$address, ता. $taluka';

  FarmerUser copyWith({
    String? name,
    String? phone,
    String? address,
    String? taluka,
    int? walletBalance,
  }) {
    return FarmerUser(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      taluka: taluka ?? this.taluka,
      walletBalance: walletBalance ?? this.walletBalance,
    );
  }
}

/// Represents a crop category farmers can select on the Home screen.
class Crop {
  const Crop({
    required this.id,
    required this.nameMarathi,
    required this.focusMarathi,
    required this.icon,
  });

  final String id;
  final String nameMarathi;
  final String focusMarathi;
  final IconData icon;
}

/// Represents an agricultural expert matched to a crop consultation.
class Expert {
  const Expert({
    required this.id,
    required this.nameMarathi,
    required this.qualificationMarathi,
    required this.specialtyMarathi,
    required this.experienceYears,
    required this.rating,
    required this.initials,
    required this.supportedCropIds,
  });

  final String id;
  final String nameMarathi;
  final String qualificationMarathi;
  final String specialtyMarathi;
  final int experienceYears;
  final double rating;
  final String initials;
  final List<String> supportedCropIds;
}

/// Pricing and time limit rules for initial connect and session extension.
class ConsultationPricing {
  const ConsultationPricing({
    this.feeInRupees = 15,
    this.duration = const Duration(minutes: 5),
    this.extensionFeeInRupees = 15,
    this.extensionDuration = const Duration(minutes: 5),
  });

  final int feeInRupees;
  final Duration duration;
  final int extensionFeeInRupees;
  final Duration extensionDuration;

  /// Calculates dynamic fee for the given duration in minutes (minimum 5 minutes are required).
  static int calculateDynamicFee(int minutes) {
    final effectiveMinutes = minutes < 5 ? 5 : minutes;
    final blocks = (effectiveMinutes / 5).ceil();
    return blocks * 15;
  }
}

/// Payment option chosen before connecting to an expert.
enum PaymentMethod { wallet, upi }

/// Originator of a message in the live consultation chat.
enum MessageSender { farmer, expert, system }

/// Represents a crop photo draft/attachment shared pre-call or in chat.
/// Designed so [localPath] / remote URL can plug into image_picker later.
class CropPhotoDraft {
  const CropPhotoDraft({
    required this.id,
    required this.titleMarathi,
    required this.symptomTagMarathi,
    required this.tintColor,
    required this.icon,
    this.localPath,
  });

  final String id;
  final String titleMarathi;
  final String symptomTagMarathi;
  final Color tintColor;
  final IconData icon;
  final String? localPath;
}

/// A single message exchanged during an active consultation.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.photo,
  });

  final String id;
  final MessageSender sender;
  final String text;
  final DateTime timestamp;
  final CropPhotoDraft? photo;
}

/// Active or completed consultation metadata returned when starting a session.
class ConsultationSession {
  const ConsultationSession({
    required this.id,
    required this.crop,
    required this.expert,
    required this.feePaid,
    required this.totalDuration,
    required this.startedAt,
    required this.paymentMethod,
    this.issueNote,
    this.attachedPhotos = const [],
  });

  final String id;
  final Crop crop;
  final Expert expert;
  final int feePaid;
  final Duration totalDuration;
  final DateTime startedAt;
  final PaymentMethod paymentMethod;
  final String? issueNote;
  final List<CropPhotoDraft> attachedPhotos;

  ConsultationSession copyWith({
    int? feePaid,
    Duration? totalDuration,
  }) {
    return ConsultationSession(
      id: id,
      crop: crop,
      expert: expert,
      feePaid: feePaid ?? this.feePaid,
      totalDuration: totalDuration ?? this.totalDuration,
      startedAt: startedAt,
      paymentMethod: paymentMethod,
      issueNote: issueNote,
      attachedPhotos: attachedPhotos,
    );
  }
}

/// Completed consultation record displayed in the farmer's consultation history.
class ConsultationRecord {
  const ConsultationRecord({
    required this.id,
    required this.crop,
    required this.expert,
    required this.completedAt,
    required this.usedDuration,
    required this.totalDuration,
    required this.feePaid,
    required this.paymentMethod,
    required this.rating,
    required this.adviceSummaryMarathi,
    this.issueNote,
    this.attachedPhotoCount = 0,
  });

  final String id;
  final Crop crop;
  final Expert expert;
  final DateTime completedAt;
  final Duration usedDuration;
  final Duration totalDuration;
  final int feePaid;
  final PaymentMethod paymentMethod;
  final int rating;
  final String adviceSummaryMarathi;
  final String? issueNote;
  final int attachedPhotoCount;

  ConsultationRecord copyWith({int? rating}) {
    return ConsultationRecord(
      id: id,
      crop: crop,
      expert: expert,
      completedAt: completedAt,
      usedDuration: usedDuration,
      totalDuration: totalDuration,
      feePaid: feePaid,
      paymentMethod: paymentMethod,
      rating: rating ?? this.rating,
      adviceSummaryMarathi: adviceSummaryMarathi,
      issueNote: issueNote,
      attachedPhotoCount: attachedPhotoCount,
    );
  }
}

/// Represents a wallet top-up or consultation payment transaction.
class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.titleMarathi,
    required this.subtitleMarathi,
    required this.amount,
    required this.isCredit,
    required this.timestamp,
    required this.methodLabel,
  });

  final String id;
  final String titleMarathi;
  final String subtitleMarathi;
  final int amount;
  final bool isCredit;
  final DateTime timestamp;
  final String methodLabel;
}
