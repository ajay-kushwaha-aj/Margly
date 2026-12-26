import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../state/driver_providers.dart';

class DriverLoginScreen extends ConsumerStatefulWidget {
  const DriverLoginScreen({super.key});

  @override
  ConsumerState<DriverLoginScreen> createState() => _DriverLoginScreenState();
}

class _DriverLoginScreenState extends ConsumerState<DriverLoginScreen> {
  final _phoneCtrl = TextEditingController(text: '9876543210');
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  bool _dpdpAccepted = true;
  String? _error;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _sendOtp() {
    if (_phoneCtrl.text.trim().length < 10) {
      setState(() => _error = 'Enter valid 10-digit mobile number');
      return;
    }
    setState(() {
      _otpSent = true;
      _error = null;
      _otpCtrl.text = '123456';
    });
  }

  void _verifyOtp() {
    if (_otpCtrl.text.trim() != '123456') {
      setState(() => _error = MarglyStrings(ref.read(driverLanguageProvider)).t('invalid_otp'));
      return;
    }
    final old = ref.read(driverUserProvider);
    ref.read(driverUserProvider.notifier).state = AppUser(
      id: old.id,
      role: old.role,
      name: old.name,
      phone: '+91${_phoneCtrl.text.trim()}',
      isKycVerified: true,
    );
    ref.read(driverStageProvider.notifier).state = DriverStage.home;
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(driverLanguageProvider);
    final s = MarglyStrings(lang);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('app_name')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: LanguageTogglePill(
              current: lang,
              onToggle: () => ref.read(driverLanguageProvider.notifier).state =
                  lang == AppLanguage.hi ? AppLanguage.en : AppLanguage.hi,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Image.asset('assets/images/margly_logo_header.png', height: 84),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      s.t('login_title'),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.t('login_subtitle'),
                      style: const TextStyle(color: MarglyColors.textSecondary),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: InputDecoration(
                        prefixText: '+91  ',
                        labelText: s.t('phone_hint'),
                        counterText: '',
                      ),
                    ),
                    if (_otpSent) ...[
                      const SizedBox(height: 14),
                      TextField(
                        controller: _otpCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: InputDecoration(
                          labelText: 'OTP',
                          helperText: s.t('otp_hint'),
                          counterText: '',
                        ),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(_error!, style: const TextStyle(color: MarglyColors.danger, fontWeight: FontWeight.w600)),
                    ],
                    const SizedBox(height: 12),
                    DpdpLoginConsentRow(
                      language: lang,
                      accepted: _dpdpAccepted,
                      onChanged: (v) => setState(() => _dpdpAccepted = v),
                    ),
                    const SizedBox(height: 14),
                    SosPrimaryButton(
                      label: _otpSent ? s.t('verify_otp') : s.t('send_otp'),
                      icon: _otpSent ? Icons.verified_user : Icons.sms,
                      color: MarglyColors.royalBlue,
                      onPressed: !_dpdpAccepted ? null : (_otpSent ? _verifyOtp : _sendOtp),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
