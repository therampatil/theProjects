import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sheti_vaidya/models/models.dart';
import 'package:sheti_vaidya/screens/session_summary_screen.dart';
import 'package:sheti_vaidya/services/sheti_vaidya_repository.dart';
import 'package:sheti_vaidya/theme/app_theme.dart';
import 'package:sheti_vaidya/widgets/crop_photo_widgets.dart';
import 'package:sheti_vaidya/widgets/minimal_ui.dart';

enum _VideoLayoutMode { normal, expanded, collapsed }

/// Active farmer-expert video call + live chat consultation bounded by a session timer.
class ConsultationScreen extends StatefulWidget {
  const ConsultationScreen({
    super.key,
    required this.repository,
    required this.farmerNotifier,
    required this.session,
  });

  final ShetiVaidyaRepository repository;
  final ValueNotifier<FarmerUser> farmerNotifier;
  final ConsultationSession session;

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  static const List<String> _quickPrompts = [
    'पाने पिवळी पडत आहेत',
    'पिकावर अळी / कीड आहे',
    'कोणती फवारणी करावी?',
  ];

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  Timer? _countdownTimer;
  late ConsultationSession _session;
  late Duration _remaining;
  bool _isMicMuted = false;
  bool _isCameraOff = false;
  bool _isRearCamera = false;
  bool _isSpeakerOn = true;
  bool _isReconnecting = false;
  bool _isExtending = false;
  _VideoLayoutMode _videoMode = _VideoLayoutMode.normal;
  bool _isExpertTyping = false;
  bool _sessionClosed = false;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
    _remaining = _session.totalDuration;
    _seedInitialMessages();
    _startTimer();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _seedInitialMessages() {
    final now = DateTime.now();
    final durationLabel = _session.totalDuration.inMinutes >= 1
        ? '${_session.totalDuration.inMinutes} मिनिटांचा'
        : '${_session.totalDuration.inSeconds} सेकंदांचा';

    _messages.add(
      ChatMessage(
        id: 'sys_1',
        sender: MessageSender.system,
        text: '₹${_session.feePaid} शुल्क भरले • $durationLabel सल्ला सुरू झाला',
        timestamp: now,
      ),
    );

    _messages.add(
      ChatMessage(
        id: 'exp_init',
        sender: MessageSender.expert,
        text:
            'नमस्कार! मी ${_session.expert.nameMarathi}. तुमच्या ${_session.crop.nameMarathi} पिकाबद्दल काय अडचण आहे ते सांगा किंवा कॅमेऱ्यातून पीक दाखवा.',
        timestamp: now,
      ),
    );

    if (_session.attachedPhotos.isNotEmpty) {
      for (final photo in _session.attachedPhotos) {
        _messages.add(
          ChatMessage(
            id: 'pre_${photo.id}_${now.microsecondsSinceEpoch}',
            sender: MessageSender.farmer,
            text: '${_session.crop.nameMarathi}: ${photo.titleMarathi}',
            timestamp: now,
            photo: photo,
          ),
        );
      }
    }

    if (_session.issueNote != null) {
      _messages.add(
        ChatMessage(
          id: 'farmer_init',
          sender: MessageSender.farmer,
          text: _session.issueNote!,
          timestamp: now,
        ),
      );
      _fetchExpertReply(_session.issueNote!);
    } else if (_session.attachedPhotos.isNotEmpty) {
      _fetchExpertReply(
        _session.attachedPhotos.first.titleMarathi,
        photo: _session.attachedPhotos.first,
      );
    }
  }

  void _startTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _sessionClosed) {
        timer.cancel();
        return;
      }

      if (_remaining.inSeconds <= 1) {
        setState(() => _remaining = Duration.zero);
        timer.cancel();
        _finishSession(endedByTimeout: true);
        return;
      }

      setState(() {
        _remaining = Duration(seconds: _remaining.inSeconds - 1);
      });
    });
  }

  Future<void> _sendMessage(String rawText, {CropPhotoDraft? photo}) async {
    final text = rawText.trim();
    if (text.isEmpty || _sessionClosed) return;

    _messageController.clear();
    setState(() {
      _messages.add(
        ChatMessage(
          id: 'f_${DateTime.now().microsecondsSinceEpoch}',
          sender: MessageSender.farmer,
          text: text,
          timestamp: DateTime.now(),
          photo: photo,
        ),
      );
    });
    _scrollToBottom();
    await _fetchExpertReply(text, photo: photo);
  }

  Future<void> _pickAndSendChatPhoto() async {
    final picked = await showCropPhotoPickerSheet(
      context: context,
      options: widget.repository.sampleCropPhotos,
    );
    if (picked == null || !mounted || _sessionClosed) return;
    await _sendMessage(
      '${_session.crop.nameMarathi} पिकाचा फोटो: ${picked.titleMarathi}',
      photo: picked,
    );
  }

  Future<void> _fetchExpertReply(
    String farmerMessage, {
    CropPhotoDraft? photo,
  }) async {
    if (!mounted || _sessionClosed) return;
    setState(() => _isExpertTyping = true);
    _scrollToBottom();

    final reply = await widget.repository.generateExpertReply(
      expert: _session.expert,
      crop: _session.crop,
      farmerMessage: farmerMessage,
      photo: photo,
    );

    if (!mounted || _sessionClosed) return;
    setState(() {
      _isExpertTyping = false;
      _messages.add(
        ChatMessage(
          id: 'e_${DateTime.now().microsecondsSinceEpoch}',
          sender: MessageSender.expert,
          text: reply,
          timestamp: DateTime.now(),
        ),
      );
    });
    _scrollToBottom();
  }

  Future<void> _extendSession() async {
    if (_isExtending || _sessionClosed) return;
    setState(() => _isExtending = true);

    try {
      final farmer = widget.farmerNotifier.value;
      final updated = await widget.repository.extendConsultation(
        session: _session,
        farmer: farmer,
      );
      final pricing = widget.repository.defaultPricing;

      if (_session.paymentMethod == PaymentMethod.wallet) {
        widget.farmerNotifier.value = farmer.copyWith(
          walletBalance: farmer.walletBalance - pricing.extensionFeeInRupees,
        );
      }

      if (!mounted || _sessionClosed) return;
      setState(() {
        _session = updated;
        _remaining += pricing.extensionDuration;
        _isExtending = false;
        _messages.add(
          ChatMessage(
            id: 'sys_ext_${DateTime.now().microsecondsSinceEpoch}',
            sender: MessageSender.system,
            text:
                '₹${pricing.extensionFeeInRupees} भरले • सल्ला वेळ ${pricing.extensionDuration.inMinutes} मिनिटे वाढवली',
            timestamp: DateTime.now(),
          ),
        );
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isExtending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Bad state: ', '')),
        ),
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _confirmEndCall() async {
    if (_sessionClosed) return;
    final shouldEnd = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        title: const Text(
          'सल्ला बंद करायचा का?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'अद्याप ${formatClockDuration(_remaining)} वेळ शिल्लक आहे. तुम्ही आत्ता कॉल बंद केल्यास सत्र पूर्ण मानले जाईल.',
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: TextButton.styleFrom(shape: const StadiumBorder()),
            child: Text(
              'Continue',
              style: AppTheme.displayFont(fontWeight: FontWeight.w600),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              shape: const StadiumBorder(),
            ),
            child: Text(
              'End Call',
              style: AppTheme.displayFont(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldEnd == true) {
      await _finishSession(endedByTimeout: false);
    }
  }

  Future<void> _finishSession({required bool endedByTimeout}) async {
    if (_sessionClosed || !mounted) return;
    _sessionClosed = true;
    _countdownTimer?.cancel();

    final used = _session.totalDuration - _remaining;
    final safeUsed = used.isNegative ? Duration.zero : used;
    final record = await widget.repository.completeConsultation(
      session: _session,
      usedDuration: safeUsed,
    );

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SessionSummaryScreen(
          repository: widget.repository,
          record: record,
          endedByTimeout: endedByTimeout,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pricing = widget.repository.defaultPricing;
    final totalSecs = _session.totalDuration.inSeconds;
    final progress = totalSecs == 0
        ? 0.0
        : (_remaining.inSeconds / totalSecs).clamp(0.0, 1.0);
    final isLowTime = _remaining.inSeconds <= 120;
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 80;
    final effectiveVideoMode =
        isKeyboardOpen ? _VideoLayoutMode.collapsed : _videoMode;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmEndCall();
        }
      },
      child: Scaffold(
        body: ResponsiveShell(
          child: SafeArea(
            child: Column(
              children: [
                _ConsultationHeader(
                  session: _session,
                  remaining: _remaining,
                  isLowTime: isLowTime,
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 4,
                      backgroundColor: AppColors.surfaceMuted,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isLowTime ? AppColors.warningText : AppColors.primary,
                      ),
                    ),
                  ),
                ),
                if (isLowTime)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      8,
                      AppSpacing.md,
                      0,
                    ),
                    padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
                    decoration: BoxDecoration(
                      color: AppColors.warningBg,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'सल्ला वेळ संपत आली • ${formatClockDuration(_remaining)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.warningText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _isExtending ? null : _extendSession,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.warningText,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 28),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            _isExtending
                                ? '...'
                                : 'Extend +${pricing.extensionDuration.inMinutes}m (₹${pricing.extensionFeeInRupees})',
                            style: AppTheme.displayFont(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: _VideoCallPanel(
                    expert: _session.expert,
                    mode: effectiveVideoMode,
                    isMicMuted: _isMicMuted,
                    isCameraOff: _isCameraOff,
                    isRearCamera: _isRearCamera,
                    isSpeakerOn: _isSpeakerOn,
                    isReconnecting: _isReconnecting,
                    onToggleCollapse: () => setState(() {
                      _videoMode = _videoMode == _VideoLayoutMode.collapsed
                          ? _VideoLayoutMode.normal
                          : _VideoLayoutMode.collapsed;
                    }),
                    onToggleExpand: () => setState(() {
                      _videoMode = _videoMode == _VideoLayoutMode.expanded
                          ? _VideoLayoutMode.normal
                          : _VideoLayoutMode.expanded;
                    }),
                    onToggleNetworkPreview: () =>
                        setState(() => _isReconnecting = !_isReconnecting),
                    onToggleMic: () =>
                        setState(() => _isMicMuted = !_isMicMuted),
                    onToggleCamera: () =>
                        setState(() => _isCameraOff = !_isCameraOff),
                    onSwitchCamera: () =>
                        setState(() => _isRearCamera = !_isRearCamera),
                    onToggleSpeaker: () =>
                        setState(() => _isSpeakerOn = !_isSpeakerOn),
                    onEndCall: _confirmEndCall,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'थेट चॅट',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        _isExpertTyping
                            ? 'तज्ज्ञ टाइप करत आहेत...'
                            : 'जोडलेले आहे',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: _isExpertTyping
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 6,
                    ),
                    itemCount: _messages.length + (_isExpertTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isExpertTyping && index == _messages.length) {
                        return const _TypingBubble();
                      }
                      final msg = _messages[index];
                      return _ChatBubble(
                        message: msg,
                        cropNameMarathi: _session.crop.nameMarathi,
                      );
                    },
                  ),
                ),
                _QuickPromptStrip(
                  prompts: _quickPrompts,
                  onTapPrompt: (prompt) => _sendMessage(prompt),
                ),
                _ChatComposer(
                  controller: _messageController,
                  onAttachSamplePhoto: _pickAndSendChatPhoto,
                  onSend: () => _sendMessage(_messageController.text),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsultationHeader extends StatelessWidget {
  const _ConsultationHeader({
    required this.session,
    required this.remaining,
    required this.isLowTime,
  });

  final ConsultationSession session;
  final Duration remaining;
  final bool isLowTime;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.surfaceMuted,
            child: Text(
              session.expert.initials,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.expert.nameMarathi,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'पीक: ${session.crop.nameMarathi} • ₹${session.feePaid}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          StatusPill(
            label: formatClockDuration(remaining),
            icon: Icons.timer_outlined,
            backgroundColor:
                isLowTime ? AppColors.warningBg : AppColors.surfaceMuted,
            textColor: isLowTime ? AppColors.warningText : AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _VideoCallPanel extends StatelessWidget {
  const _VideoCallPanel({
    required this.expert,
    required this.mode,
    required this.isMicMuted,
    required this.isCameraOff,
    required this.isRearCamera,
    required this.isSpeakerOn,
    required this.isReconnecting,
    required this.onToggleCollapse,
    required this.onToggleExpand,
    required this.onToggleNetworkPreview,
    required this.onToggleMic,
    required this.onToggleCamera,
    required this.onSwitchCamera,
    required this.onToggleSpeaker,
    required this.onEndCall,
  });

  final Expert expert;
  final _VideoLayoutMode mode;
  final bool isMicMuted;
  final bool isCameraOff;
  final bool isRearCamera;
  final bool isSpeakerOn;
  final bool isReconnecting;
  final VoidCallback onToggleCollapse;
  final VoidCallback onToggleExpand;
  final VoidCallback onToggleNetworkPreview;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleCamera;
  final VoidCallback onSwitchCamera;
  final VoidCallback onToggleSpeaker;
  final VoidCallback onEndCall;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final double expandedHeight;
    if (mode == _VideoLayoutMode.expanded) {
      expandedHeight = screenHeight < 680 ? 250.0 : 320.0;
    } else {
      expandedHeight = screenHeight < 680 ? 192.0 : 224.0;
    }

    if (mode == _VideoLayoutMode.collapsed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.videoCanvas, AppColors.videoCanvasLight],
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Flexible(
              child: StatusPill(
                label: isReconnecting
                    ? 'पुन्हा जोडत आहोत...'
                    : 'व्हिडिओ कॉल सुरू',
                dotColor:
                    isReconnecting ? AppColors.warningText : AppColors.onlineDot,
                backgroundColor: AppColors.videoSurface,
                textColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: onToggleMic,
              visualDensity: VisualDensity.compact,
              tooltip: isMicMuted ? 'Unmute' : 'Mute',
              icon: Icon(
                isMicMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
            IconButton(
              onPressed: onToggleCollapse,
              visualDensity: VisualDensity.compact,
              tooltip: 'Show Video',
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
                size: 21,
              ),
            ),
            IconButton(
              onPressed: onEndCall,
              visualDensity: VisualDensity.compact,
              tooltip: 'End Call',
              style: IconButton.styleFrom(backgroundColor: AppColors.danger),
              icon: const Icon(
                Icons.call_end_rounded,
                color: Colors.white,
                size: 17,
              ),
            ),
          ],
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      height: expandedHeight,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.videoCanvas, AppColors.videoCanvasLight],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.videoCanvas.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: InkWell(
              onTap: onToggleNetworkPreview,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: isReconnecting
                      ? AppColors.warningText.withValues(alpha: 0.9)
                      : Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 3.5,
                      backgroundColor:
                          isReconnecting ? Colors.white : AppColors.onlineDot,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isReconnecting
                          ? 'नेटवर्क कमकुवत — पुन्हा जोडत आहोत...'
                          : 'व्हिडिओ कॉल जोडलेले आहे',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: -4,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: onToggleExpand,
                  tooltip: mode == _VideoLayoutMode.expanded
                      ? 'Normal Video'
                      : 'Expand Video',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.10),
                  ),
                  icon: Icon(
                    mode == _VideoLayoutMode.expanded
                        ? Icons.close_fullscreen_rounded
                        : Icons.open_in_full_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onToggleCollapse,
                  tooltip: 'Minimize Video',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.10),
                  ),
                  icon: const Icon(
                    Icons.keyboard_arrow_up_rounded,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 34),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: (isReconnecting
                                ? AppColors.warningText
                                : AppColors.onlineDot)
                            .withValues(alpha: 0.5),
                        width: 1.5,
                      ),
                    ),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.videoSurface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: (isReconnecting
                                  ? AppColors.warningText
                                  : AppColors.onlineDot)
                              .withValues(alpha: 0.8),
                          width: 1.8,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        expert.initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    expert.nameMarathi,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    isReconnecting
                        ? 'संपर्क पुन्हा जोडत आहोत...'
                        : 'थेट मार्गदर्शन सुरू आहे',
                    style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 78,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.videoSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white24),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isCameraOff
                        ? Icons.videocam_off_rounded
                        : (isRearCamera
                            ? Icons.eco_outlined
                            : Icons.person_outline_rounded),
                    color: isCameraOff ? Colors.white54 : Colors.white,
                    size: 18,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isCameraOff
                        ? 'कॅमेरा बंद'
                        : (isRearCamera ? 'मागील कॅमेरा' : 'तुम्ही'),
                    style: const TextStyle(color: Colors.white70, fontSize: 9.5),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.24),
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CallControlButton(
                    icon: isMicMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                    tooltip: isMicMuted ? 'Unmute' : 'Mute',
                    active: !isMicMuted,
                    onPressed: onToggleMic,
                  ),
                  const SizedBox(width: 5),
                  _CallControlButton(
                    icon: isCameraOff
                        ? Icons.videocam_off_rounded
                        : Icons.videocam_rounded,
                    tooltip: isCameraOff ? 'Camera On' : 'Camera Off',
                    active: !isCameraOff,
                    onPressed: onToggleCamera,
                  ),
                  const SizedBox(width: 5),
                  _CallControlButton(
                    icon: Icons.cameraswitch_rounded,
                    tooltip: 'Switch Camera',
                    active: !isCameraOff,
                    onPressed: onSwitchCamera,
                  ),
                  const SizedBox(width: 5),
                  _CallControlButton(
                    icon: isSpeakerOn
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                    tooltip: 'Speaker',
                    active: isSpeakerOn,
                    onPressed: onToggleSpeaker,
                  ),
                  const SizedBox(width: 5),
                  _CallControlButton(
                    icon: Icons.call_end_rounded,
                    tooltip: 'End Call',
                    backgroundColor: AppColors.danger,
                    onPressed: onEndCall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CallControlButton extends StatelessWidget {
  const _CallControlButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.active = true,
    this.backgroundColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool active;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ??
        (active ? AppColors.videoSurface : Colors.white.withValues(alpha: 0.2));

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 17),
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.cropNameMarathi,
  });

  final ChatMessage message;
  final String cropNameMarathi;

  @override
  Widget build(BuildContext context) {
    if (message.sender == MessageSender.system) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceFaint,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            message.text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    final isFarmer = message.sender == MessageSender.farmer;
    return Align(
      alignment: isFarmer ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        decoration: BoxDecoration(
          color: isFarmer ? AppColors.primary : AppColors.surfaceFaint,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isFarmer ? 20 : 6),
            bottomRight: Radius.circular(isFarmer ? 6 : 20),
          ),
          border: isFarmer ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.photo != null)
              ChatPhotoCard(
                photo: message.photo!,
                isFarmer: isFarmer,
                onTap: () => showCropPhotoPreview(
                  context: context,
                  photo: message.photo!,
                  cropNameMarathi: cropNameMarathi,
                ),
              ),
            Text(
              message.text,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: isFarmer ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceFaint,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: const Text(
          'तज्ज्ञ उत्तर देत आहेत...',
          style: TextStyle(
            fontSize: 12.5,
            color: AppColors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }
}

class _QuickPromptStrip extends StatelessWidget {
  const _QuickPromptStrip({
    required this.prompts,
    required this.onTapPrompt,
  });

  final List<String> prompts;
  final ValueChanged<String> onTapPrompt;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: prompts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final prompt = prompts[index];
          return ActionChip(
            label: Text(prompt),
            onPressed: () => onTapPrompt(prompt),
            backgroundColor: AppColors.surfaceFaint,
            side: const BorderSide(color: AppColors.border),
            labelStyle: const TextStyle(
              fontSize: 12,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
          );
        },
      ),
    );
  }
}

class _ChatComposer extends StatelessWidget {
  const _ChatComposer({
    required this.controller,
    required this.onAttachSamplePhoto,
    required this.onSend,
  });

  final TextEditingController controller;
  final VoidCallback onAttachSamplePhoto;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        8,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onAttachSamplePhoto,
            tooltip: 'Attach Crop Photo',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surfaceFaint,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.border),
              ),
            ),
            icon: const Icon(
              Icons.add_photo_alternate_outlined,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: 'तुमचा प्रश्न लिहा...',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onSend,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size(64, 46),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
            child: Text(
              'Send',
              style: AppTheme.displayFont(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
