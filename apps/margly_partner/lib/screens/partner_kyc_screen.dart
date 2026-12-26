import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

import '../state/partner_providers.dart';

/// Partner KYC Upload & Verification Status Screen (Aadhaar + Workshop Photo + Specializations).
class PartnerKycScreen extends ConsumerStatefulWidget {
  const PartnerKycScreen({super.key});

  @override
  ConsumerState<PartnerKycScreen> createState() => _PartnerKycScreenState();
}

class _PartnerKycScreenState extends ConsumerState<PartnerKycScreen> {
  bool _aadhaarFront = true;
  bool _aadhaarBack = true;
  bool _shopPhoto = true;
  final Set<IssueCategory> _specs = {
    IssueCategory.airBrake,
    IssueCategory.engine,
    IssueCategory.tyre,
  };
  final _baseFeeCtrl = TextEditingController(text: '300');

  @override
  void dispose() {
    _baseFeeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(partnerLanguageProvider);
    final isHi = lang == AppLanguage.hi;
    final verified = ref.watch(partnerKycVerifiedProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: MarglyColors.midnightSlate,
        title: Text(isHi ? 'KYC दस्तावेज़ और गैराज विवरण' : 'KYC Documents & Garage Profile'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: verified ? MarglyColors.emeraldTint : MarglyColors.warningTint,
                child: ListTile(
                  leading: Icon(
                    verified ? Icons.verified_user : Icons.hourglass_top,
                    color: verified ? MarglyColors.emeraldDark : MarglyColors.warning,
                  ),
                  title: Text(
                    verified
                        ? (isHi ? 'आपका KYC वेरिफ़ाइड है' : 'Your KYC is verified')
                        : (isHi ? 'KYC एडमिन जाँच के लिए लंबित है' : 'KYC pending admin review'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    isHi ? 'दस्तावेज़ प्राइवेट एन्क्रिप्टेड स्टोरेज में सुरक्षित रहते हैं।' : 'Documents are stored in a private encrypted bucket.',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isHi ? 'आवश्यक दस्तावेज़' : 'Required documents', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 10),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _aadhaarFront,
                        onChanged: (v) => setState(() => _aadhaarFront = v ?? false),
                        title: Text(isHi ? 'आधार कार्ड (आगे की फ़ोटो)' : 'Aadhaar Card (Front)'),
                        subtitle: const Text('Compressed <200 KB • Private bucket'),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _aadhaarBack,
                        onChanged: (v) => setState(() => _aadhaarBack = v ?? false),
                        title: Text(isHi ? 'आधार कार्ड (पीछे की फ़ोटो)' : 'Aadhaar Card (Back)'),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _shopPhoto,
                        onChanged: (v) => setState(() => _shopPhoto = v ?? false),
                        title: Text(isHi ? 'गैराज / शॉप की सामने से फ़ोटो' : 'Garage / Shop Front Photo'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isHi ? 'विशेषज्ञता (Specializations)' : 'Specializations', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: IssueCategory.values.map((cat) {
                          final active = _specs.contains(cat);
                          return FilterChip(
                            label: Text(cat.label(isHi)),
                            selected: active,
                            selectedColor: MarglyColors.emeraldTint,
                            onSelected: (v) => setState(() => v ? _specs.add(cat) : _specs.remove(cat)),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _baseFeeCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: isHi ? 'बेस इंस्पेक्शन चार्ज (₹)' : 'Base Inspection Fee (₹)',
                          prefixText: '₹ ',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SosPrimaryButton(
                label: isHi ? 'KYC अपडेट सबमिट करें' : 'Submit KYC Update',
                icon: Icons.upload_file,
                color: MarglyColors.emeraldDark,
                onPressed: (_aadhaarFront && _aadhaarBack && _shopPhoto && _specs.isNotEmpty)
                    ? () {
                        ref.read(partnerKycVerifiedProvider.notifier).state = true;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(isHi ? 'KYC विवरण सेव हो गया!' : 'KYC details saved!')),
                        );
                        Navigator.of(context).pop();
                      }
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
