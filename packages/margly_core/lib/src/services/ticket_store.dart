import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/models.dart';

/// Manages active & closed grievance/support tickets with unique `GRV-` / `TKT-`
/// numbers and live active sessions across Driver and Partner apps.
class MarglyTicketStore extends ValueNotifier<List<SupportTicket>> {
  MarglyTicketStore([List<SupportTicket> initial = const []]) : super(initial);

  static final Random _rng = Random();
  static int _seq = 100;

  /// Separate shared demo stores so Driver & Partner stay isolated in one process.
  static final MarglyTicketStore driverShared = MarglyTicketStore();
  static final MarglyTicketStore partnerShared = MarglyTicketStore();

  static MarglyTicketStore forApp({required bool isPartner}) =>
      isPartner ? partnerShared : driverShared;

  static String generateTicketNumber({required bool isGrievance}) {
    _seq += 1;
    final prefix = isGrievance ? 'GRV' : 'TKT';
    final year = DateTime.now().year;
    final rand = 1000 + _rng.nextInt(9000);
    final tail = (_seq % 100).toString().padLeft(2, '0');
    return '$prefix-$year-$rand$tail';
  }

  List<SupportTicket> get openTickets =>
      value.where((t) => t.status == TicketStatus.open).toList();

  List<SupportTicket> get closedTickets =>
      value.where((t) => t.status == TicketStatus.closed).toList();

  SupportTicket? findByNumber(String ticketNumber) {
    for (final t in value) {
      if (t.ticketNumber == ticketNumber) return t;
    }
    return null;
  }

  SupportTicket createTicket({
    required bool isGrievance,
    required String category,
    required String subject,
    required String initialMessage,
    String? linkedJobCode,
    bool isHi = true,
  }) {
    final number = generateTicketNumber(isGrievance: isGrievance);
    final now = DateTime.now();
    final ack = isHi
        ? 'आपका ${isGrievance ? "ग्रीवांस" : "सपोर्ट"} टिकट $number सक्रिय हो गया है। हमारी टीम 48 घंटे (SLA) के भीतर समाधान करेगी।'
        : 'Your ${isGrievance ? "grievance" : "support"} ticket $number is now active. Our team will resolve it within 48h SLA.';
    final ticket = SupportTicket(
      ticketNumber: number,
      isGrievance: isGrievance,
      category: category,
      subject: subject,
      linkedJobCode: linkedJobCode,
      status: TicketStatus.open,
      createdAt: now,
      messages: [
        TicketMessage(fromUser: true, text: initialMessage, sentAt: now),
        TicketMessage(fromUser: false, text: ack, sentAt: now),
      ],
    );
    value = [ticket, ...value];
    return ticket;
  }

  void addMessage(
    String ticketNumber,
    String text, {
    bool fromUser = true,
    bool autoAck = true,
    bool isHi = true,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final now = DateTime.now();
    value = value.map((t) {
      if (t.ticketNumber != ticketNumber || !t.isOpen) return t;
      final next = [
        ...t.messages,
        TicketMessage(fromUser: fromUser, text: trimmed, sentAt: now),
      ];
      if (fromUser && autoAck) {
        next.add(
          TicketMessage(
            fromUser: false,
            text: isHi
                ? 'आपका संदेश टिकट $ticketNumber में जोड़ दिया गया है। समाधान होने पर आप इस टिकट को नीचे से बंद कर सकते हैं।'
                : 'Message added to active ticket $ticketNumber. You can close this ticket below once resolved.',
            sentAt: now,
          ),
        );
      }
      return t.copyWith(messages: next);
    }).toList();
  }

  void closeTicket(
    String ticketNumber, {
    String? resolutionNote,
    bool isHi = true,
  }) {
    final now = DateTime.now();
    final note = (resolutionNote != null && resolutionNote.trim().isNotEmpty)
        ? resolutionNote.trim()
        : (isHi
            ? 'समस्या हल होने पर टिकट बंद कर दिया गया।'
            : 'Issue marked resolved and ticket closed.');
    value = value.map((t) {
      if (t.ticketNumber != ticketNumber || !t.isOpen) return t;
      return t.copyWith(
        status: TicketStatus.closed,
        closedAt: now,
        resolutionNote: note,
        messages: [
          ...t.messages,
          TicketMessage(
            fromUser: false,
            text: isHi
                ? '✅ टिकट $ticketNumber बंद कर दिया गया: $note'
                : '✅ Ticket $ticketNumber closed: $note',
            sentAt: now,
          ),
        ],
      );
    }).toList();
  }
}
