import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/margly_strings.dart';
import '../models/models.dart';
import '../security/margly_security.dart';
import '../services/kyc_store.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';
import 'legal_dpdp_screens.dart';

class MarglySignUpResult {
  final String name;
  final String phone;
  final UserRole role;
  final String? shopName;
  final String maskedAadhaar;
  final String referralCode;
  final String? appliedReferralCode;
  final EmergencyContact? emergencyContact;
  final bool openHomeDirectly;

  const MarglySignUpResult({
    required this.name,
    required this.phone,
    required this.role,
    this.shopName,
    required this.maskedAadhaar,
    required this.referralCode,
    this.appliedReferralCode,
    this.emergencyContact,
    this.openHomeDirectly = false,
  });
}

/// Complete, refined 4-step Sign Up + KYC Verification + Welcome Confetti wizard
/// shared across Margly Driver and Margly Partner apps.
///
/// Steps:
/// 1. Account details (name, mobile, role/shop, optional Margly referral code, DPDP consent)
/// 2. 6-digit Mobile OTP verification with live countdown
/// 3. KYC verification (DL/PAN, masked Aadhaar, interactive document upload tiles)
/// 4. Welcome celebration with subtle physics-based confetti + unique Margly referral code
class MarglySignUpKycScreen extends StatefulWidget {
  final AppLanguage language;
  final VoidCallback onToggleLanguage;
  final bool isPartner;
  final ValueChanged<MarglySignUpResult> onComplete;
  final String demoOtp;
  final int otpValiditySeconds;

  const MarglySignUpKycScreen({
    super.key,
    required this.language,
    required this.onToggleLanguage,
    this.isPartner = false,
    required this.onComplete,
    this.demoOtp = '123456',
    this.otpValiditySeconds = 30,
  });

  @override
  State<MarglySignUpKycScreen> createState() => _MarglySignUpKycScreenState();
}

class _MarglySignUpKycScreenState extends State<MarglySignUpKycScreen>
    with TickerProviderStateMixin {
  static const int _otpLength = 6;

  int _step = 0; // 0: details, 1: otp, 2: kyc, 3: welcome
  UserRole _driverRole = UserRole.driver;
  String _corridor = 'NH-48 (Delhi - Jaipur)';
  bool _dpdpAccepted = true;
  String? _error;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _shopCtrl = TextEditingController();
  final _workshopAddressCtrl = TextEditingController();
  final _referralCtrl = TextEditingController();
  final _emergencyNameCtrl = TextEditingController();
  final _emergencyPhoneCtrl = TextEditingController();
  final _dlOrPanCtrl = TextEditingController();
  final _aadhaarCtrl = TextEditingController();
  late final List<TextEditingController> _otpCtrls;
  late final List<FocusNode> _otpNodes;

  // Partner-specific expertise & experience
  String _experience = '3–7 yrs';
  final Set<IssueCategory> _services = {
    IssueCategory.tyre,
    IssueCategory.airBrake,
    IssueCategory.engine,
  };

  // Step 2 OTP state
  Timer? _otpTimer;
  Timer? _resentFeedbackTimer;
  int _secondsLeft = 0;
  bool _resentFeedback = false;

  // Step 3 KYC upload state
  bool _docDlOrPanUploaded = false;
  bool _selfieUploaded = false;
  bool _aadhaarFrontUploaded = false;
  bool _aadhaarBackUploaded = false;
  bool _workshopPhotoUploaded = false;
  bool _verifyingKyc = false;

  // Step 4 Confetti state
  late final AnimationController _confettiCtrl;
  late final List<_ConfettiPiece> _confettiPieces;

  Color get _heroBg =>
      widget.isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue;
  Color get _accent =>
      widget.isPartner ? MarglyColors.emeraldDark : MarglyColors.royalBlue;

  @override
  void initState() {
    super.initState();
    _otpCtrls = List.generate(_otpLength, (_) => TextEditingController());
    _otpNodes = List.generate(_otpLength, (_) => FocusNode());

    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );
    final rng = math.Random(48);
    const palette = [
      Color(0xFFF59E0B), // Gold
      Color(0xFFFF5722), // Highway Orange
      Color(0xFF10B981), // Emerald
      Color(0xFF2563EB), // Royal Blue
      Color(0xFF38BDF8), // Sky
      Color(0xFFFFFFFF), // Pearl
    ];
    _confettiPieces = List.generate(46, (i) {
      return _ConfettiPiece(
        x: rng.nextDouble(),
        startY: -0.05 - rng.nextDouble() * 0.45,
        speed: 0.65 + rng.nextDouble() * 0.65,
        swayAmp: 0.02 + rng.nextDouble() * 0.045,
        swayFreq: 2.0 + rng.nextDouble() * 3.0,
        phase: rng.nextDouble() * math.pi * 2,
        width: 5.5 + rng.nextDouble() * 6.0,
        height: 3.0 + rng.nextDouble() * 4.0,
        rotationSpeed: (rng.nextDouble() - 0.5) * 9.0,
        color: palette[i % palette.length],
        isCircle: i % 4 == 0,
      );
    });
  }

  @override
  void dispose() {
    _otpTimer?.cancel();
    _resentFeedbackTimer?.cancel();
    _confettiCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _shopCtrl.dispose();
    _workshopAddressCtrl.dispose();
    _referralCtrl.dispose();
    _emergencyNameCtrl.dispose();
    _emergencyPhoneCtrl.dispose();
    _dlOrPanCtrl.dispose();
    _aadhaarCtrl.dispose();
    for (final c in _otpCtrls) {
      c.dispose();
    }
    for (final n in _otpNodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _cleanPhone => _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
  String get _enteredOtp => _otpCtrls.map((c) => c.text.trim()).join();
  String get _generatedReferralCode => MarglyReferralCode.forUser(
        userId: '${widget.isPartner ? "partner" : "driver"}-${_nameCtrl.text.trim().toLowerCase()}',
        phone: '+91$_cleanPhone',
      );

  void _fillDemoOtp() {
    for (var i = 0; i < _otpLength; i++) {
      _otpCtrls[i].text = i < widget.demoOtp.length ? widget.demoOtp[i] : '';
    }
  }

  void _startOtpTimer() {
    _otpTimer?.cancel();
    setState(() => _secondsLeft = widget.otpValiditySeconds);
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _submitDetails(bool isHi) {
    final name = MarglySecurity.sanitizeText(_nameCtrl.text, maxLength: 60);
    if (name.length < 2) {
      setState(() => _error = isHi
          ? 'कृपया अपना पूरा नाम दर्ज करें।'
          : 'Please enter your full name.');
      return;
    }
    if (widget.isPartner && _shopCtrl.text.trim().length < 3) {
      setState(() => _error = isHi
          ? 'कृपया अपने गैराज या वर्कशॉप का नाम दर्ज करें।'
          : 'Please enter your garage or workshop name.');
      return;
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(_cleanPhone)) {
      setState(() => _error = isHi
          ? 'कृपया सही 10 अंकों का मोबाइल नंबर दर्ज करें।'
          : 'Please enter a valid 10-digit Indian mobile number.');
      return;
    }
    final ref = _referralCtrl.text.trim();
    if (ref.isNotEmpty && !MarglyReferralCode.isValid(ref)) {
      setState(() => _error = isHi
          ? 'रेफ़रल कोड "Margly" से शुरू होना चाहिए (उदा. Margly7K4MP9)'
          : 'Referral code must start with "Margly" (e.g. Margly7K4MP9)');
      return;
    }
    if (!widget.isPartner) {
      final ecPhoneRaw = _emergencyPhoneCtrl.text.trim();
      final ecNameRaw = _emergencyNameCtrl.text.trim();
      if (ecPhoneRaw.isNotEmpty || ecNameRaw.isNotEmpty) {
        if (MarglySecurity.normalizeIndianPhone(ecPhoneRaw) == null) {
          setState(() => _error = isHi
              ? 'आपातकालीन संपर्क के लिए सही 10-अंकों का मोबाइल नंबर डालें (या खाली छोड़ दें)।'
              : 'Enter a valid 10-digit emergency contact number (or leave both blank).');
          return;
        }
      }
    }
    if (!_dpdpAccepted) {
      setState(() => _error = isHi
          ? 'कृपया आगे बढ़ने के लिए गोपनीयता व DPDP सहमति स्वीकार करें।'
          : 'Please accept Privacy Policy & DPDP consent to continue.');
      return;
    }
    FocusScope.of(context).unfocus();
    _fillDemoOtp();
    setState(() {
      _error = null;
      _step = 1;
    });
    _startOtpTimer();
  }

  void _verifySignUpOtp(bool isHi) {
    if (_secondsLeft == 0) {
      setState(() => _error = isHi
          ? 'OTP एक्सपायर हो गया है। दोबारा भेजें पर टैप करें।'
          : 'OTP expired. Please tap Resend OTP.');
      return;
    }
    if (_enteredOtp != widget.demoOtp) {
      setState(() => _error = isHi
          ? 'गलत OTP। डेमो के लिए ${widget.demoOtp} डालें।'
          : 'Invalid OTP. Use demo code ${widget.demoOtp}.');
      return;
    }
    HapticFeedback.mediumImpact();
    _otpTimer?.cancel();
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _step = 2;
    });
  }

  Future<void> _submitKyc(bool isHi) async {
    final docNum = _dlOrPanCtrl.text.trim();
    final aadhaarDigits = _aadhaarCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (docNum.length < 5) {
      setState(() => _error = widget.isPartner
          ? (isHi
              ? 'कृपया सही PAN या शॉप/GST नंबर दर्ज करें।'
              : 'Please enter a valid PAN or Shop/GST number.')
          : (isHi
              ? 'कृपया सही ड्राइविंग लाइसेंस (DL) नंबर दर्ज करें।'
              : 'Please enter a valid Driving Licence (DL) number.'));
      return;
    }
    if (aadhaarDigits.length != 12) {
      setState(() => _error = isHi
          ? 'कृपया 12-अंकों का आधार नंबर दर्ज करें (सिर्फ़ आखिरी 4 अंक दिखेंगे)।'
          : 'Please enter a 12-digit Aadhaar number (masked automatically).');
      return;
    }
    if (!_docDlOrPanUploaded ||
        !_selfieUploaded ||
        !_aadhaarFrontUploaded ||
        !_aadhaarBackUploaded ||
        (widget.isPartner && !_workshopPhotoUploaded)) {
      setState(() => _error = widget.isPartner
          ? (isHi
              ? 'कृपया सभी 5 मैकेनिक KYC फ़ोटो (PAN/शॉप, सेल्फ़ी, आधार Front/Back और वर्कशॉप फ़ोटो) अपलोड करें।'
              : 'Please upload all 5 mechanic KYC photos (PAN/Shop, Selfie, Aadhaar Front/Back & Workshop).')
          : (isHi
              ? 'कृपया सभी 4 KYC फ़ोटो (DL, सेल्फ़ी, आधार Front व Back) अपलोड करें।'
              : 'Please upload all 4 KYC photos (DL, Selfie, Aadhaar Front & Back).'));
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _verifyingKyc = true;
    });
    await Future.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    final last4 = aadhaarDigits.length >= 4
        ? aadhaarDigits.substring(aadhaarDigits.length - 4)
        : null;
    (widget.isPartner
            ? MarglyKycStore.partnerShared
            : MarglyKycStore.driverShared)
        .markPendingAfterSignUp(aadhaarLast4: last4);
    setState(() {
      _verifyingKyc = false;
      _step = 3;
    });
    _confettiCtrl.forward(from: 0);
  }

  EmergencyContact? _buildEmergencyContact() {
    if (widget.isPartner) return null;
    final normPhone =
        MarglySecurity.normalizeIndianPhone(_emergencyPhoneCtrl.text.trim());
    if (normPhone == null) return null;
    final cleanName = MarglySecurity.sanitizeText(
      _emergencyNameCtrl.text,
      maxLength: 50,
    );
    return EmergencyContact(
      id: 'ec-signup-${DateTime.now().millisecondsSinceEpoch}',
      name: cleanName.isEmpty ? 'Emergency Contact' : cleanName,
      phone: normPhone,
      relation: EmergencyRelation.family,
    );
  }

  void _finish({required bool openHomeDirectly}) {
    final cleanName = MarglySecurity.sanitizeText(_nameCtrl.text, maxLength: 60);
    final ref = _referralCtrl.text.trim();
    widget.onComplete(
      MarglySignUpResult(
        name: cleanName.isEmpty ? 'Margly User' : cleanName,
        phone: '+91$_cleanPhone',
        role: widget.isPartner ? UserRole.mechanic : _driverRole,
        shopName: widget.isPartner ? _shopCtrl.text.trim() : null,
        maskedAadhaar: MarglySecurity.maskAadhaar(_aadhaarCtrl.text),
        referralCode: _generatedReferralCode,
        appliedReferralCode: ref.isNotEmpty ? ref : null,
        emergencyContact: _buildEmergencyContact(),
        openHomeDirectly: openHomeDirectly,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final stepTitles = isHi
        ? const ['जानकारी', 'OTP', 'KYC', 'स्वागत']
        : const ['Details', 'OTP', 'KYC', 'Welcome'];

    return Scaffold(
      backgroundColor: _heroBg,
      body: Stack(
        children: [
          Column(
            children: [
              // Clean Top Header
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 18, 18),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (_step < 3)
                                IconButton(
                                  tooltip: isHi ? 'वापस' : 'Back',
                                  onPressed: () {
                                    if (_step == 0) {
                                      Navigator.of(context).pop();
                                    } else {
                                      _otpTimer?.cancel();
                                      setState(() {
                                        _error = null;
                                        _step -= 1;
                                      });
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.arrow_back_rounded,
                                    color: Colors.white,
                                  ),
                                )
                              else
                                const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  widget.isPartner
                                      ? (isHi
                                          ? 'पार्टनर रजिस्ट्रेशन व KYC'
                                          : 'Partner Sign Up & KYC')
                                      : (isHi
                                          ? 'नया अकाउंट और KYC'
                                          : 'Create Account & KYC'),
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              LanguageTogglePill(
                                current: widget.language,
                                onToggle: widget.onToggleLanguage,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // Refined 4-Step Progress Bar
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              children: List.generate(4, (i) {
                                final done = i < _step;
                                final current = i == _step;
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(right: i < 3 ? 6 : 0),
                                    child: Column(
                                      children: [
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 280),
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: done || current
                                                ? (i == 3
                                                    ? MarglyColors.emerald
                                                    : MarglyColors.highwayOrange)
                                                : Colors.white.withValues(alpha: 0.22),
                                            borderRadius: BorderRadius.circular(999),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${i + 1}. ${stepTitles[i]}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10.6,
                                            fontWeight: current || done
                                                ? FontWeight.w800
                                                : FontWeight.w500,
                                            color: current || done
                                                ? Colors.white
                                                : Colors.white.withValues(alpha: 0.58),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Crisp Elevated White Sheet
              Expanded(
                child: Material(
                  color: Colors.white,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                  clipBehavior: Clip.antiAlias,
                  child: SizedBox(
                    width: double.infinity,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 24, 22, 30),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOutCubic,
                            child: switch (_step) {
                              0 => _buildDetailsStep(isHi),
                              1 => _buildOtpStep(isHi),
                              2 => _buildKycStep(isHi),
                              _ => _buildWelcomeStep(isHi),
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Refined Confetti Overlay (only plays on Welcome Step 4!)
          if (_step == 3)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _confettiCtrl,
                  builder: (_, _) => CustomPaint(
                    painter: _ConfettiPainter(
                      progress: _confettiCtrl.value,
                      pieces: _confettiPieces,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailsStep(bool isHi) {
    return Column(
      key: const ValueKey('signup_details'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isHi ? 'अपनी बुनियादी जानकारी दर्ज करें' : 'Let\'s set up your account',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: MarglyColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          isHi
              ? 'खाता बनाकर तुरंत 2 मिनट में KYC सत्यापन पूरा करें।'
              : 'Create your account and complete quick KYC in 2 minutes.',
          style: const TextStyle(
            fontSize: 13.2,
            color: MarglyColors.textSecondary,
          ),
        ),
        const SizedBox(height: 18),

        if (!widget.isPartner) ...[
          _InputLabel(isHi ? 'आपकी भूमिका चुनें' : 'Account type'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _RolePill(
                  icon: Icons.local_shipping_outlined,
                  label: isHi ? 'ड्राइवर' : 'Driver',
                  selected: _driverRole == UserRole.driver,
                  accent: _accent,
                  onTap: () => setState(() => _driverRole = UserRole.driver),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RolePill(
                  icon: Icons.business_center_outlined,
                  label: isHi ? 'फ़्लीट मालिक' : 'Fleet Owner',
                  selected: _driverRole == UserRole.fleetOwner,
                  accent: _accent,
                  onTap: () => setState(() => _driverRole = UserRole.fleetOwner),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],

        _InputLabel(isHi ? 'पूरा नाम' : 'Full name'),
        const SizedBox(height: 6),
        TextField(
          controller: _nameCtrl,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() => _error = null),
          decoration: _fieldDecoration(
            hint: isHi ? 'उदा. रमेश यादव' : 'e.g. Ramesh Yadav',
            icon: Icons.person_outline_rounded,
          ),
        ),
        const SizedBox(height: 14),

        if (widget.isPartner) ...[
          _InputLabel(isHi ? 'गैराज / वर्कशॉप का नाम' : 'Garage / workshop name'),
          const SizedBox(height: 6),
          TextField(
            controller: _shopCtrl,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() => _error = null),
            decoration: _fieldDecoration(
              hint: isHi ? 'उदा. शर्मा हाइवे ट्रक केयर' : 'e.g. Sharma Highway Truck Care',
              icon: Icons.storefront_outlined,
            ),
          ),
          const SizedBox(height: 14),
          _InputLabel(isHi ? 'मुख्य हाइवे क्षेत्र' : 'Primary highway corridor'),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _corridor,
            isExpanded: true,
            decoration: _fieldDecoration(
              hint: isHi ? 'हाइवे चुनें' : 'Select corridor',
              icon: Icons.alt_route_rounded,
            ),
            items: const [
              DropdownMenuItem(value: 'NH-48 (Delhi - Jaipur)', child: Text('NH-48 (Delhi - Jaipur)')),
              DropdownMenuItem(value: 'NH-44 (Delhi - Agra)', child: Text('NH-44 (Delhi - Agra)')),
              DropdownMenuItem(value: 'NH-48 (Mumbai - Surat)', child: Text('NH-48 (Mumbai - Surat)')),
              DropdownMenuItem(value: 'Other Highway / City', child: Text('Other Highway / City')),
            ],
            onChanged: (v) => setState(() => _corridor = v ?? _corridor),
          ),
          const SizedBox(height: 14),
          _InputLabel(isHi ? 'गैराज का पता / हाईवे KM (वैकल्पिक)' : 'Workshop address / Highway KM (optional)'),
          const SizedBox(height: 6),
          TextField(
            controller: _workshopAddressCtrl,
            textCapitalization: TextCapitalization.sentences,
            decoration: _fieldDecoration(
              hint: isHi ? 'उदा. नीमराना फ़्लाईओवर के पास, KM 122' : 'e.g. Near Neemrana Flyover, KM 122',
              icon: Icons.location_on_outlined,
            ),
          ),
          const SizedBox(height: 14),
          _InputLabel(isHi ? 'काम का अनुभव' : 'Experience'),
          const SizedBox(height: 8),
          Row(
            children: [
              ('1–3 yrs', isHi ? '1–3 वर्ष' : '1–3 yrs'),
              ('3–7 yrs', isHi ? '3–7 वर्ष' : '3–7 yrs'),
              ('7+ yrs', isHi ? '7+ वर्ष' : '7+ yrs'),
            ].map((item) {
              final selected = _experience == item.$1;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: item.$1 == '7+ yrs' ? 0 : 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _experience = item.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? _accent.withValues(alpha: 0.1)
                            : const Color(0xFFF4F6F9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? _accent : Colors.transparent,
                          width: 1.4,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          item.$2,
                          style: TextStyle(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w800,
                            color: selected ? _accent : MarglyColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          _InputLabel(isHi ? 'आप कौन-से काम करते हैं?' : 'Services offered'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: IssueCategory.values.map((cat) {
              final sel = _services.contains(cat);
              return FilterChip(
                label: Text(
                  cat.label(isHi),
                  style: TextStyle(
                    fontSize: 11.8,
                    fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                selected: sel,
                onSelected: (v) {
                  setState(() {
                    if (v) {
                      _services.add(cat);
                    } else if (_services.length > 1) {
                      _services.remove(cat);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
        ],

        _InputLabel(isHi ? 'मोबाइल नंबर (10 अंक)' : 'Mobile number (10 digits)'),
        const SizedBox(height: 6),
        TextField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: MarglyColors.textPrimary,
          ),
          onChanged: (_) => setState(() => _error = null),
          decoration: _fieldDecoration(
            hint: isHi ? 'उदा. 9876543210' : 'e.g. 9876543210',
            icon: Icons.phone_outlined,
            prefixText: '+91 ',
          ).copyWith(
            counterText: '',
            prefixStyle: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: MarglyColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        PhoneDigitDashCounter(
          digitCount: _cleanPhone.length,
          activeColor: _accent,
          isValidComplete: RegExp(r'^[6-9]\d{9}$').hasMatch(_cleanPhone),
        ),
        const SizedBox(height: 14),

        _InputLabel(
          isHi
              ? 'रेफ़रल कोड (वैकल्पिक — Margly से शुरू)'
              : 'Referral code (optional — starts with Margly)',
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _referralCtrl,
          onChanged: (_) => setState(() => _error = null),
          decoration: _fieldDecoration(
            hint: isHi ? 'उदा. Margly7K4MP9' : 'e.g. Margly7K4MP9',
            icon: Icons.card_giftcard_outlined,
          ),
        ),

        if (!widget.isPartner) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: MarglyColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.contact_phone_outlined,
                      size: 17,
                      color: MarglyColors.royalBlue,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        isHi
                            ? 'आपातकालीन संपर्क (वैकल्पिक)'
                            : 'Emergency contact (optional)',
                        style: const TextStyle(
                          fontSize: 12.6,
                          fontWeight: FontWeight.w800,
                          color: MarglyColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  isHi
                      ? 'Panic SOS के समय परिवार या मालिक को तुरंत अलर्ट मिलेगा।'
                      : 'Notified quickly during Panic SOS or night breakdowns.',
                  style: const TextStyle(
                    fontSize: 11.2,
                    color: MarglyColors.textMuted,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _emergencyNameCtrl,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: _fieldDecoration(
                    hint: isHi
                        ? 'उदा. सुनीता देवी / ट्रक मालिक'
                        : 'e.g. Family member / Fleet owner',
                    icon: Icons.person_outline_rounded,
                  ).copyWith(fillColor: Colors.white),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _emergencyPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: MarglyColors.textPrimary,
                  ),
                  onChanged: (_) => setState(() => _error = null),
                  decoration: _fieldDecoration(
                    hint: isHi ? 'उदा. 9876543210' : 'e.g. 9876543210',
                    icon: Icons.phone_outlined,
                    prefixText: '+91 ',
                  ).copyWith(
                    fillColor: Colors.white,
                    counterText: '',
                    prefixStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: MarglyColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                PhoneDigitDashCounter(
                  digitCount: _emergencyPhoneCtrl.text
                      .replaceAll(RegExp(r'\D'), '')
                      .length,
                  activeColor: _accent,
                  isValidComplete: RegExp(r'^[6-9]\d{9}$').hasMatch(
                    _emergencyPhoneCtrl.text.replaceAll(RegExp(r'\D'), ''),
                  ),
                ),
              ],
            ),
          ),
        ],

        if (_error != null) ...[
          const SizedBox(height: 12),
          _InlineError(_error!),
        ],

        const SizedBox(height: 14),
        DpdpLoginConsentRow(
          language: widget.language,
          accepted: _dpdpAccepted,
          onChanged: (v) => setState(() => _dpdpAccepted = v),
        ),
        const SizedBox(height: 16),

        _WizardPrimaryButton(
          label: isHi ? 'OTP भेजें और आगे बढ़ें' : 'Send OTP & continue',
          icon: Icons.arrow_forward_rounded,
          color: _accent,
          onPressed: () => _submitDetails(isHi),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              isHi ? 'पहले से खाता है? लॉगिन करें' : 'Already have an account? Sign in',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: _accent,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep(bool isHi) {
    final expired = _secondsLeft == 0;
    final complete = _enteredOtp.length == _otpLength;
    return Column(
      key: const ValueKey('signup_otp'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isHi ? 'मोबाइल नंबर सत्यापित करें' : 'Verify your mobile number',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: MarglyColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isHi
              ? '+91 $_cleanPhone पर भेजा गया 6-अंकों का OTP डालें (डेमो: ${widget.demoOtp})।'
              : 'Enter the 6-digit code sent to +91 $_cleanPhone (Demo: ${widget.demoOtp}).',
          style: const TextStyle(
            fontSize: 13.2,
            color: MarglyColors.textSecondary,
          ),
        ),
        const SizedBox(height: 22),

        // Clean 6-box OTP Row
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 8.0;
            final boxW = (constraints.maxWidth - gap * (_otpLength - 1)) / _otpLength;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_otpLength, (idx) {
                final filled = _otpCtrls[idx].text.isNotEmpty;
                return SizedBox(
                  width: boxW,
                  height: 56,
                  child: TextField(
                    key: ValueKey('signup_otp_box_$idx'),
                    controller: _otpCtrls[idx],
                    focusNode: _otpNodes[idx],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    autofillHints: idx == 0 ? const [AutofillHints.oneTimeCode] : null,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: complete && !expired
                          ? MarglyColors.emeraldDark
                          : MarglyColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                      filled: true,
                      fillColor: complete && !expired
                          ? MarglyColors.emeraldTint
                          : (filled ? const Color(0xFFF0F4FF) : const Color(0xFFF4F6F9)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: complete && !expired
                              ? MarglyColors.emerald
                              : MarglyColors.border,
                          width: complete && !expired ? 1.8 : 1.0,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: complete && !expired
                              ? MarglyColors.emerald
                              : MarglyColors.border,
                          width: complete && !expired ? 1.8 : 1.0,
                        ),
                      ),
                    ),
                    onChanged: (v) {
                      if (v.isNotEmpty && idx < _otpLength - 1) {
                        _otpNodes[idx + 1].requestFocus();
                      } else if (v.isEmpty && idx > 0) {
                        _otpNodes[idx - 1].requestFocus();
                      }
                      setState(() => _error = null);
                    },
                  ),
                );
              }),
            );
          },
        ),
        const SizedBox(height: 14),

        Row(
          children: [
            Icon(
              expired ? Icons.timer_off_outlined : Icons.timer_outlined,
              size: 16,
              color: expired ? MarglyColors.danger : MarglyColors.textMuted,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                expired
                    ? (isHi ? 'OTP एक्सपायर हो गया' : 'OTP expired')
                    : (isHi
                        ? 'समय शेष: 0:${_secondsLeft.toString().padLeft(2, '0')}'
                        : 'Expires in 0:${_secondsLeft.toString().padLeft(2, '0')}'),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: expired ? MarglyColors.danger : MarglyColors.textSecondary,
                ),
              ),
            ),
            MarglyPressScale(
              enabled: expired,
              pressedScale: 0.92,
              child: TextButton.icon(
                onPressed: expired
                    ? () {
                        HapticFeedback.mediumImpact();
                        _fillDemoOtp();
                        _resentFeedbackTimer?.cancel();
                        setState(() {
                          _error = null;
                          _resentFeedback = true;
                        });
                        _startOtpTimer();
                        _resentFeedbackTimer = Timer(const Duration(milliseconds: 2400), () {
                          if (mounted) setState(() => _resentFeedback = false);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            duration: const Duration(seconds: 2),
                            content: Text(
                              isHi
                                  ? 'नया OTP +91 $_cleanPhone पर भेजा गया!'
                                  : 'New OTP sent to +91 $_cleanPhone!',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    : null,
                style: TextButton.styleFrom(
                  backgroundColor: _resentFeedback
                      ? MarglyColors.emeraldTint
                      : (expired ? MarglyColors.orangeTint : Colors.transparent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                icon: Icon(
                  _resentFeedback ? Icons.check_circle_rounded : Icons.refresh_rounded,
                  size: 16,
                  color: _resentFeedback
                      ? MarglyColors.emeraldDark
                      : (expired ? MarglyColors.highwayOrange : const Color(0xFF94A3B8)),
                ),
                label: Text(
                  _resentFeedback
                      ? (isHi ? 'OTP भेजा गया ✓' : 'OTP sent ✓')
                      : (isHi ? 'दोबारा भेजें' : 'Resend OTP'),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: _resentFeedback
                        ? MarglyColors.emeraldDark
                        : (expired ? MarglyColors.highwayOrange : const Color(0xFF94A3B8)),
                  ),
                ),
              ),
            ),
          ],
        ),

        if (_error != null) ...[
          const SizedBox(height: 8),
          _InlineError(_error!),
        ],

        const SizedBox(height: 18),
        _WizardPrimaryButton(
          label: isHi ? 'वेरिफ़ाई करें और KYC पर जाएँ' : 'Verify & proceed to KYC',
          icon: Icons.verified_user_rounded,
          color: complete && !expired ? MarglyColors.emeraldDark : _accent,
          onPressed: () => _verifySignUpOtp(isHi),
        ),
      ],
    );
  }

  Widget _buildKycStep(bool isHi) {
    return Column(
      key: const ValueKey('signup_kyc'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: MarglyColors.emeraldTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.verified_user_rounded,
                color: MarglyColors.emeraldDark,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isHi ? 'KYC सत्यापन' : 'KYC Verification',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: MarglyColors.textPrimary,
                    ),
                  ),
                  Text(
                    isHi
                        ? 'सुरक्षित और भरोसेमंद नेटवर्क के लिए आवश्यक'
                        : 'Required for a trusted, verified highway network',
                    style: const TextStyle(
                      fontSize: 12.2,
                      color: MarglyColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // DPDP Encryption Assurance
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: MarglyColors.emerald.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              const Icon(Icons.lock_outline_rounded, size: 16, color: MarglyColors.emeraldDark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isHi
                      ? 'DPDP सुरक्षित: आधार नंबर मास्क करके रखा जाता है (XXXX-XXXX-1234)।'
                      : 'DPDP safe: Aadhaar is stored masked (XXXX-XXXX-1234).',
                  style: const TextStyle(
                    fontSize: 11.8,
                    fontWeight: FontWeight.w600,
                    color: MarglyColors.emeraldDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        _InputLabel(
          widget.isPartner
              ? (isHi ? 'PAN या शॉप / GST नंबर' : 'PAN or Shop / GST number')
              : (isHi ? 'ड्राइविंग लाइसेंस (DL) नंबर' : 'Driving Licence (DL) number'),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _dlOrPanCtrl,
          textCapitalization: TextCapitalization.characters,
          onChanged: (_) => setState(() => _error = null),
          decoration: _fieldDecoration(
            hint: widget.isPartner
                ? (isHi ? 'उदा. ABCDE1234F' : 'e.g. ABCDE1234F')
                : (isHi ? 'उदा. HR5520220012345' : 'e.g. HR5520220012345'),
            icon: Icons.badge_outlined,
          ),
        ),
        const SizedBox(height: 14),

        _InputLabel(isHi ? 'आधार नंबर (12 अंक)' : 'Aadhaar number (12 digits)'),
        const SizedBox(height: 6),
        TextField(
          controller: _aadhaarCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: [const _AadhaarInputFormatter()],
          style: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
          onChanged: (_) => setState(() => _error = null),
          decoration: _fieldDecoration(
            hint: '1234  5678  9012',
            icon: Icons.credit_card_outlined,
          ),
        ),
        const SizedBox(height: 16),

        _InputLabel(
          widget.isPartner
              ? (isHi
                  ? 'सभी 5 मैकेनिक KYC फ़ोटो अपलोड करें (डेमो हेतु टैप करें)'
                  : 'Upload all 5 mechanic KYC photos (tap to attach)')
              : (isHi
                  ? 'सभी 4 KYC फ़ोटो अपलोड करें (डेमो हेतु टैप करें)'
                  : 'Upload all 4 KYC photos (tap to attach)'),
        ),
        const SizedBox(height: 8),

        _KycUploadTile(
          icon: Icons.badge_outlined,
          title: widget.isPartner
              ? (isHi ? 'PAN / शॉप प्रमाण फ़ोटो' : 'PAN / Shop proof photo')
              : (isHi ? 'ड्राइविंग लाइसेंस फ़ोटो (Front)' : 'Driving Licence photo (Front)'),
          subtitle: _docDlOrPanUploaded
              ? (isHi ? 'दस्तावेज़ संलग्न हो गया ✓' : 'Document attached ✓')
              : (isHi ? 'साफ़ फ़ोटो अपलोड करें' : 'Tap to upload clear photo'),
          uploaded: _docDlOrPanUploaded,
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() {
              _docDlOrPanUploaded = true;
              _error = null;
            });
          },
        ),
        const SizedBox(height: 10),
        _KycUploadTile(
          icon: Icons.camera_front_outlined,
          title: widget.isPartner
              ? (isHi ? 'लाइव सेल्फ़ी सत्यापन' : 'Live selfie verification')
              : (isHi ? 'लाइव सेल्फ़ी सत्यापन' : 'Live selfie verification'),
          subtitle: _selfieUploaded
              ? (isHi ? 'सेल्फ़ी सत्यापित (डेमो) ✓' : 'Selfie verified (demo) ✓')
              : (isHi ? 'चेहरा साफ़ दिखना चाहिए' : 'Ensure clear lighting on face'),
          uploaded: _selfieUploaded,
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() {
              _selfieUploaded = true;
              _error = null;
            });
          },
        ),
        const SizedBox(height: 10),
        _KycUploadTile(
          icon: Icons.credit_card_outlined,
          title: isHi ? 'आधार कार्ड फ़ोटो (Front)' : 'Aadhaar Card photo (Front)',
          subtitle: _aadhaarFrontUploaded
              ? (isHi ? 'आधार फ्रंट संलग्न ✓' : 'Aadhaar front attached ✓')
              : (isHi ? 'नाम व फ़ोटो साफ़ दिखना चाहिए' : 'Front side with photo & name'),
          uploaded: _aadhaarFrontUploaded,
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() {
              _aadhaarFrontUploaded = true;
              _error = null;
            });
          },
        ),
        const SizedBox(height: 10),
        _KycUploadTile(
          icon: Icons.qr_code_2_outlined,
          title: isHi ? 'आधार कार्ड फ़ोटो (Back)' : 'Aadhaar Card photo (Back)',
          subtitle: _aadhaarBackUploaded
              ? (isHi ? 'आधार बैक संलग्न ✓' : 'Aadhaar back attached ✓')
              : (isHi ? 'पता व QR कोड साफ़ दिखना चाहिए' : 'Back side with address & QR'),
          uploaded: _aadhaarBackUploaded,
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() {
              _aadhaarBackUploaded = true;
              _error = null;
            });
          },
        ),
        if (widget.isPartner) ...[
          const SizedBox(height: 10),
          _KycUploadTile(
            icon: Icons.storefront_outlined,
            title: isHi ? 'वर्कशॉप / गैराज फ़्रंट फ़ोटो' : 'Workshop / Garage front photo',
            subtitle: _workshopPhotoUploaded
                ? (isHi ? 'वर्कशॉप फ़ोटो संलग्न ✓' : 'Workshop photo attached ✓')
                : (isHi ? 'दुकान का नाम व बाहर का दृश्य साफ़ दिखे' : 'Clear front view showing shop board'),
            uploaded: _workshopPhotoUploaded,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() {
                _workshopPhotoUploaded = true;
                _error = null;
              });
            },
          ),
        ],

        if (_error != null) ...[
          const SizedBox(height: 12),
          _InlineError(_error!),
        ],

        const SizedBox(height: 20),
        _WizardPrimaryButton(
          label: _verifyingKyc
              ? (isHi ? 'KYC सत्यापित हो रहा है...' : 'Verifying KYC...')
              : (isHi ? 'KYC पूरा करें और अकाउंट बनाएँ' : 'Complete KYC & create account'),
          icon: _verifyingKyc ? Icons.hourglass_top_rounded : Icons.check_circle_outline_rounded,
          color: MarglyColors.emeraldDark,
          onPressed: _verifyingKyc ? null : () => _submitKyc(isHi),
        ),
      ],
    );
  }

  Widget _buildWelcomeStep(bool isHi) {
    final name = MarglySecurity.sanitizeText(_nameCtrl.text, maxLength: 60);
    final code = _generatedReferralCode;
    final maskedAadhaar = MarglySecurity.maskAadhaar(_aadhaarCtrl.text);

    return Column(
      key: const ValueKey('signup_welcome'),
      children: [
        const SizedBox(height: 4),
        // Elegant Verified Emblem
        Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: MarglyColors.emeraldTint,
            border: Border.all(color: MarglyColors.emerald, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: MarglyColors.emerald.withValues(alpha: 0.22),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.verified_rounded,
            size: 42,
            color: MarglyColors.emeraldDark,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          isHi
              ? 'स्वागत है, ${name.isEmpty ? "साथी" : name}!'
              : 'Welcome to Margly, ${name.isEmpty ? "Partner" : name}!',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: MarglyColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isHi
              ? 'आपका अकाउंट और KYC सत्यापन सफलतापूर्वक पूरा हो गया है।'
              : 'Your account and KYC verification are complete.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13.5,
            color: MarglyColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),

        // Clean Account Summary Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: MarglyColors.border),
          ),
          child: Column(
            children: [
              _SummaryRow(
                label: isHi ? 'खाता प्रकार' : 'Account type',
                value: widget.isPartner
                    ? (isHi ? 'मैकेनिक पार्टनर' : 'Mechanic Partner')
                    : (_driverRole == UserRole.fleetOwner
                        ? (isHi ? 'फ़्लीट मालिक' : 'Fleet Owner')
                        : (isHi ? 'ड्राइवर' : 'Driver')),
              ),
              const Divider(height: 16, color: Color(0xFFE2E8F0)),
              _SummaryRow(
                label: isHi ? 'मोबाइल नंबर' : 'Mobile',
                value: MarglySecurity.maskPhone('+91$_cleanPhone'),
              ),
              const Divider(height: 16, color: Color(0xFFE2E8F0)),
              _SummaryRow(
                label: isHi ? 'KYC स्थिति' : 'KYC status',
                value: isHi ? 'वेरिफ़ाइड ✓' : 'Verified ✓',
                valueColor: MarglyColors.emeraldDark,
              ),
              const Divider(height: 16, color: Color(0xFFE2E8F0)),
              _SummaryRow(
                label: isHi ? 'आधार (सुरक्षित)' : 'Aadhaar (masked)',
                value: maskedAadhaar,
              ),
              if (!widget.isPartner && _buildEmergencyContact() != null) ...[
                const Divider(height: 16, color: Color(0xFFE2E8F0)),
                _SummaryRow(
                  label: isHi ? 'आपातकालीन संपर्क' : 'Emergency contact',
                  value: MarglySecurity.maskPhone(_buildEmergencyContact()!.phone),
                ),
              ],
              if (widget.isPartner) ...[
                const Divider(height: 16, color: Color(0xFFE2E8F0)),
                _SummaryRow(
                  label: isHi ? 'अनुभव और सेवाएँ' : 'Experience & skills',
                  value: '$_experience · ${_services.length} ${isHi ? "सेवाएँ" : "services"}',
                ),
              ],
              const Divider(height: 16, color: Color(0xFFE2E8F0)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isHi ? 'आपका रेफ़रल कोड' : 'Your referral code',
                    style: const TextStyle(
                      fontSize: 12.6,
                      color: MarglyColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: code));
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isHi ? 'कोड $code कॉपी हो गया!' : 'Copied $code!',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          code,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: _accent,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Icon(Icons.copy_rounded, size: 15, color: _accent),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        _WizardPrimaryButton(
          label: isHi ? 'अब लॉगिन करें' : 'Go to sign in',
          icon: Icons.login_rounded,
          color: _accent,
          onPressed: () => _finish(openHomeDirectly: false),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => _finish(openHomeDirectly: true),
          child: Text(
            isHi ? 'सीधे ऐप शुरू करें →' : 'Enter app directly →',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: MarglyColors.emeraldDark,
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    String? prefixText,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF9CA3AF),
        fontSize: 13.6,
        fontWeight: FontWeight.w400,
      ),
      prefixText: prefixText,
      prefixIcon: Icon(icon, size: 20, color: MarglyColors.textSecondary),
      filled: true,
      fillColor: const Color(0xFFF4F6F9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _accent, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }
}

class _InputLabel extends StatelessWidget {
  final String text;
  const _InputLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12.2,
        fontWeight: FontWeight.w700,
        color: MarglyColors.textSecondary,
      ),
    );
  }
}

class _RolePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _RolePill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MarglyPressScale(
      pressedScale: 0.96,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? accent.withValues(alpha: 0.08) : const Color(0xFFF4F6F9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? accent : Colors.transparent,
              width: 1.6,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: selected ? accent : MarglyColors.textMuted),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.2,
                    fontWeight: FontWeight.w800,
                    color: selected ? accent : MarglyColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KycUploadTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool uploaded;
  final VoidCallback onTap;

  const _KycUploadTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.uploaded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MarglyPressScale(
      pressedScale: 0.98,
      child: Material(
        color: uploaded ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: uploaded ? MarglyColors.emerald : MarglyColors.border,
                width: uploaded ? 1.4 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: uploaded
                        ? MarglyColors.emerald.withValues(alpha: 0.16)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    uploaded ? Icons.check_rounded : icon,
                    color: uploaded ? MarglyColors.emeraldDark : MarglyColors.royalBlue,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: MarglyColors.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11.6,
                          fontWeight: FontWeight.w600,
                          color: uploaded
                              ? MarglyColors.emeraldDark
                              : MarglyColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  uploaded ? Icons.verified_rounded : Icons.upload_rounded,
                  size: 20,
                  color: uploaded ? MarglyColors.emeraldDark : MarglyColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.6,
            color: MarglyColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.2,
            fontWeight: FontWeight.w800,
            color: valueColor ?? MarglyColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _InlineError extends StatelessWidget {
  final String text;
  const _InlineError(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: MarglyColors.dangerTint,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MarglyColors.danger.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, size: 16, color: MarglyColors.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w600,
                color: MarglyColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WizardPrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  const _WizardPrimaryButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return MarglyPressScale(
      enabled: onPressed != null,
      pressedScale: 0.965,
      strongHaptic: true,
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            disabledBackgroundColor: color.withValues(alpha: 0.65),
            disabledForegroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(icon, size: 19),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfettiPiece {
  final double x;
  final double startY;
  final double speed;
  final double swayAmp;
  final double swayFreq;
  final double phase;
  final double width;
  final double height;
  final double rotationSpeed;
  final Color color;
  final bool isCircle;

  const _ConfettiPiece({
    required this.x,
    required this.startY,
    required this.speed,
    required this.swayAmp,
    required this.swayFreq,
    required this.phase,
    required this.width,
    required this.height,
    required this.rotationSpeed,
    required this.color,
    required this.isCircle,
  });
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  final List<_ConfettiPiece> pieces;

  const _ConfettiPainter({required this.progress, required this.pieces});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final fade = progress > 0.72 ? (1.0 - (progress - 0.72) / 0.28).clamp(0.0, 1.0) : 1.0;

    for (final p in pieces) {
      final yNorm = p.startY + progress * p.speed * 1.45;
      if (yNorm < -0.08 || yNorm > 1.08) continue;
      final xNorm = p.x + math.sin(progress * math.pi * p.swayFreq + p.phase) * p.swayAmp;
      final paint = Paint()..color = p.color.withValues(alpha: fade * 0.92);

      canvas.save();
      canvas.translate(xNorm * size.width, yNorm * size.height);
      canvas.rotate(progress * p.rotationSpeed + p.phase);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.height * 0.7, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.width, height: p.height),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Formats Aadhaar digits into three visual groups of 4 (`1234  5678  9012`)
/// without counting spaces as digits, and hard-caps input at exactly 12 digits.
class _AadhaarInputFormatter extends TextInputFormatter {
  const _AadhaarInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    final clamped =
        digitsOnly.length > 12 ? digitsOnly.substring(0, 12) : digitsOnly;

    final buf = StringBuffer();
    for (var i = 0; i < clamped.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buf.write('  ');
      }
      buf.write(clamped[i]);
    }
    final formatted = buf.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
