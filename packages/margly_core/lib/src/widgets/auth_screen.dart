import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/margly_strings.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';
import 'legal_dpdp_screens.dart';
import 'signup_kyc_screen.dart';

/// Production-grade two-step Mobile + 6-digit OTP authentication screen shared by
/// Margly Driver and Margly Partner apps.
///
/// Highlights:
/// - 6 distinct OTP boxes with OS SMS auto-detect (`AutofillHints.oneTimeCode`)
/// - Auto-filled demo OTP (`123456`) with visual SMS auto-detect indicator
/// - Live countdown expiry timer & progress bar directly underneath the boxes
/// - Clear OTP expired state with one-tap Resend OTP reset
/// - Immediate green completion state as soon as all 6 digits are entered
/// - Smooth merge-into-circle checkmark animation when verification succeeds
class MarglyAuthScreen extends StatefulWidget {
  final AppLanguage language;
  final VoidCallback onToggleLanguage;
  final void Function(String phone, String? shopName) onAuthenticated;
  final ValueChanged<MarglySignUpResult>? onAccountCreated;
  final Future<String?> Function(String normalizedPhone)? onSendOtp;
  final Future<String?> Function(String normalizedPhone, String otp)? onVerifyOtp;
  final bool isPartner;
  final String defaultPhone;
  final String? defaultShopName;
  final VoidCallback? onSupportTap;
  final String demoOtp;
  final int otpValiditySeconds;

  const MarglyAuthScreen({
    super.key,
    required this.language,
    required this.onToggleLanguage,
    required this.onAuthenticated,
    this.onAccountCreated,
    this.onSendOtp,
    this.onVerifyOtp,
    this.isPartner = false,
    this.defaultPhone = '',
    this.defaultShopName,
    this.onSupportTap,
    this.demoOtp = '123456',
    this.otpValiditySeconds = 30,
  });

  @override
  State<MarglyAuthScreen> createState() => _MarglyAuthScreenState();
}

class _MarglyAuthScreenState extends State<MarglyAuthScreen>
    with TickerProviderStateMixin {
  static const int _otpLength = 6;

  late final TextEditingController _phoneCtrl;
  late final TextEditingController _shopCtrl;
  late final List<TextEditingController> _otpCtrls;
  late final List<FocusNode> _otpNodes;

  late final AnimationController _mergeCtrl;
  late final AnimationController _shakeCtrl;

  bool _otpStep = false;
  bool _dpdpAccepted = true;
  bool _autoFilledDemo = false;
  bool _isVerified = false;
  bool _isSubmitting = false;
  bool _authDispatched = false;
  bool _resentFeedback = false;
  String? _error;
  Timer? _expiryTimer;
  Timer? _resentTimer;
  int _secondsLeft = 0;

  Color get _heroBg =>
      widget.isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue;
  Color get _accent =>
      widget.isPartner ? MarglyColors.emeraldDark : MarglyColors.royalBlue;

  @override
  void initState() {
    super.initState();
    _phoneCtrl = TextEditingController(text: widget.defaultPhone);
    _shopCtrl = TextEditingController(text: widget.defaultShopName ?? '');
    _otpCtrls = List.generate(_otpLength, (_) => TextEditingController());
    _otpNodes = List.generate(_otpLength, (_) => FocusNode());

    _mergeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _completeAuth();
        }
      });

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    _resentTimer?.cancel();
    _mergeCtrl.dispose();
    _shakeCtrl.dispose();
    _phoneCtrl.dispose();
    _shopCtrl.dispose();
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
  bool get _isOtpExpired => _otpStep && !_isVerified && _secondsLeft == 0;
  bool get _isOtpComplete => _enteredOtp.length == _otpLength;
  bool get _isOtpGreen =>
      _isVerified || (_isOtpComplete && !_isOtpExpired && _error == null);

  String _formatDisplayPhone(String digits) {
    if (digits.length != 10) return '+91 $digits';
    return '+91 ${digits.substring(0, 5)} ${digits.substring(5)}';
  }

  String _formatTimer(int seconds) {
    final m = seconds ~/ 60;
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _startExpiryTimer() {
    _expiryTimer?.cancel();
    setState(() => _secondsLeft = widget.otpValiditySeconds);
    _expiryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_isVerified) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _fillOtpString(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    for (var i = 0; i < _otpLength; i++) {
      _otpCtrls[i].text = i < digits.length ? digits[i] : '';
    }
  }

  void _triggerShake() {
    _shakeCtrl.forward(from: 0);
  }

  Future<void> _sendOtp() async {
    if (_isSubmitting) return;
    final isHi = widget.language == AppLanguage.hi;
    if (widget.isPartner && _shopCtrl.text.trim().length < 3) {
      setState(() {
        _error = isHi
            ? 'कृपया अपने गैराज या शॉप का नाम दर्ज करें।'
            : 'Please enter your garage or workshop name.';
      });
      return;
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(_cleanPhone)) {
      setState(() {
        _error = isHi
            ? 'कृपया सही 10-अंकों का मोबाइल नंबर दर्ज करें।'
            : 'Please enter a valid 10-digit Indian mobile number.';
      });
      return;
    }

    FocusScope.of(context).unfocus();
    final isLive = widget.onSendOtp != null;
    if (isLive) {
      setState(() {
        _isSubmitting = true;
        _error = null;
      });
      final err = await widget.onSendOtp!('+91$_cleanPhone');
      if (!mounted) return;
      if (err != null) {
        setState(() {
          _isSubmitting = false;
          _error = err;
        });
        return;
      }
      _fillOtpString('');
    } else {
      _fillOtpString(widget.demoOtp);
    }

    _mergeCtrl.reset();
    setState(() {
      _isSubmitting = false;
      _error = null;
      _otpStep = true;
      _isVerified = false;
      _authDispatched = false;
      _autoFilledDemo = !isLive;
    });
    _startExpiryTimer();
  }

  Future<void> _resendOtp() async {
    if (_isVerified || !_isOtpExpired || _isSubmitting) return;
    final isHi = widget.language == AppLanguage.hi;
    HapticFeedback.mediumImpact();
    final isLive = widget.onSendOtp != null;
    if (isLive) {
      setState(() {
        _isSubmitting = true;
        _error = null;
      });
      final err = await widget.onSendOtp!('+91$_cleanPhone');
      if (!mounted) return;
      if (err != null) {
        setState(() {
          _isSubmitting = false;
          _error = err;
        });
        return;
      }
      _fillOtpString('');
    } else {
      _fillOtpString(widget.demoOtp);
    }
    _resentTimer?.cancel();
    setState(() {
      _isSubmitting = false;
      _error = null;
      _autoFilledDemo = !isLive;
      _resentFeedback = true;
    });
    _startExpiryTimer();
    _resentTimer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) setState(() => _resentFeedback = false);
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isHi
              ? 'नया OTP ${_formatDisplayPhone(_cleanPhone)} पर भेजा गया।'
              : 'A new OTP has been sent to ${_formatDisplayPhone(_cleanPhone)}.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _verifyOtp() async {
    if (_isVerified || _isSubmitting) return;
    final s = MarglyStrings(widget.language);
    final isHi = widget.language == AppLanguage.hi;

    if (_isOtpExpired) {
      setState(() {
        _error = isHi
            ? 'OTP एक्सपायर हो गया है। कृपया "दोबारा भेजें" पर टैप करें।'
            : 'This OTP has expired. Please tap "Resend OTP".';
      });
      _triggerShake();
      return;
    }

    if (_enteredOtp.length < _otpLength) {
      setState(() {
        _error = isHi
            ? 'कृपया पूरा 6-अंकों का OTP दर्ज करें।'
            : 'Please enter the complete 6-digit OTP.';
      });
      _triggerShake();
      return;
    }

    if (widget.onVerifyOtp != null) {
      setState(() {
        _isSubmitting = true;
        _error = null;
      });
      final err = await widget.onVerifyOtp!('+91$_cleanPhone', _enteredOtp);
      if (!mounted) return;
      if (err != null) {
        setState(() {
          _isSubmitting = false;
          _error = err;
        });
        _triggerShake();
        return;
      }
    } else if (_enteredOtp != widget.demoOtp) {
      setState(() => _error = s.t('invalid_otp'));
      _triggerShake();
      return;
    }

    FocusScope.of(context).unfocus();
    _expiryTimer?.cancel();
    setState(() {
      _isSubmitting = false;
      _error = null;
      _isVerified = true;
    });
    _mergeCtrl.forward(from: 0);
  }

  void _completeAuth() {
    if (_authDispatched || !mounted) return;
    _authDispatched = true;
    widget.onAuthenticated(
      '+91$_cleanPhone',
      widget.isPartner ? _shopCtrl.text.trim() : null,
    );
  }

  void _openSignUpFlow() {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeCtx) => MarglySignUpKycScreen(
          language: widget.language,
          onToggleLanguage: widget.onToggleLanguage,
          isPartner: widget.isPartner,
          demoOtp: widget.demoOtp,
          otpValiditySeconds: widget.otpValiditySeconds,
          onComplete: (result) {
            Navigator.of(routeCtx).pop();
            final tenDigits = result.phone.replaceAll(RegExp(r'\D'), '');
            if (tenDigits.length >= 10) {
              _phoneCtrl.text = tenDigits.substring(tenDigits.length - 10);
            }
            if (widget.isPartner && result.shopName != null && result.shopName!.isNotEmpty) {
              _shopCtrl.text = result.shopName!;
            }
            setState(() => _error = null);
            widget.onAccountCreated?.call(result);
            if (!result.openHomeDirectly && mounted) {
              final isHi = widget.language == AppLanguage.hi;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isHi
                        ? 'खाता तैयार है! कृपया OTP भेजकर लॉगिन करें।'
                        : 'Account ready! Tap Send OTP to sign in.',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
        ),
      ),
    );
  }

  void _onOtpDigitChanged(int idx, String val) {
    if (_isVerified) return;

    if (val.length >= _otpLength) {
      _fillOtpString(val);
      _otpNodes[_otpLength - 1].requestFocus();
      setState(() {
        _error = null;
        _autoFilledDemo = false;
      });
      return;
    }

    if (val.length > 1) {
      final latest = val[val.length - 1];
      _otpCtrls[idx].text = latest;
      _otpCtrls[idx].selection = const TextSelection.collapsed(offset: 1);
      if (idx < _otpLength - 1) {
        _otpNodes[idx + 1].requestFocus();
      }
      setState(() {
        _error = null;
        _autoFilledDemo = false;
      });
      return;
    }

    if (val.isNotEmpty && idx < _otpLength - 1) {
      _otpNodes[idx + 1].requestFocus();
    } else if (val.isEmpty && idx > 0) {
      _otpNodes[idx - 1].requestFocus();
    }
    setState(() {
      _error = null;
      _autoFilledDemo = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final s = MarglyStrings(widget.language);

    return Scaffold(
      backgroundColor: _heroBg,
      body: Column(
        children: [
          // Top Brand Hero Header
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Image.asset(
                                      'assets/images/margly_logo_horizontal_white.png',
                                      height: widget.isPartner ? 25 : 29,
                                      fit: BoxFit.contain,
                                      semanticLabel: 'Margly',
                                      errorBuilder: (_, _, _) => const Text(
                                        'Margly',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.4,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (widget.isPartner) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: MarglyColors.emerald,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        'PARTNER',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          LanguageTogglePill(
                            current: widget.language,
                            onToggle: widget.onToggleLanguage,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        widget.isPartner
                            ? (isHi ? 'पार्टनर लॉगिन' : 'Partner Sign In')
                            : (isHi ? 'मार्गली में आपका स्वागत है' : 'Welcome to Margly'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.isPartner
                            ? (isHi
                                ? 'वेरिफ़ाइड ट्रक जॉब्स और इंस्टेंट पेआउट।'
                                : 'Verified truck jobs & payouts.')
                            : (isHi
                                ? 'हाईवे पर तेज़ मैकेनिक सहायता।'
                                : 'Fast highway breakdown help.'),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Elevated White Bottom Auth Sheet (Material so ListTile ink splashes render cleanly)
          Expanded(
            child: Material(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                width: double.infinity,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 2-Step Progress Indicator
                          Row(
                            children: [
                              Expanded(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 260),
                                  height: 3.5,
                                  decoration: BoxDecoration(
                                    color: _isVerified ? MarglyColors.emerald : _accent,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 260),
                                  height: 3.5,
                                  decoration: BoxDecoration(
                                    color: _isVerified
                                        ? MarglyColors.emerald
                                        : (_otpStep ? _accent : MarglyColors.border),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _otpStep
                                    ? (isHi ? 'स्टेप 2 / 2' : 'Step 2 of 2')
                                    : (isHi ? 'स्टेप 1 / 2' : 'Step 1 of 2'),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: MarglyColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),

                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, anim) {
                              return FadeTransition(
                                opacity: anim,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.06, 0),
                                    end: Offset.zero,
                                  ).animate(anim),
                                  child: child,
                                ),
                              );
                            },
                            child: _otpStep
                                ? _buildOtpStep(isHi, s)
                                : _buildPhoneStep(isHi, s),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneStep(bool isHi, MarglyStrings s) {
    return Column(
      key: const ValueKey('phone_step'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isPartner
              ? (isHi ? 'मोबाइल नंबर और गैराज विवरण' : 'Garage & mobile details')
              : s.t('login_title'),
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: MarglyColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isHi
              ? 'हम आपके नंबर पर 6-अंकों का वन-टाइम पासवर्ड (OTP) भेजेंगे।'
              : 'We will send a 6-digit one-time password via SMS.',
          style: const TextStyle(
            fontSize: 13.5,
            color: MarglyColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 22),

        if (widget.isPartner) ...[
          Text(
            isHi ? 'गैराज / वर्कशॉप का नाम' : 'Garage / workshop name',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: MarglyColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _shopCtrl,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              hintText: isHi ? 'उदा. शर्मा हाइवे ट्रक केयर' : 'e.g. Sharma Highway Truck Care',
              prefixIcon: const Icon(Icons.storefront_outlined, color: MarglyColors.textSecondary),
              fillColor: MarglyColors.cleanWhite,
            ),
          ),
          const SizedBox(height: 16),
        ],

        Text(
          s.t('phone_hint'),
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: MarglyColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: MarglyColors.cleanWhite,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _error != null ? MarglyColors.danger : MarglyColors.border,
              width: _error != null ? 1.5 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                decoration: const BoxDecoration(
                  border: Border(right: BorderSide(color: MarglyColors.border)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _IndiaFlagChip(),
                    SizedBox(width: 8),
                    Text(
                      '+91',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: MarglyColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: MarglyColors.textPrimary,
                  ),
                  onChanged: (_) => setState(() => _error = null),
                  decoration: InputDecoration(
                    hintText: '98765 43210',
                    hintStyle: const TextStyle(
                      color: MarglyColors.textMuted,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.6,
                    ),
                    counterText: '',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                    suffixIcon: _phoneCtrl.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _phoneCtrl.clear();
                              setState(() => _error = null);
                            },
                            icon: const Icon(Icons.close_rounded, size: 18, color: MarglyColors.textMuted),
                          )
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        PhoneDigitDashCounter(
          digitCount: _cleanPhone.length,
          activeColor: _accent,
          isValidComplete: RegExp(r'^[6-9]\d{9}$').hasMatch(_cleanPhone),
        ),

        if (_error != null) ...[
          const SizedBox(height: 10),
          _ErrorBanner(message: _error!),
        ],

        const SizedBox(height: 14),
        DpdpLoginConsentRow(
          language: widget.language,
          accepted: _dpdpAccepted,
          onChanged: (v) => setState(() => _dpdpAccepted = v),
        ),
        const SizedBox(height: 14),

        _PrimaryActionButton(
          label: s.t('send_otp'),
          icon: Icons.arrow_forward_rounded,
          color: _accent,
          onPressed: !_dpdpAccepted ? null : _sendOtp,
        ),

        const SizedBox(height: 18),
        // Refined divider
        Row(
          children: [
            const Expanded(child: Divider(height: 1, color: MarglyColors.border)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                isHi ? 'या' : 'OR',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: MarglyColors.textMuted,
                ),
              ),
            ),
            const Expanded(child: Divider(height: 1, color: MarglyColors.border)),
          ],
        ),
        const SizedBox(height: 14),

        // Clean Sign Up & KYC Entry Card (utilizes bottom space tastefully)
        MarglyPressScale(
          pressedScale: 0.985,
          child: Material(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _openSignUpFlow,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: MarglyColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: _accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        Icons.person_add_alt_1_rounded,
                        color: _accent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHi ? 'Margly में नए हैं?' : 'New to Margly?',
                            style: const TextStyle(
                              fontSize: 13.8,
                              fontWeight: FontWeight.w800,
                              color: MarglyColors.textPrimary,
                            ),
                          ),
                          Text(
                            isHi
                                ? 'नया अकाउंट बनाएँ और KYC पूरा करें'
                                : 'Create account & complete KYC',
                            style: const TextStyle(
                              fontSize: 11.6,
                              color: MarglyColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _accent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isHi ? 'साइन अप' : 'Sign Up',
                        style: const TextStyle(
                          fontSize: 12.2,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),
        _SecurityFooter(
          demoNote: isHi
              ? 'डेमो लॉगिन: ${widget.defaultPhone} • OTP ${widget.demoOtp}'
              : 'Demo login: ${widget.defaultPhone} • OTP ${widget.demoOtp}',
          onSupportTap: widget.onSupportTap,
          supportLabel: widget.isPartner
              ? (isHi ? 'पार्टनर सहायता' : 'Partner support')
              : 'NHAI 1033',
        ),
      ],
    );
  }

  Widget _buildOtpStep(bool isHi, MarglyStrings s) {
    final expired = _isOtpExpired;
    final greenState = _isOtpGreen;
    final progressFactor = widget.otpValiditySeconds > 0
        ? (_secondsLeft / widget.otpValiditySeconds).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      key: const ValueKey('otp_step'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Edit phone number chip
        InkWell(
          onTap: _isVerified
              ? null
              : () {
                  _expiryTimer?.cancel();
                  setState(() {
                    _otpStep = false;
                    _error = null;
                  });
                },
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: MarglyColors.pearlCanvas,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: MarglyColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_back_rounded, size: 15, color: MarglyColors.textPrimary),
                const SizedBox(width: 6),
                Text(
                  _formatDisplayPhone(_cleanPhone),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: MarglyColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.edit_outlined, size: 13, color: _accent),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        Text(
          isHi ? 'OTP दर्ज करें' : 'Enter verification code',
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: MarglyColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isHi
              ? 'SMS द्वारा भेजा गया 6-अंकों का कोड नीचे दर्ज करें (ऑटो-डिटेक्ट चालू)।'
              : 'Enter the 6-digit SMS code below (auto-detect enabled).',
          style: const TextStyle(
            fontSize: 13.2,
            color: MarglyColors.textSecondary,
          ),
        ),
        const SizedBox(height: 22),

        // 6-Box OTP Input with Shake on Error & Merge-to-Checkmark on Success
        AutofillGroup(
          child: AnimatedBuilder(
            animation: Listenable.merge([_mergeCtrl, _shakeCtrl]),
            builder: (context, _) {
              final shakeOffset = math.sin(_shakeCtrl.value * math.pi * 4) *
                  8 *
                  (1 - _shakeCtrl.value);

              return Transform.translate(
                offset: Offset(shakeOffset, 0),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = 8.0;
                    const boxHeight = 58.0;
                    final totalW = constraints.maxWidth;
                    final boxW = (totalW - (_otpLength - 1) * gap) / _otpLength;
                    final t = _mergeCtrl.value;

                    // Merge animation: 6 boxes glide into center & morph into an Emerald circle with drawn checkmark
                    if (_isVerified) {
                      final collapse = const Interval(0.0, 0.56, curve: Curves.easeInOutCubic).transform(t);
                      final checkProgress = const Interval(0.46, 0.88, curve: Curves.easeOutCubic).transform(t);
                      final popScale = const Interval(0.46, 0.78, curve: Curves.easeOutBack).transform(t);
                      final centerLeft = (totalW - boxHeight) / 2;

                      return SizedBox(
                        height: boxHeight,
                        width: totalW,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            ...List.generate(_otpLength, (idx) {
                              final startLeft = idx * (boxW + gap);
                              final left = lerpDouble(startLeft, centerLeft, collapse)!;
                              final width = lerpDouble(boxW, boxHeight, collapse)!;
                              final radius = lerpDouble(12, boxHeight / 2, collapse)!;
                              final digitOpacity = (1 - collapse * 2.0).clamp(0.0, 1.0);

                              return Positioned(
                                left: left,
                                width: width,
                                height: boxHeight,
                                child: Opacity(
                                  opacity: idx == 0 ? 1.0 : (1 - collapse * 0.45).clamp(0.0, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Color.lerp(
                                        MarglyColors.emeraldTint,
                                        MarglyColors.emerald,
                                        collapse,
                                      ),
                                      borderRadius: BorderRadius.circular(radius),
                                      border: Border.all(
                                        color: MarglyColors.emerald,
                                        width: 2,
                                      ),
                                    ),
                                    child: Center(
                                      child: Opacity(
                                        opacity: digitOpacity,
                                        child: Text(
                                          _otpCtrls[idx].text,
                                          style: const TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.w800,
                                            color: MarglyColors.emeraldDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            if (t >= 0.42)
                              Transform.scale(
                                scale: 0.7 + 0.3 * popScale,
                                child: Container(
                                  width: boxHeight,
                                  height: boxHeight,
                                  decoration: BoxDecoration(
                                    color: MarglyColors.emerald,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: MarglyColors.emerald.withValues(alpha: 0.32),
                                        blurRadius: 16,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: CustomPaint(
                                    painter: _AnimatedCheckPainter(
                                      progress: checkProgress,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    }

                    // Normal interactive 6 boxes
                    return Row(
                      children: List.generate(_otpLength, (idx) {
                        final filled = _otpCtrls[idx].text.isNotEmpty;
                        final Color borderColor;
                        final Color fillColor;
                        final Color textColor;

                        if (_error != null) {
                          borderColor = MarglyColors.danger;
                          fillColor = MarglyColors.dangerTint;
                          textColor = MarglyColors.danger;
                        } else if (expired) {
                          borderColor = MarglyColors.warning.withValues(alpha: 0.7);
                          fillColor = MarglyColors.warningTint;
                          textColor = MarglyColors.warning;
                        } else if (greenState) {
                          borderColor = MarglyColors.emerald;
                          fillColor = MarglyColors.emeraldTint;
                          textColor = MarglyColors.emeraldDark;
                        } else if (filled) {
                          borderColor = _accent;
                          fillColor = _accent.withValues(alpha: 0.06);
                          textColor = MarglyColors.textPrimary;
                        } else {
                          borderColor = MarglyColors.border;
                          fillColor = MarglyColors.cleanWhite;
                          textColor = MarglyColors.textPrimary;
                        }

                        return Padding(
                          padding: EdgeInsets.only(right: idx < _otpLength - 1 ? gap : 0),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            width: boxW,
                            height: boxHeight,
                            decoration: BoxDecoration(
                              color: fillColor,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: borderColor,
                                width: (greenState || _error != null || filled) ? 1.8 : 1.2,
                              ),
                            ),
                            child: Center(
                              child: TextField(
                                key: ValueKey('otp_box_$idx'),
                                controller: _otpCtrls[idx],
                                focusNode: _otpNodes[idx],
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                maxLength: 6,
                                autofillHints: const [AutofillHints.oneTimeCode],
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: textColor,
                                ),
                                onChanged: (v) => _onOtpDigitChanged(idx, v),
                                decoration: const InputDecoration(
                                  counterText: '',
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 14),

        // Verified success banner OR Expiry Timer + Auto-Detect status directly under the 6 boxes
        if (_isVerified)
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_rounded, size: 17, color: MarglyColors.emeraldDark),
                const SizedBox(width: 6),
                Text(
                  isHi ? 'OTP सत्यापन सफल!' : 'OTP verified successfully!',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: MarglyColors.emeraldDark,
                  ),
                ),
              ],
            ),
          )
        else ...[
          // Live Expiry Timer + Thin Progress Bar right under the 6 OTP boxes
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          expired ? Icons.timer_off_outlined : Icons.timer_outlined,
                          size: 15,
                          color: expired ? MarglyColors.danger : MarglyColors.textSecondary,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            expired
                                ? (isHi ? 'OTP एक्सपायर हो गया है' : 'OTP expired')
                                : (isHi
                                    ? 'OTP ${_formatTimer(_secondsLeft)} में एक्सपायर होगा'
                                    : 'OTP expires in ${_formatTimer(_secondsLeft)}'),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.2,
                              fontWeight: FontWeight.w700,
                              color: expired ? MarglyColors.danger : MarglyColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  MarglyPressScale(
                    enabled: expired,
                    pressedScale: 0.92,
                    child: TextButton.icon(
                      onPressed: expired ? _resendOtp : null,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: _resentFeedback
                            ? MarglyColors.emeraldTint
                            : (expired ? MarglyColors.orangeTint : Colors.transparent),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      icon: Icon(
                        _resentFeedback ? Icons.check_circle_rounded : Icons.refresh_rounded,
                        size: 14,
                        color: _resentFeedback
                            ? MarglyColors.emeraldDark
                            : (expired ? MarglyColors.highwayOrange : const Color(0xFF94A3B8)),
                      ),
                      label: Text(
                        _resentFeedback
                            ? (isHi ? 'OTP भेजा गया ✓' : 'OTP sent ✓')
                            : (isHi ? 'OTP दोबारा भेजें' : 'Resend OTP'),
                        style: TextStyle(
                          fontSize: 12.2,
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
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 3,
                  width: double.infinity,
                  child: LinearProgressIndicator(
                    value: progressFactor,
                    backgroundColor: MarglyColors.border,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      expired
                          ? MarglyColors.danger
                          : (greenState ? MarglyColors.emerald : _accent),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Status Chip (Green when complete / Auto-detect info / Error)
          if (_error != null)
            _ErrorBanner(message: _error!)
          else if (greenState)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: MarglyColors.emeraldTint,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: MarglyColors.emerald.withValues(alpha: 0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle_rounded, size: 15, color: MarglyColors.emeraldDark),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _autoFilledDemo
                          ? (isHi
                              ? 'ऑटो-डिटेक्ट OTP भरा गया (${widget.demoOtp}) — वेरिफ़ाई करने के लिए तैयार'
                              : 'Auto-detected OTP (${widget.demoOtp}) — ready to verify')
                          : (isHi
                              ? 'सभी 6 अंक दर्ज — वेरिफ़ाई करने के लिए तैयार'
                              : 'All 6 digits entered — ready to verify'),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: MarglyColors.emeraldDark,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (!expired)
            Row(
              children: [
                const Icon(Icons.sms_outlined, size: 14, color: MarglyColors.textMuted),
                const SizedBox(width: 6),
                Text(
                  isHi
                      ? 'SMS ऑटो-डिटेक्ट सक्रिय है (डेमो OTP: ${widget.demoOtp})'
                      : 'SMS auto-detect active (Demo OTP: ${widget.demoOtp})',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: MarglyColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
        ],

        const SizedBox(height: 20),

        _PrimaryActionButton(
          label: _isVerified
              ? (isHi ? 'सत्यापित ✓' : 'Verified ✓')
              : (expired
                  ? (isHi ? 'OTP दोबारा भेजें' : 'Resend OTP')
                  : s.t('verify_otp')),
          icon: _isVerified
              ? Icons.check_circle_rounded
              : (expired ? Icons.refresh_rounded : Icons.verified_user_rounded),
          color: _isVerified
              ? MarglyColors.emerald
              : (expired ? MarglyColors.highwayOrange : (greenState ? MarglyColors.emeraldDark : _accent)),
          onPressed: _isVerified ? null : (expired ? _resendOtp : _verifyOtp),
        ),

        const SizedBox(height: 18),
        _SecurityFooter(
          demoNote: isHi
              ? 'सुरक्षित सत्र • कभी किसी से OTP शेयर न करें'
              : 'Secure session • Never share your OTP with anyone',
          onSupportTap: widget.onSupportTap,
          supportLabel: widget.isPartner
              ? (isHi ? 'पार्टनर सहायता' : 'Partner support')
              : 'NHAI 1033',
        ),
      ],
    );
  }
}

class _AnimatedCheckPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _AnimatedCheckPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.73, size.height * 0.36);

    final metrics = path.computeMetrics();
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final metric in metrics) {
      final extract = metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0));
      canvas.drawPath(extract, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedCheckPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _IndiaFlagChip extends StatelessWidget {
  const _IndiaFlagChip();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        width: 22,
        height: 15,
        child: Column(
          children: [
            Expanded(child: Container(color: const Color(0xFFFF9933))),
            Expanded(
              child: Container(
                color: Colors.white,
                child: Center(
                  child: Container(
                    width: 3.5,
                    height: 3.5,
                    decoration: const BoxDecoration(
                      color: Color(0xFF000080),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(child: Container(color: const Color(0xFF138808))),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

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
              message,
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

class _PrimaryActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  const _PrimaryActionButton({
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
        height: 54,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            disabledBackgroundColor: color.withValues(alpha: 0.72),
            disabledForegroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: onPressed != null ? 1.5 : 0,
            shadowColor: color.withValues(alpha: 0.3),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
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

class _SecurityFooter extends StatelessWidget {
  final String demoNote;
  final VoidCallback? onSupportTap;
  final String supportLabel;

  const _SecurityFooter({
    required this.demoNote,
    required this.supportLabel,
    this.onSupportTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(height: 1, color: MarglyColors.border),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.lock_outline_rounded, size: 14, color: MarglyColors.textMuted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                demoNote,
                style: const TextStyle(
                  fontSize: 11.2,
                  color: MarglyColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (onSupportTap != null)
              TextButton.icon(
                onPressed: onSupportTap,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.phone_in_talk_outlined, size: 13, color: MarglyColors.danger),
                label: Text(
                  supportLabel,
                  style: const TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w700,
                    color: MarglyColors.danger,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
