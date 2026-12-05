import 'package:flutter/material.dart';
import 'package:sheti_vaidya/models/models.dart';

/// Exception thrown when no agricultural expert is immediately free for matching.
class ExpertBusyException implements Exception {
  const ExpertBusyException([
    this.message = 'सध्या सर्व कृषी तज्ज्ञ इतर कॉलवर व्यस्त आहेत.',
  ]);

  final String message;

  @override
  String toString() => message;
}

/// Contract between the Flutter UI and future backend services (REST / WebSocket / WebRTC).
abstract class ShetiVaidyaRepository {
  /// Standard fee and time limit applied to each farmer-expert connect.
  ConsultationPricing get defaultPricing;

  /// Sample crop leaf photo presets used before wiring real camera/gallery storage.
  List<CropPhotoDraft> get sampleCropPhotos;

  /// Verifies the OTP for [phone]. Returns an existing [FarmerUser], or null if
  /// the farmer needs to complete their profile (name, address, taluka).
  Future<FarmerUser?> verifyOtpAndFetchFarmer({
    required String phone,
    required String otp,
  });

  /// Registers a first-time farmer profile after mobile + OTP verification.
  Future<FarmerUser> registerFarmerProfile({
    required String phone,
    required String name,
    required String address,
    required String taluka,
  });

  /// Updates existing farmer profile details (name, address, taluka).
  Future<FarmerUser> updateFarmerProfile({
    required FarmerUser farmer,
    required String name,
    required String address,
    required String taluka,
  });

  /// Returns the supported crop list shown on the Home screen.
  Future<List<Crop>> fetchCrops();

  /// Returns completed consultation records ordered newest-first.
  Future<List<ConsultationRecord>> fetchConsultationHistory();

  /// Returns wallet top-up and consultation payment transactions newest-first.
  Future<List<WalletTransaction>> fetchWalletTransactions();

  /// Adds [amount] rupees to the farmer's wallet using [methodLabel].
  Future<FarmerUser> topUpWallet({
    required FarmerUser farmer,
    required int amount,
    required String methodLabel,
  });

  /// Matches an available agricultural expert specialized in [crop].
  Future<Expert> matchExpertForCrop(Crop crop);

  /// Charges the per-connect fee and initializes a timed consultation session.
  /// Allows [customDuration] and [customFee] when farmer dynamically adjusts call duration.
  Future<ConsultationSession> startPaidConsultation({
    required FarmerUser farmer,
    required Crop crop,
    required Expert expert,
    required PaymentMethod paymentMethod,
    Duration? customDuration,
    int? customFee,
    String? issueNote,
    List<CropPhotoDraft> attachedPhotos = const [],
  });

  /// Extends an active consultation session by [defaultPricing.extensionDuration].
  Future<ConsultationSession> extendConsultation({
    required ConsultationSession session,
    required FarmerUser farmer,
    Duration? extensionDuration,
    int? extensionFee,
  });

  /// Finalizes a consultation, stores it in history, and returns the record with advice.
  Future<ConsultationRecord> completeConsultation({
    required ConsultationSession session,
    required Duration usedDuration,
    int rating = 5,
  });

  /// Updates the farmer's star rating on an existing consultation record.
  Future<void> updateConsultationRating({
    required String recordId,
    required int rating,
  });

  /// Generates a contextual expert reply in Marathi during the consultation chat.
  Future<String> generateExpertReply({
    required Expert expert,
    required Crop crop,
    required String farmerMessage,
    CropPhotoDraft? photo,
  });
}

/// In-memory mock implementation used for the frontend prototype before backend integration.
class MockShetiVaidyaRepository implements ShetiVaidyaRepository {
  MockShetiVaidyaRepository({
    this.authDelay = const Duration(milliseconds: 350),
    this.matchDelay = const Duration(milliseconds: 1100),
    this.replyDelay = const Duration(milliseconds: 900),
    ConsultationPricing? pricing,
    bool simulateFirstMatchBusy = false,
  })  : _pricing = pricing ??
            const ConsultationPricing(
              feeInRupees: 15,
              duration: Duration(minutes: 5),
              extensionFeeInRupees: 15,
              extensionDuration: Duration(minutes: 5),
            ),
        _simulateFirstMatchBusy = simulateFirstMatchBusy {
    _usersByPhone['9876543210'] = const FarmerUser(
      id: 'farmer_9876543210',
      name: 'राम पाटील',
      phone: '9876543210',
      address: 'माळेगाव बुद्रुक',
      taluka: 'बारामती',
      walletBalance: 500,
    );
    _history.addAll(_initialSeedHistory);
    _transactions.addAll(_initialSeedTransactions);
  }

  final Duration authDelay;
  final Duration matchDelay;
  final Duration replyDelay;
  final ConsultationPricing _pricing;
  bool _simulateFirstMatchBusy;

  final Map<String, FarmerUser> _usersByPhone = {};
  final List<ConsultationRecord> _history = [];
  final List<WalletTransaction> _transactions = [];

  @override
  ConsultationPricing get defaultPricing => _pricing;

  @override
  List<CropPhotoDraft> get sampleCropPhotos => const [
        CropPhotoDraft(
          id: 'photo_yellow',
          titleMarathi: 'पिवळी पडलेली पाने',
          symptomTagMarathi: 'अन्नद्रव्य कमतरता नमुना',
          tintColor: Color(0xFFD99B26),
          icon: Icons.eco_rounded,
        ),
        CropPhotoDraft(
          id: 'photo_spots',
          titleMarathi: 'पानांवर काळे / तपकिरी डाग',
          symptomTagMarathi: 'करपा / बुरशी लक्षण',
          tintColor: Color(0xFF8D5B32),
          icon: Icons.grain_rounded,
        ),
        CropPhotoDraft(
          id: 'photo_pest',
          titleMarathi: 'अळी व कीड प्रादुर्भाव',
          symptomTagMarathi: 'पाने कुरतडलेली स्थिती',
          tintColor: Color(0xFF2F8550),
          icon: Icons.bug_report_outlined,
        ),
        CropPhotoDraft(
          id: 'photo_field',
          titleMarathi: 'संपूर्ण पिकाची पाहणी',
          symptomTagMarathi: 'शेत प्लॉट फोटो',
          tintColor: Color(0xFF1B6B3A),
          icon: Icons.landscape_outlined,
        ),
      ];

  static const List<Crop> _crops = [
    Crop(
      id: 'cotton',
      nameMarathi: 'कापूस',
      focusMarathi: 'बोंडअळी, लाल्या रोग',
      icon: Icons.eco_outlined,
    ),
    Crop(
      id: 'soybean',
      nameMarathi: 'सोयाबीन',
      focusMarathi: 'पिवळा मोझॅक, अळी',
      icon: Icons.grass_outlined,
    ),
    Crop(
      id: 'sugarcane',
      nameMarathi: 'ऊस',
      focusMarathi: 'हुमणी कीड, खत नियोजन',
      icon: Icons.park_outlined,
    ),
    Crop(
      id: 'onion',
      nameMarathi: 'कांदा',
      focusMarathi: 'करपा, थ्रिप्स नियंत्रण',
      icon: Icons.spa_outlined,
    ),
    Crop(
      id: 'wheat',
      nameMarathi: 'गहू',
      focusMarathi: 'तांबेरा, पाणी नियोजन',
      icon: Icons.agriculture_outlined,
    ),
    Crop(
      id: 'pulses',
      nameMarathi: 'तूर / हरभरा',
      focusMarathi: 'मर रोग, घाटे अळी',
      icon: Icons.grain_outlined,
    ),
    Crop(
      id: 'fruits',
      nameMarathi: 'द्राक्षे / डाळिंब',
      focusMarathi: 'डाऊनी, तेल्या रोग',
      icon: Icons.local_florist_outlined,
    ),
    Crop(
      id: 'vegetables',
      nameMarathi: 'भाजीपाला',
      focusMarathi: 'टोमॅटो, मिरची, कोबी',
      icon: Icons.yard_outlined,
    ),
  ];

  static const List<Expert> _experts = [
    Expert(
      id: 'exp_1',
      nameMarathi: 'तज्ज्ञ राजेश देशमुख',
      qualificationMarathi: 'एम.एस्सी. (कृषी कीटकशास्त्र), केव्हीके',
      specialtyMarathi: 'कापूस, तूर व कीड व्यवस्थापन तज्ज्ञ',
      experienceYears: 12,
      rating: 4.9,
      initials: 'रादे',
      supportedCropIds: ['cotton', 'pulses', 'soybean'],
    ),
    Expert(
      id: 'exp_2',
      nameMarathi: 'प्रा. स्नेहलता पाटील',
      qualificationMarathi: 'पीएच.डी. (वनस्पती रोगशास्त्र)',
      specialtyMarathi: 'कांदा, गहू व रोग नियंत्रण तज्ज्ञ',
      experienceYears: 9,
      rating: 4.8,
      initials: 'स्नेपा',
      supportedCropIds: ['onion', 'wheat', 'vegetables'],
    ),
    Expert(
      id: 'exp_3',
      nameMarathi: 'तज्ज्ञ अमोल जाधव',
      qualificationMarathi: 'एम.एस्सी. (उद्यानविद्या व मृदाशास्त्र)',
      specialtyMarathi: 'ऊस व फळबाग पोषण सल्लागार',
      experienceYears: 11,
      rating: 4.9,
      initials: 'अजा',
      supportedCropIds: ['sugarcane', 'fruits'],
    ),
  ];

  static final List<ConsultationRecord> _initialSeedHistory = [
    ConsultationRecord(
      id: 'hist_seed_1',
      crop: _crops[1],
      expert: _experts[0],
      completedAt: DateTime.now().subtract(const Duration(days: 3)),
      usedDuration: const Duration(minutes: 4, seconds: 20),
      totalDuration: const Duration(minutes: 5),
      feePaid: 15,
      paymentMethod: PaymentMethod.upi,
      rating: 5,
      issueNote: 'पाने पिवळी पडत आहेत',
      attachedPhotoCount: 1,
      adviceSummaryMarathi:
          'पिवळ्या मोझॅकपासून बचावासाठी पांढरी माशी नियंत्रणाकरिता निंबोळी अर्क ५% फवारणी करा आणि रोगट झाडे त्वरित काढून नष्ट करा.',
    ),
  ];

  static final List<WalletTransaction> _initialSeedTransactions = [
    WalletTransaction(
      id: 'txn_seed_1',
      titleMarathi: 'वॉलेट रिचार्ज',
      subtitleMarathi: 'UPI द्वारे शिल्लक जमा',
      amount: 500,
      isCredit: true,
      timestamp: DateTime.now().subtract(const Duration(days: 4)),
      methodLabel: 'UPI',
    ),
    WalletTransaction(
      id: 'txn_seed_2',
      titleMarathi: 'सल्ला शुल्क • सोयाबीन',
      subtitleMarathi: 'तज्ज्ञ राजेश देशमुख',
      amount: 15,
      isCredit: false,
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
      methodLabel: 'UPI',
    ),
  ];

  @override
  Future<FarmerUser?> verifyOtpAndFetchFarmer({
    required String phone,
    required String otp,
  }) async {
    await Future<void>.delayed(authDelay);
    return _usersByPhone[phone.trim()];
  }

  @override
  Future<FarmerUser> registerFarmerProfile({
    required String phone,
    required String name,
    required String address,
    required String taluka,
  }) async {
    await Future<void>.delayed(authDelay);
    final cleanPhone = phone.trim();
    final user = FarmerUser(
      id: 'farmer_$cleanPhone',
      name: name.trim(),
      phone: cleanPhone,
      address: address.trim(),
      taluka: taluka.trim(),
      walletBalance: 500,
    );
    _usersByPhone[cleanPhone] = user;
    return user;
  }

  @override
  Future<FarmerUser> updateFarmerProfile({
    required FarmerUser farmer,
    required String name,
    required String address,
    required String taluka,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final updated = farmer.copyWith(
      name: name.trim(),
      address: address.trim(),
      taluka: taluka.trim(),
    );
    _usersByPhone[updated.phone] = updated;
    return updated;
  }

  @override
  Future<List<Crop>> fetchCrops() async {
    return _crops;
  }

  @override
  Future<List<ConsultationRecord>> fetchConsultationHistory() async {
    return List<ConsultationRecord>.unmodifiable(_history);
  }

  @override
  Future<List<WalletTransaction>> fetchWalletTransactions() async {
    return List<WalletTransaction>.unmodifiable(_transactions);
  }

  @override
  Future<FarmerUser> topUpWallet({
    required FarmerUser farmer,
    required int amount,
    required String methodLabel,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final updated = farmer.copyWith(walletBalance: farmer.walletBalance + amount);
    _usersByPhone[updated.phone] = updated;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'txn_${DateTime.now().microsecondsSinceEpoch}',
        titleMarathi: 'वॉलेट रिचार्ज',
        subtitleMarathi: '$methodLabel द्वारे जमा',
        amount: amount,
        isCredit: true,
        timestamp: DateTime.now(),
        methodLabel: methodLabel,
      ),
    );
    return updated;
  }

  @override
  Future<Expert> matchExpertForCrop(Crop crop) async {
    await Future<void>.delayed(matchDelay);
    if (_simulateFirstMatchBusy) {
      _simulateFirstMatchBusy = false;
      throw const ExpertBusyException();
    }
    return _experts.firstWhere(
      (expert) => expert.supportedCropIds.contains(crop.id),
      orElse: () => _experts.first,
    );
  }

  @override
  Future<ConsultationSession> startPaidConsultation({
    required FarmerUser farmer,
    required Crop crop,
    required Expert expert,
    required PaymentMethod paymentMethod,
    Duration? customDuration,
    int? customFee,
    String? issueNote,
    List<CropPhotoDraft> attachedPhotos = const [],
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final effectiveDuration = customDuration ?? _pricing.duration;
    final effectiveFee = customFee ??
        ConsultationPricing.calculateDynamicFee(effectiveDuration.inMinutes);

    if (paymentMethod == PaymentMethod.wallet &&
        farmer.walletBalance < effectiveFee) {
      throw StateError('वॉलेटमध्ये पुरेशी शिल्लक नाही.');
    }

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'txn_${DateTime.now().microsecondsSinceEpoch}',
        titleMarathi: 'सल्ला शुल्क • ${crop.nameMarathi}',
        subtitleMarathi: expert.nameMarathi,
        amount: effectiveFee,
        isCredit: false,
        timestamp: DateTime.now(),
        methodLabel: paymentMethod == PaymentMethod.wallet ? 'Wallet' : 'UPI',
      ),
    );

    return ConsultationSession(
      id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
      crop: crop,
      expert: expert,
      feePaid: effectiveFee,
      totalDuration: effectiveDuration,
      startedAt: DateTime.now(),
      paymentMethod: paymentMethod,
      issueNote: issueNote?.trim().isEmpty ?? true ? null : issueNote!.trim(),
      attachedPhotos: List<CropPhotoDraft>.unmodifiable(attachedPhotos),
    );
  }

  @override
  Future<ConsultationSession> extendConsultation({
    required ConsultationSession session,
    required FarmerUser farmer,
    Duration? extensionDuration,
    int? extensionFee,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final extDuration = extensionDuration ?? _pricing.extensionDuration;
    final extFee = extensionFee ??
        ConsultationPricing.calculateDynamicFee(extDuration.inMinutes);

    if (session.paymentMethod == PaymentMethod.wallet &&
        farmer.walletBalance < extFee) {
      throw StateError('वेळ वाढवण्यासाठी वॉलेटमध्ये पुरेशी शिल्लक नाही.');
    }

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'txn_${DateTime.now().microsecondsSinceEpoch}',
        titleMarathi:
            'वेळ वाढ (+${extDuration.inMinutes} मि.) • ${session.crop.nameMarathi}',
        subtitleMarathi: session.expert.nameMarathi,
        amount: extFee,
        isCredit: false,
        timestamp: DateTime.now(),
        methodLabel:
            session.paymentMethod == PaymentMethod.wallet ? 'Wallet' : 'UPI',
      ),
    );

    return session.copyWith(
      feePaid: session.feePaid + extFee,
      totalDuration: session.totalDuration + extDuration,
    );
  }

  @override
  Future<ConsultationRecord> completeConsultation({
    required ConsultationSession session,
    required Duration usedDuration,
    int rating = 5,
  }) async {
    final advice = _buildAdviceSummary(session.crop, session.issueNote);
    final record = ConsultationRecord(
      id: 'rec_${session.id}',
      crop: session.crop,
      expert: session.expert,
      completedAt: DateTime.now(),
      usedDuration: usedDuration,
      totalDuration: session.totalDuration,
      feePaid: session.feePaid,
      paymentMethod: session.paymentMethod,
      rating: rating,
      adviceSummaryMarathi: advice,
      issueNote: session.issueNote,
      attachedPhotoCount: session.attachedPhotos.length,
    );
    _history.insert(0, record);
    return record;
  }

  @override
  Future<void> updateConsultationRating({
    required String recordId,
    required int rating,
  }) async {
    final idx = _history.indexWhere((record) => record.id == recordId);
    if (idx != -1) {
      _history[idx] = _history[idx].copyWith(rating: rating);
    }
  }

  String _buildAdviceSummary(Crop crop, String? issueNote) {
    final note = issueNote ?? '';
    if (note.contains('पिवळी')) {
      return '${crop.nameMarathi} पिकासाठी सूक्ष्म अन्नद्रव्ये (झिंक + फेरस) फवारणी आणि संतुलित नत्र मात्रा सकाळच्या वेळेत द्यावी.';
    }
    if (note.contains('अळी') || note.contains('कीड')) {
      return '${crop.nameMarathi} पिकावर निंबोळी अर्क ५% ची फवारणी करून कामगंध सापळे (एकरी ५) लावावेत.';
    }
    if (note.contains('बुरशी') || note.contains('डाग')) {
      return '${crop.nameMarathi} पिकात अतिरिक्त पाणी टाळून शिफारस केलेल्या बुरशीनाशकाची प्रतिबंधात्मक फवारणी करावी.';
    }
    return '${crop.nameMarathi} पिकाच्या वाढीसाठी जमिनीतील ओलावा तपासून खत व फवारणीचे वेळापत्रक पाळावे. ५ दिवसांनी पुन्हा निरीक्षण करा.';
  }

  @override
  Future<String> generateExpertReply({
    required Expert expert,
    required Crop crop,
    required String farmerMessage,
    CropPhotoDraft? photo,
  }) async {
    await Future<void>.delayed(replyDelay);
    final text = farmerMessage.toLowerCase();

    if (photo != null) {
      if (photo.id == 'photo_yellow') {
        return 'तुमचा "${photo.titleMarathi}" फोटो पाहिला. ${crop.nameMarathi} मध्ये नत्र आणि मॅग्नेशियमची कमतरता दिसते आहे — १% मॅग्नेशियम सल्फेट फवारणी उपयुक्त ठरेल.';
      }
      if (photo.id == 'photo_spots') {
        return 'तुमचा "${photo.titleMarathi}" फोटो मिळाला आहे. पानावरील डाग सुरुवातीचा बुरशीजन्य करपा दर्शवतात — आपण कॉलवर फवारणीचे अचूक प्रमाण पाहूया.';
      }
      if (photo.id == 'photo_pest') {
        return 'तुमचा "${photo.titleMarathi}" फोटो तपासला. अळीचा प्रादुर्भाव कमी ठेवण्यासाठी त्वरित निंबोळी अर्क ५% फवारणी करा आणि प्रभावित पाने वेगळी करा.';
      }
      return 'तुमचा "${photo.titleMarathi}" फोटो स्पष्ट मिळाला आहे. यावरून ${crop.nameMarathi} पिकाची अवस्था चांगली समजली — व्हिडिओवर मुळाजवळचा भागही दाखवा.';
    }

    if (text.contains('पिवळी') || text.contains('पिवळ') || text.contains('रंग')) {
      return 'तुमच्या ${crop.nameMarathi} पिकाची पाने पिवळी पडत असतील तर नत्र (युरिया) किंवा सूक्ष्म अन्नद्रव्यांची कमतरता असू शकते. कृपया व्हिडिओवर जवळून पान दाखवा, मी लगेच अचूक मात्रा सांगतो.';
    }
    if (text.contains('अळी') || text.contains('कीड') || text.contains('किड')) {
      return '${crop.nameMarathi} पिकावर अळी किंवा रसशोषक किडींचा प्रादुर्भाव असल्यास सुरुवातीला निंबोळी अर्क ५% फवारणी फायदेशीर ठरते. प्रादुर्भाव जास्त असल्यास योग्य कीटकनाशकाचे प्रमाण आपण कॉलवर पाहूया.';
    }
    if (text.contains('खत') || text.contains('पाणी') || text.contains('फवारणी')) {
      return '${crop.nameMarathi} साठी जमिनीतील ओलावा तपासून सकाळच्या किंवा संध्याकाळच्या वेळेत फवारणी करावी. पिकाचे वय किती दिवसांचे आहे ते सांगा, त्यानुसार खत व फवारणी वेळापत्रक देतो.';
    }
    if (text.contains('फोटो') || text.contains('photo')) {
      return 'फोटो मिळाला आहे. पानावरील डाग स्पष्ट दिसत आहेत — हा सुरुवातीचा बुरशीजन्य परिणाम वाटतोय. आपण व्हिडिओ कॉलवर पिकाची उंची व मुळाजवळचा भागही तपासूया.';
    }

    return 'समजले. तुमच्या ${crop.nameMarathi} पिकाची स्थिती मी नोंदवली आहे. कृपया कॅमेरा थोडा पिकाच्या पानांकडे धरून ठेवा जेणेकरून अचूक सल्ला देता येईल.';
  }
}
