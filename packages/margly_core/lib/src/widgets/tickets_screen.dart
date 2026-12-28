import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/margly_strings.dart';
import '../models/models.dart';
import '../services/ticket_store.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';

/// Dedicated Grievance & Support Tickets tracker shared across Driver & Partner apps.
/// Shows active (Open) sessions and resolved (Closed) tickets with unique `GRV-` / `TKT-` numbers.
class MarglyTicketsScreen extends StatefulWidget {
  final AppLanguage language;
  final bool isPartner;
  final MarglyTicketStore? store;
  final bool openCreateOnLaunch;

  const MarglyTicketsScreen({
    super.key,
    required this.language,
    this.isPartner = false,
    this.store,
    this.openCreateOnLaunch = false,
  });

  @override
  State<MarglyTicketsScreen> createState() => _MarglyTicketsScreenState();
}

class _MarglyTicketsScreenState extends State<MarglyTicketsScreen> {
  late final MarglyTicketStore _store;
  bool _showClosed = false;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? MarglyTicketStore.forApp(isPartner: widget.isPartner);
    if (widget.openCreateOnLaunch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openCreateGrievanceSheet(widget.language == AppLanguage.hi);
      });
    }
  }

  Future<void> _openCreateGrievanceSheet(bool isHi) async {
    final created = await showModalBottomSheet<SupportTicket>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _CreateGrievanceSheet(
        isHi: isHi,
        isPartner: widget.isPartner,
        store: _store,
      ),
    );
    if (created != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MarglyTicketSessionScreen(
            ticketNumber: created.ticketNumber,
            language: widget.language,
            isPartner: widget.isPartner,
            store: _store,
          ),
        ),
      );
    }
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
          isHi ? 'मेरे टिकट और ग्रीवांस' : 'My Tickets & Grievances',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ValueListenableBuilder<List<SupportTicket>>(
        valueListenable: _store,
        builder: (context, allTickets, _) {
          final openList =
              allTickets.where((t) => t.status == TicketStatus.open).toList();
          final closedList =
              allTickets.where((t) => t.status == TicketStatus.closed).toList();
          final visible = _showClosed ? closedList : openList;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
                children: [
                  // Top Create New Grievance CTA
                  MarglyPressScale(
                    pressedScale: 0.97,
                    child: SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: () => _openCreateGrievanceSheet(isHi),
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                        label: Text(
                          isHi
                              ? 'नया ग्रीवांस / शिकायत दर्ज करें'
                              : 'File new grievance / ticket',
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Clean Open / Closed Segmented Pills
                  Row(
                    children: [
                      Expanded(
                        child: _FilterPill(
                          label: isHi
                              ? 'सक्रिय (${openList.length})'
                              : 'Open (${openList.length})',
                          selected: !_showClosed,
                          activeColor: MarglyColors.emeraldDark,
                          onTap: () => setState(() => _showClosed = false),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _FilterPill(
                          label: isHi
                              ? 'बंद (${closedList.length})'
                              : 'Closed (${closedList.length})',
                          selected: _showClosed,
                          activeColor: MarglyColors.textSecondary,
                          onTap: () => setState(() => _showClosed = true),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  if (visible.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _showClosed
                                ? Icons.task_alt_rounded
                                : Icons.confirmation_number_outlined,
                            size: 40,
                            color: MarglyColors.textMuted.withValues(alpha: 0.65),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _showClosed
                                ? (isHi
                                    ? 'अभी कोई बंद टिकट नहीं है'
                                    : 'No closed tickets yet')
                                : (isHi
                                    ? 'अभी कोई सक्रिय टिकट नहीं है'
                                    : 'No active tickets right now'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                              color: MarglyColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isHi
                                ? 'कोई समस्या होने पर ऊपर से नया ग्रीवांस टिकट बनाएँ — तुरंत यूनिक नंबर मिलेगा।'
                                : 'File a grievance above to get a unique ticket number and active support session.',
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
                    ...visible.map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: MarglyPressScale(
                          pressedScale: 0.98,
                          child: Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => MarglyTicketSessionScreen(
                                    ticketNumber: t.ticketNumber,
                                    language: widget.language,
                                    isPartner: widget.isPartner,
                                    store: _store,
                                  ),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          t.ticketNumber,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                            color: t.isOpen
                                                ? MarglyColors.royalBlue
                                                : MarglyColors.textMuted,
                                          ),
                                        ),
                                        const Spacer(),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8.5,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: t.isOpen
                                                ? MarglyColors.emeraldTint
                                                : const Color(0xFFF1F5F9),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 6.5,
                                                height: 6.5,
                                                decoration: BoxDecoration(
                                                  color: t.isOpen
                                                      ? MarglyColors.emeraldDark
                                                      : MarglyColors.textMuted,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                t.isOpen
                                                    ? (isHi ? 'सक्रिय' : 'OPEN')
                                                    : (isHi ? 'बंद' : 'CLOSED'),
                                                style: TextStyle(
                                                  fontSize: 10.2,
                                                  fontWeight: FontWeight.w800,
                                                  color: t.isOpen
                                                      ? MarglyColors.emeraldDark
                                                      : MarglyColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      t.subject,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                        color: MarglyColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${t.category}${t.linkedJobCode != null ? " • ${t.linkedJobCode}" : ""}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: MarglyColors.textMuted,
                                        fontWeight: FontWeight.w600,
                                      ),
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
            ),
          );
        },
      ),
    );
  }
}

/// Active Support / Grievance Ticket Session screen with live follow-up thread
/// and explicit "Mark Resolved & Close Ticket" action.
class MarglyTicketSessionScreen extends StatefulWidget {
  final String ticketNumber;
  final AppLanguage language;
  final bool isPartner;
  final MarglyTicketStore store;

  const MarglyTicketSessionScreen({
    super.key,
    required this.ticketNumber,
    required this.language,
    required this.isPartner,
    required this.store,
  });

  @override
  State<MarglyTicketSessionScreen> createState() =>
      _MarglyTicketSessionScreenState();
}

class _MarglyTicketSessionScreenState extends State<MarglyTicketSessionScreen> {
  final _replyCtrl = TextEditingController();

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  void _sendReply(bool isHi) {
    final text = _replyCtrl.text.trim();
    if (text.isEmpty) return;
    widget.store.addMessage(widget.ticketNumber, text, isHi: isHi);
    _replyCtrl.clear();
  }

  Future<void> _confirmClose(bool isHi) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isHi ? 'क्या समस्या हल हो गई?' : 'Close this ticket?',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        content: Text(
          isHi
              ? 'टिकट ${widget.ticketNumber} बंद होने के बाद "बंद टिकट" सूची में सुरक्षित रहेगा।'
              : 'Ticket ${widget.ticketNumber} will be marked resolved and moved to Closed tickets.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isHi ? 'अभी नहीं' : 'Not yet'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: MarglyColors.emeraldDark,
            ),
            child: Text(isHi ? 'हाँ, बंद करें' : 'Yes, close ticket'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      widget.store.closeTicket(widget.ticketNumber, isHi: isHi);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final accent =
        widget.isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue;

    return ValueListenableBuilder<List<SupportTicket>>(
      valueListenable: widget.store,
      builder: (context, _, _) {
        final ticket = widget.store.findByNumber(widget.ticketNumber);
        if (ticket == null) {
          return Scaffold(
            appBar: AppBar(backgroundColor: accent),
            body: Center(
              child: Text(isHi ? 'टिकट नहीं मिला।' : 'Ticket not found.'),
            ),
          );
        }

        return Scaffold(
          backgroundColor: MarglyColors.pearlCanvas,
          appBar: AppBar(
            backgroundColor: accent,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.ticketNumber,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  ticket.isOpen
                      ? (isHi ? '● सक्रिय सत्र • 48h SLA' : '● Active session • 48h SLA')
                      : (isHi ? '✓ हल और बंद' : '✓ Resolved & closed'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: ticket.isOpen
                        ? const Color(0xFF6EE7B7)
                        : const Color(0xFFCBD5E1),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: isHi ? 'टिकट नंबर कॉपी करें' : 'Copy ticket number',
                icon: const Icon(Icons.copy_rounded, size: 20),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: ticket.ticketNumber),
                  );
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 2),
                      content: Text(
                        isHi
                            ? 'टिकट नंबर ${ticket.ticketNumber} कॉपी हो गया!'
                            : 'Copied ${ticket.ticketNumber}!',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
          body: Column(
            children: [
              // Subject Summary Header
              Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ticket.subject,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                              color: MarglyColors.textPrimary,
                            ),
                          ),
                          Text(
                            '${ticket.category}${ticket.linkedJobCode != null ? " • ${ticket.linkedJobCode}" : ""}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: MarglyColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (ticket.isOpen)
                      TextButton.icon(
                        onPressed: () => _confirmClose(isHi),
                        icon: const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                          color: MarglyColors.emeraldDark,
                        ),
                        label: Text(
                          isHi ? 'बंद करें' : 'Close',
                          style: const TextStyle(
                            color: MarglyColors.emeraldDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Conversation Thread
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: ticket.messages.length,
                  itemBuilder: (_, i) {
                    final m = ticket.messages[i];
                    return Align(
                      alignment: m.fromUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        constraints: const BoxConstraints(maxWidth: 300),
                        decoration: BoxDecoration(
                          color: m.fromUser ? accent : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          m.text,
                          style: TextStyle(
                            fontSize: 13.2,
                            height: 1.4,
                            color: m.fromUser
                                ? Colors.white
                                : MarglyColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bottom Action: Reply + Close (Open) OR Locked Banner (Closed)
              if (ticket.isOpen)
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(
                    14,
                    10,
                    14,
                    MediaQuery.of(context).viewPadding.bottom + 12,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _replyCtrl,
                              onSubmitted: (_) => _sendReply(isHi),
                              decoration: InputDecoration(
                                hintText: isHi
                                    ? 'फॉलो-अप संदेश लिखें...'
                                    : 'Write a follow-up...',
                                filled: true,
                                fillColor: const Color(0xFFF4F6F9),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            style: IconButton.styleFrom(backgroundColor: accent),
                            onPressed: () => _sendReply(isHi),
                            icon: const Icon(Icons.send_rounded, color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _confirmClose(isHi),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: MarglyColors.emeraldDark,
                            side: const BorderSide(color: MarglyColors.emerald),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          icon: const Icon(Icons.task_alt_rounded, size: 17),
                          label: Text(
                            isHi
                                ? 'समस्या हल हो गई — टिकट बंद करें'
                                : 'Mark resolved & close ticket',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  color: const Color(0xFFF0FDF4),
                  padding: EdgeInsets.fromLTRB(
                    16,
                    14,
                    16,
                    MediaQuery.of(context).viewPadding.bottom + 14,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        color: MarglyColors.emeraldDark,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          isHi
                              ? 'यह टिकट हल होकर बंद कर दिया गया है।'
                              : 'This ticket has been resolved and closed.',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: MarglyColors.emeraldDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CreateGrievanceSheet extends StatefulWidget {
  final bool isHi;
  final bool isPartner;
  final MarglyTicketStore store;

  const _CreateGrievanceSheet({
    required this.isHi,
    required this.isPartner,
    required this.store,
  });

  @override
  State<_CreateGrievanceSheet> createState() => _CreateGrievanceSheetState();
}

class _CreateGrievanceSheetState extends State<_CreateGrievanceSheet> {
  final _subjectCtrl = TextEditingController();
  final _detailCtrl = TextEditingController();
  late String _category;
  String? _error;

  List<String> get _categories => widget.isHi
      ? const ['बिलिंग / पेमेंट', 'सेवा शिकायत', 'ऐप समस्या', 'DPDP / डेटा अधिकार']
      : const ['Billing / Payment', 'Service Issue', 'App Problem', 'DPDP / Data Rights'];

  @override
  void initState() {
    super.initState();
    _category = _categories.first;
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _detailCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final isHi = widget.isHi;
    final subject = _subjectCtrl.text.trim();
    final detail = _detailCtrl.text.trim();
    if (subject.length < 3) {
      setState(() => _error = isHi
          ? 'कृपया समस्या का छोटा शीर्षक लिखें।'
          : 'Please enter a short subject.');
      return;
    }
    if (detail.length < 5) {
      setState(() => _error = isHi
          ? 'कृपया अपनी शिकायत का विवरण लिखें।'
          : 'Please describe your issue briefly.');
      return;
    }
    final ticket = widget.store.createTicket(
      isGrievance: true,
      category: _category,
      subject: subject,
      initialMessage: detail,
      isHi: isHi,
    );
    HapticFeedback.mediumImpact();
    Navigator.pop(context, ticket);
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.isHi;
    final accent =
        widget.isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isHi ? 'नया ग्रीवांस टिकट दर्ज करें' : 'File Grievance Ticket',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              isHi
                  ? 'दर्ज होते ही आपको एक यूनिक टिकट नंबर (GRV-...) और सक्रिय सत्र मिलेगा।'
                  : 'Creates a unique GRV-... ticket number and active support session immediately.',
              style: const TextStyle(
                fontSize: 12.2,
                color: MarglyColors.textMuted,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories
                  .map(
                    (c) => ChoiceChip(
                      label: Text(c, style: const TextStyle(fontSize: 12)),
                      selected: c == _category,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _subjectCtrl,
              decoration: InputDecoration(
                hintText: isHi
                    ? 'उदा. ओवरचार्ज या रिफ़ंड समस्या'
                    : 'e.g. Overcharge or refund delay',
                filled: true,
                fillColor: const Color(0xFFF4F6F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _detailCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: isHi
                    ? 'अपनी पूरी समस्या लिखें...'
                    : 'Describe your grievance in detail...',
                filled: true,
                fillColor: const Color(0xFFF4F6F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(
                  fontSize: 12.2,
                  fontWeight: FontWeight.w700,
                  color: MarglyColors.danger,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SosPrimaryButton(
              label: isHi ? 'टिकट दर्ज करें' : 'Submit grievance ticket',
              icon: Icons.confirmation_number_outlined,
              color: accent,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? activeColor : MarglyColors.border,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : MarglyColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
