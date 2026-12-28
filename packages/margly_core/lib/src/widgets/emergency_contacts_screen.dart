import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/margly_strings.dart';
import '../models/models.dart';
import '../security/margly_security.dart';
import '../services/contacts_service.dart';
import '../services/external_launcher.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';

/// Dedicated Emergency Contacts screen allowing up to 5 trusted contacts.
/// Users can add contacts manually or grant device Contacts permission and pick from phone contacts.
class MarglyEmergencyContactsScreen extends StatefulWidget {
  static const int maxContacts = 5;

  final AppLanguage language;
  final bool isPartner;
  final List<EmergencyContact> initialContacts;
  final ValueChanged<List<EmergencyContact>>? onContactsChanged;

  const MarglyEmergencyContactsScreen({
    super.key,
    required this.language,
    this.isPartner = false,
    this.initialContacts = const [],
    this.onContactsChanged,
  });

  @override
  State<MarglyEmergencyContactsScreen> createState() =>
      _MarglyEmergencyContactsScreenState();
}

class _MarglyEmergencyContactsScreenState
    extends State<MarglyEmergencyContactsScreen> {
  late List<EmergencyContact> _contacts;
  bool? _hasPermission;
  bool _busyPicker = false;

  @override
  void initState() {
    super.initState();
    _contacts = List<EmergencyContact>.from(widget.initialContacts);
    _refreshPermission();
  }

  Future<void> _refreshPermission() async {
    final perm = await MarglyContactsService.hasPermission();
    if (mounted) setState(() => _hasPermission = perm);
  }

  void _commit(List<EmergencyContact> updated) {
    setState(() => _contacts = updated);
    widget.onContactsChanged?.call(List.unmodifiable(updated));
  }

  bool get _isFull => _contacts.length >= MarglyEmergencyContactsScreen.maxContacts;

  void _showLimitSnack(bool isHi) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isHi
              ? 'अधिकतम ${MarglyEmergencyContactsScreen.maxContacts} आपातकालीन संपर्क जोड़े जा सकते हैं।'
              : 'You can save up to ${MarglyEmergencyContactsScreen.maxContacts} emergency contacts.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool _isDuplicatePhone(String normalizedPhone) {
    return _contacts.any((c) {
      final existing = MarglySecurity.normalizeIndianPhone(c.phone) ?? c.phone;
      return existing == normalizedPhone;
    });
  }

  Future<void> _openManualAddSheet(bool isHi) async {
    if (_isFull) {
      _showLimitSnack(isHi);
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _ManualAddContactSheet(
        isHi: isHi,
        isPartner: widget.isPartner,
        isDuplicatePhone: _isDuplicatePhone,
        onSave: (contact) => _commit([..._contacts, contact]),
      ),
    );
  }

  Future<void> _pickFromDeviceContacts(bool isHi) async {
    if (_isFull) {
      _showLimitSnack(isHi);
      return;
    }

    // Clear DPDP-compliant disclosure before asking for Contacts permission.
    if (_hasPermission != true) {
      final allow = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.contacts_outlined, color: MarglyColors.royalBlue),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isHi ? 'संपर्क अनुमति (Permission)' : 'Contacts Permission',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            isHi
                ? 'Margly केवल आपके द्वारा चुने गए संपर्क का नाम और फ़ोन नंबर सेव करेगा। आपकी पूरी कॉन्टैक्ट लिस्ट कहीं अपलोड नहीं की जाती।'
                : 'Margly reads only the single contact you pick. Your full contact list is never uploaded or stored on our servers.',
            style: const TextStyle(fontSize: 13.5, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(isHi ? 'नहीं' : 'Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(isHi ? 'अनुमति दें' : 'Allow & Pick'),
            ),
          ],
        ),
      );
      if (allow != true) return;
    }

    setState(() => _busyPicker = true);
    final result = await MarglyContactsService.pickContact();
    if (!mounted) return;
    setState(() => _busyPicker = false);

    switch (result.outcome) {
      case ContactsPickOutcome.picked:
        setState(() => _hasPermission = true);
        final c = result.contact!;
        _addPickedContact(c, isHi);
        break;
      case ContactsPickOutcome.permissionDenied:
        setState(() => _hasPermission = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isHi
                  ? 'संपर्क अनुमति नहीं दी गई। आप मैन्युअली नंबर जोड़ सकते हैं।'
                  : 'Contacts permission denied. You can add a number manually.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        break;
      case ContactsPickOutcome.cancelled:
        break;
      case ContactsPickOutcome.unavailable:
        // Web/Desktop/test fallback: open sleek demo phone-contacts picker sheet!
        setState(() => _hasPermission = true);
        await _openDemoContactsPickerSheet(isHi);
        break;
    }
  }

  void _addPickedContact(PickedDeviceContact c, bool isHi) {
    final normalized =
        MarglySecurity.normalizeIndianPhone(c.phone) ?? c.phone.trim();
    if (_isDuplicatePhone(normalized)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isHi
                ? 'यह संपर्क पहले से आपकी आपातकालीन सूची में है।'
                : 'This contact is already in your emergency list.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    _commit([
      ..._contacts,
      EmergencyContact(
        id: 'ec-${DateTime.now().microsecondsSinceEpoch}',
        name: MarglySecurity.sanitizeText(c.name, maxLength: 50),
        phone: normalized,
        relation: EmergencyRelation.family,
        fromDeviceContacts: true,
      ),
    ]);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isHi
              ? '${c.name} को आपातकालीन संपर्क में जोड़ा गया।'
              : 'Added ${c.name} to emergency contacts.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openDemoContactsPickerSheet(bool isHi) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _DemoContactsPickerSheet(
        isHi: isHi,
        isDuplicatePhone: _isDuplicatePhone,
        onPicked: (c) => _addPickedContact(c, isHi),
      ),
    );
  }

  void _deleteContact(EmergencyContact c, bool isHi) {
    final idx = _contacts.indexWhere((x) => x.id == c.id);
    if (idx < 0) return;
    HapticFeedback.lightImpact();
    final updated = List<EmergencyContact>.from(_contacts)..removeAt(idx);
    _commit(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isHi ? '${c.name} को हटाया गया' : 'Removed ${c.name}',
        ),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: isHi ? 'वापस लाएँ' : 'Undo',
          onPressed: () {
            final restored = List<EmergencyContact>.from(_contacts);
            restored.insert(idx.clamp(0, restored.length), c);
            _commit(restored);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final accent =
        widget.isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue;

    return Scaffold(
      backgroundColor: MarglyColors.pearlCanvas,
      appBar: AppBar(
        backgroundColor: accent,
        title: Text(
          isHi ? 'आपातकालीन संपर्क' : 'Emergency Contacts',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
            children: [
              // 1. Info & Counter Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: MarglyColors.dangerTint,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.emergency_share_rounded,
                        color: MarglyColors.danger,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  isHi
                                      ? 'विश्वसनीय संपर्क जोड़ें'
                                      : 'Trusted SOS contacts',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: MarglyColors.textPrimary,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _isFull
                                      ? MarglyColors.emeraldTint
                                      : const Color(0xFFF4F6F9),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${_contacts.length} / ${MarglyEmergencyContactsScreen.maxContacts}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: _isFull
                                        ? MarglyColors.emeraldDark
                                        : accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isHi
                                ? 'Panic SOS या रात के ब्रेकडाउन पर इन 5 लोगों तक तुरंत आपकी लोकेशन व अलर्ट भेजा जा सकता है।'
                                : 'Add up to 5 trusted contacts for instant alerts during Panic SOS or night breakdowns.',
                            style: const TextStyle(
                              fontSize: 12.2,
                              color: MarglyColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 2. Dual Add Actions: Manual & Pick from Device Contacts
              Row(
                children: [
                  Expanded(
                    child: MarglyPressScale(
                      pressedScale: 0.96,
                      enabled: !_isFull,
                      child: SizedBox(
                        height: 52,
                        child: FilledButton.icon(
                          onPressed: _isFull
                              ? () => _showLimitSnack(isHi)
                              : () => _openManualAddSheet(isHi),
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                _isFull ? const Color(0xFFCBD5E1) : accent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
                          label: Text(
                            isHi ? 'मैन्युअली जोड़ें' : 'Add manually',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MarglyPressScale(
                      pressedScale: 0.96,
                      enabled: !_isFull && !_busyPicker,
                      child: SizedBox(
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: _isFull || _busyPicker
                              ? () {
                                  if (_isFull) _showLimitSnack(isHi);
                                }
                              : () => _pickFromDeviceContacts(isHi),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor:
                                _isFull ? MarglyColors.textMuted : accent,
                            side: BorderSide(
                              color: _isFull ? MarglyColors.border : accent,
                              width: 1.3,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: _busyPicker
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.contacts_rounded, size: 19),
                          label: Text(
                            isHi ? 'संपर्क से चुनें' : 'From contacts',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    _hasPermission == true
                        ? Icons.verified_user_outlined
                        : Icons.lock_outline_rounded,
                    size: 14,
                    color: _hasPermission == true
                        ? MarglyColors.emeraldDark
                        : MarglyColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _hasPermission == true
                          ? (isHi
                              ? 'संपर्क अनुमति चालू है — केवल चुना हुआ नंबर ही सेव होता है।'
                              : 'Contacts permission active — only the contact you pick is saved.')
                          : (isHi
                              ? 'फ़ोन संपर्क से चुनने पर अनुमति माँगी जाएगी (DPDP सुरक्षित)।'
                              : 'Permission is requested only when picking from device contacts (DPDP safe).'),
                      style: TextStyle(
                        fontSize: 11.4,
                        color: _hasPermission == true
                            ? MarglyColors.emeraldDark
                            : MarglyColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 3. Saved Contacts List
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  isHi
                      ? 'सेव किए गए संपर्क (${_contacts.length}/5)'
                      : 'SAVED CONTACTS (${_contacts.length}/5)',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: MarglyColors.textMuted,
                  ),
                ),
              ),

              if (_contacts.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.contact_phone_outlined,
                        size: 38,
                        color: MarglyColors.textMuted.withValues(alpha: 0.6),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isHi
                            ? 'अभी कोई आपातकालीन संपर्क नहीं जोड़ा गया है'
                            : 'No emergency contacts added yet',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: MarglyColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isHi
                            ? 'ऊपर से मैन्युअली या फ़ोन संपर्क से अधिकतम 5 नंबर जोड़ें।'
                            : 'Add up to 5 numbers manually or from phone contacts above.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12.2,
                          color: MarglyColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: _contacts.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final c = entry.value;
                      return Column(
                        children: [
                          if (idx > 0)
                            const Divider(
                              height: 1,
                              thickness: 0.7,
                              indent: 68,
                              color: Color(0xFFEDF0F5),
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 21,
                                  backgroundColor: accent.withValues(alpha: 0.1),
                                  child: Text(
                                    c.name.isNotEmpty
                                        ? c.name[0].toUpperCase()
                                        : 'C',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: accent,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 6,
                                        runSpacing: 2,
                                        children: [
                                          Text(
                                            c.name,
                                            style: const TextStyle(
                                              fontSize: 14.2,
                                              fontWeight: FontWeight.w800,
                                              color: MarglyColors.textPrimary,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6.5,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF4F6F9),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              c.relation.label(isHi),
                                              style: const TextStyle(
                                                fontSize: 10.2,
                                                fontWeight: FontWeight.w700,
                                                color: MarglyColors.textSecondary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        c.phone,
                                        style: const TextStyle(
                                          fontSize: 12.6,
                                          color: MarglyColors.textSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: isHi ? 'कॉल करें' : 'Call',
                                  icon: const Icon(
                                    Icons.call_rounded,
                                    color: MarglyColors.emeraldDark,
                                    size: 20,
                                  ),
                                  onPressed: () =>
                                      ExternalLauncher.callPhone(c.phone),
                                ),
                                IconButton(
                                  tooltip: isHi
                                      ? 'WhatsApp अलर्ट'
                                      : 'WhatsApp alert',
                                  icon: const MarglyWhatsAppIcon(
                                    size: 19,
                                    color: Color(0xFF25D366),
                                  ),
                                  onPressed: () => ExternalLauncher.openWhatsApp(
                                    phone: c.phone,
                                    message: isHi
                                        ? 'नमस्ते ${c.name}, मैंने आपको Margly में अपना आपातकालीन संपर्क जोड़ा है।'
                                        : 'Hi ${c.name}, I added you as my emergency contact on Margly.',
                                  ),
                                ),
                                IconButton(
                                  tooltip: isHi ? 'हटाएँ' : 'Remove',
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: MarglyColors.danger,
                                    size: 20,
                                  ),
                                  onPressed: () => _deleteContact(c, isHi),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),

              const SizedBox(height: 20),

              // 4. Pinned NHAI 1033 Helpline
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  isHi ? 'राष्ट्रीय हाईवे हेल्पलाइन' : 'NATIONAL HIGHWAY HELPLINE',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: MarglyColors.textMuted,
                  ),
                ),
              ),
              Material(
                color: MarglyColors.dangerTint,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: MarglyColors.danger.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_hospital_outlined,
                      color: MarglyColors.danger,
                    ),
                  ),
                  title: const Text(
                    'NHAI Helpline • 1033',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: MarglyColors.danger,
                    ),
                  ),
                  subtitle: Text(
                    isHi
                        ? '24×7 निःशुल्क सरकारी हाईवे सहायता (हमेशा सक्रिय)'
                        : '24×7 free national highway assistance (always pinned)',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.call_rounded,
                      color: MarglyColors.danger,
                    ),
                    onPressed: () => ExternalLauncher.callNhaiHelpline(),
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

class _ManualAddContactSheet extends StatefulWidget {
  final bool isHi;
  final bool isPartner;
  final bool Function(String normalizedPhone) isDuplicatePhone;
  final ValueChanged<EmergencyContact> onSave;

  const _ManualAddContactSheet({
    required this.isHi,
    required this.isPartner,
    required this.isDuplicatePhone,
    required this.onSave,
  });

  @override
  State<_ManualAddContactSheet> createState() => _ManualAddContactSheetState();
}

class _ManualAddContactSheetState extends State<_ManualAddContactSheet> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  EmergencyRelation _relation = EmergencyRelation.family;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.isHi;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        6,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isHi ? 'मैन्युअली संपर्क जोड़ें' : 'Add contact manually',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: MarglyColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isHi ? 'पूरा नाम' : 'Full name',
              style: const TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w700,
                color: MarglyColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: isHi ? 'उदा. रमेश यादव' : 'e.g. Ramesh Yadav',
                prefixIcon: const Icon(Icons.person_outline_rounded),
                filled: true,
                fillColor: const Color(0xFFF4F6F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isHi ? 'मोबाइल नंबर (10 अंक)' : 'Mobile number (10 digits)',
              style: const TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w700,
                color: MarglyColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: '9876543210',
                prefixText: '+91 ',
                prefixIcon: const Icon(Icons.phone_outlined),
                filled: true,
                fillColor: const Color(0xFFF4F6F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isHi ? 'रिश्ता / भूमिका' : 'Relationship',
              style: const TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w700,
                color: MarglyColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: EmergencyRelation.values.map((rel) {
                return ChoiceChip(
                  label: Text(rel.label(isHi)),
                  selected: rel == _relation,
                  onSelected: (_) => setState(() => _relation = rel),
                );
              }).toList(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  fontSize: 12.2,
                  color: MarglyColors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 18),
            SosPrimaryButton(
              label: isHi ? 'संपर्क सेव करें' : 'Save contact',
              icon: Icons.check_rounded,
              color: widget.isPartner
                  ? MarglyColors.midnightSlate
                  : MarglyColors.royalBlue,
              onPressed: () {
                final cleanName =
                    MarglySecurity.sanitizeText(_nameCtrl.text, maxLength: 50);
                final normalizedPhone =
                    MarglySecurity.normalizeIndianPhone(_phoneCtrl.text);
                if (cleanName.isEmpty) {
                  setState(() => _error =
                      isHi ? 'कृपया नाम दर्ज करें' : 'Please enter a name');
                  return;
                }
                if (normalizedPhone == null) {
                  setState(() => _error = isHi
                      ? 'सही 10 अंकों का भारतीय मोबाइल नंबर डालें'
                      : 'Enter a valid 10-digit Indian mobile number');
                  return;
                }
                if (widget.isDuplicatePhone(normalizedPhone)) {
                  setState(() => _error = isHi
                      ? 'यह मोबाइल नंबर पहले से जुड़ा है'
                      : 'This phone number is already added');
                  return;
                }
                widget.onSave(
                  EmergencyContact(
                    id: 'ec-${DateTime.now().microsecondsSinceEpoch}',
                    name: cleanName,
                    phone: normalizedPhone,
                    relation: _relation,
                    fromDeviceContacts: false,
                  ),
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoContactsPickerSheet extends StatefulWidget {
  final bool isHi;
  final bool Function(String normalizedPhone) isDuplicatePhone;
  final ValueChanged<PickedDeviceContact> onPicked;

  const _DemoContactsPickerSheet({
    required this.isHi,
    required this.isDuplicatePhone,
    required this.onPicked,
  });

  @override
  State<_DemoContactsPickerSheet> createState() =>
      _DemoContactsPickerSheetState();
}

class _DemoContactsPickerSheetState extends State<_DemoContactsPickerSheet> {
  final _queryCtrl = TextEditingController();

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.isHi;
    final q = _queryCtrl.text.trim().toLowerCase();
    final items = MarglyContactsService.demoFallbackContacts.where((c) {
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) || c.phone.contains(q);
    }).toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        4,
        18,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isHi ? 'फ़ोन संपर्क से चुनें' : 'Select from phone contacts',
            style: const TextStyle(
              fontSize: 17.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isHi
                ? 'अनुमति स्वीकृत · डेमो संपर्क सूची (Android फ़ोन पर आपकी असली संपर्क सूची खुलेगी)'
                : 'Permission granted · Demo list (opens real Contacts picker on Android device)',
            style: const TextStyle(
              fontSize: 11.8,
              color: MarglyColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _queryCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: isHi ? 'नाम या नंबर खोजें' : 'Search name or number',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: const Color(0xFFF4F6F9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final c = items[i];
                final alreadyAdded = widget.isDuplicatePhone(
                  MarglySecurity.normalizeIndianPhone(c.phone) ?? c.phone,
                );
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        MarglyColors.royalBlue.withValues(alpha: 0.1),
                    child: Text(
                      c.name[0],
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: MarglyColors.royalBlue,
                      ),
                    ),
                  ),
                  title: Text(
                    c.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(c.phone),
                  trailing: alreadyAdded
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: MarglyColors.emeraldDark,
                        )
                      : const Icon(
                          Icons.add_circle_outline_rounded,
                          color: MarglyColors.royalBlue,
                        ),
                  onTap: alreadyAdded
                      ? null
                      : () {
                          Navigator.pop(context);
                          widget.onPicked(c);
                        },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
