enum UserRole { driver, fleetOwner, mechanic, admin }

enum JobStatus {
  searching,
  dispatching,
  accepted,
  arrived,
  quoteSubmitted,
  quoteApproved,
  completed,
  inspectionOnly,
  cancelled,
  noMechanicFound,
}

enum JobPriority { standard, emergency }

enum QuoteItemType { parts, labour }

enum TruckType {
  mini('Mini / Pickup'),
  wheeler6('6-Wheeler'),
  wheeler10('10-Wheeler'),
  wheeler12('12-Wheeler'),
  wheeler14('14-Wheeler'),
  trailer('Trailer / Container');

  final String label;
  const TruckType(this.label);
}

enum IssueCategory {
  tyre('tyre', 'Tyre / Puncture', 'टायर / पंचर'),
  engine('engine', 'Engine', 'इंजन'),
  airBrake('air_brake', 'Air Brake', 'एयर ब्रेक'),
  battery('battery', 'Battery', 'बैटरी'),
  clutchGearbox('clutch', 'Clutch / Gearbox', 'क्लच / गियरबॉक्स'),
  electrical('electrical', 'Electrical', 'इलेक्ट्रिकल'),
  fuelEmpty('fuel', 'Diesel Empty', 'डीज़ल ख़त्म'),
  towing('towing', 'Towing', 'टोइंग');

  final String code;
  final String labelEn;
  final String labelHi;
  const IssueCategory(this.code, this.labelEn, this.labelHi);
  String label(bool isHindi) => isHindi ? labelHi : labelEn;
}

class AppUser {
  final String id;
  final UserRole role;
  final String name;
  final String phone;
  final bool isKycVerified;
  final bool hasActiveFleetPlan;
  final String? fleetName;

  const AppUser({
    required this.id,
    required this.role,
    required this.name,
    required this.phone,
    this.isKycVerified = false,
    this.hasActiveFleetPlan = false,
    this.fleetName,
  });
}

class MechanicCard {
  final String id;
  final String name;
  final String shopName;
  final String phone;
  final double rating;
  final int totalJobs;
  final bool isVerified;
  final bool isPro;
  final int baseInspectionFee;
  final double distanceKm;
  final int etaMinutes;
  final double lat;
  final double lng;

  const MechanicCard({
    required this.id,
    required this.name,
    required this.shopName,
    required this.phone,
    required this.rating,
    required this.totalJobs,
    required this.isVerified,
    required this.isPro,
    required this.baseInspectionFee,
    required this.distanceKm,
    required this.etaMinutes,
    required this.lat,
    required this.lng,
  });
}

class QuoteItem {
  final QuoteItemType type;
  final String title;
  final int quantity;
  final int unitPrice;

  const QuoteItem({
    required this.type,
    required this.title,
    this.quantity = 1,
    required this.unitPrice,
  });

  int get lineTotal => quantity * unitPrice;
}

class JobQuote {
  final String id;
  final List<QuoteItem> items;
  final int partsTotal;
  final int labourTotal;
  final int inspectionFee;
  final int emergencyFee;
  final int commissionAmount;
  final int grandTotal;
  final String status; // pending | approved | rejected
  final String? notes;

  const JobQuote({
    required this.id,
    required this.items,
    required this.partsTotal,
    required this.labourTotal,
    required this.inspectionFee,
    required this.emergencyFee,
    required this.commissionAmount,
    required this.grandTotal,
    this.status = 'pending',
    this.notes,
  });
}

class BreakdownJob {
  final String id;
  final String jobCode;
  final String trackingToken;
  final String driverName;
  final String driverPhone;
  final String truckRegistration;
  final TruckType truckType;
  final IssueCategory issue;
  final String landmarkText;
  final String highwayDirection;
  final double pickupLat;
  final double pickupLng;
  final JobPriority priority;
  final JobStatus status;
  final int currentWave;
  final int mechanicsAlerted;
  final bool hasVoiceNote;
  final int photoCount;
  final bool isPanic;
  final int inspectionFee;
  final int emergencyFee;
  final int totalAmount;
  final int commissionAmount;
  final String startOtp;
  final String endOtp;
  final MechanicCard? mechanic;
  final JobQuote? quote;
  final String? paymentMethod;
  final bool isPaid;
  final int? rating;
  final String? vehicleColor;
  final bool hasVehiclePhoto;
  final String? cancelReason;
  final DateTime createdAt;

  const BreakdownJob({
    required this.id,
    required this.jobCode,
    required this.trackingToken,
    required this.driverName,
    required this.driverPhone,
    required this.truckRegistration,
    required this.truckType,
    required this.issue,
    required this.landmarkText,
    required this.highwayDirection,
    required this.pickupLat,
    required this.pickupLng,
    required this.priority,
    required this.status,
    this.currentWave = 1,
    this.mechanicsAlerted = 0,
    this.hasVoiceNote = false,
    this.photoCount = 0,
    this.isPanic = false,
    this.inspectionFee = 300,
    this.emergencyFee = 0,
    this.totalAmount = 300,
    this.commissionAmount = 0,
    this.startOtp = '4821',
    this.endOtp = '7394',
    this.mechanic,
    this.quote,
    this.paymentMethod,
    this.isPaid = false,
    this.rating,
    this.vehicleColor,
    this.hasVehiclePhoto = false,
    this.cancelReason,
    required this.createdAt,
  });

  VehicleColorOption? get vehicleColorOption =>
      VehicleColorOption.fromCode(vehicleColor);

  /// Human-readable payment medium label for GST invoices & history cards.
  String paymentMethodLabel({bool isHi = false}) {
    final m = (paymentMethod ?? '').trim().toLowerCase();
    return switch (m) {
      'upi' => isHi ? 'UPI द्वारा भुगतान' : 'Paid via UPI',
      'cash' => isHi ? 'नकद (Cash) द्वारा भुगतान' : 'Paid via Cash',
      'credit_card' => isHi ? 'क्रेडिट कार्ड द्वारा भुगतान' : 'Paid via Credit Card',
      'debit_card' => isHi ? 'डेबिट कार्ड द्वारा भुगतान' : 'Paid via Debit Card',
      'card' => isHi ? 'कार्ड द्वारा भुगतान' : 'Paid via Card',
      'netbanking' => isHi ? 'नेटबैंकिंग द्वारा भुगतान' : 'Paid via NetBanking',
      'razorpay' => isHi ? 'Razorpay द्वारा भुगतान' : 'Paid via Razorpay',
      '' => isHi ? 'लंबित / निर्दिष्ट नहीं' : 'Pending / Not specified',
      _ => isHi ? '${paymentMethod!} द्वारा भुगतान' : 'Paid via ${paymentMethod!}',
    };
  }

  BreakdownJob copyWith({
    JobStatus? status,
    int? currentWave,
    int? mechanicsAlerted,
    bool? isPanic,
    int? inspectionFee,
    int? emergencyFee,
    int? totalAmount,
    int? commissionAmount,
    MechanicCard? mechanic,
    JobQuote? quote,
    String? paymentMethod,
    bool? isPaid,
    int? rating,
    String? cancelReason,
  }) {
    return BreakdownJob(
      id: id,
      jobCode: jobCode,
      trackingToken: trackingToken,
      driverName: driverName,
      driverPhone: driverPhone,
      truckRegistration: truckRegistration,
      truckType: truckType,
      issue: issue,
      landmarkText: landmarkText,
      highwayDirection: highwayDirection,
      pickupLat: pickupLat,
      pickupLng: pickupLng,
      priority: priority,
      status: status ?? this.status,
      currentWave: currentWave ?? this.currentWave,
      mechanicsAlerted: mechanicsAlerted ?? this.mechanicsAlerted,
      hasVoiceNote: hasVoiceNote,
      photoCount: photoCount,
      isPanic: isPanic ?? this.isPanic,
      inspectionFee: inspectionFee ?? this.inspectionFee,
      emergencyFee: emergencyFee ?? this.emergencyFee,
      totalAmount: totalAmount ?? this.totalAmount,
      commissionAmount: commissionAmount ?? this.commissionAmount,
      startOtp: startOtp,
      endOtp: endOtp,
      mechanic: mechanic ?? this.mechanic,
      quote: quote ?? this.quote,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isPaid: isPaid ?? this.isPaid,
      rating: rating ?? this.rating,
      vehicleColor: vehicleColor,
      hasVehiclePhoto: hasVehiclePhoto,
      cancelReason: cancelReason ?? this.cancelReason,
      createdAt: createdAt,
    );
  }
}

class JobCancellationEvent {
  final String jobId;
  final String jobCode;
  final String truckRegistration;
  final String driverName;
  final IssueCategory issue;
  final String reason;
  final DateTime cancelledAt;

  const JobCancellationEvent({
    required this.jobId,
    required this.jobCode,
    required this.truckRegistration,
    required this.driverName,
    required this.issue,
    required this.reason,
    required this.cancelledAt,
  });
}

enum VehicleColorOption {
  white('white', 'सफ़ेद', 'White', 0xFFF8FAFC),
  blue('blue', 'नीला', 'Blue', 0xFF1D4ED8),
  orange('orange', 'नारंगी', 'Orange', 0xFFFF5722),
  red('red', 'लाल', 'Red', 0xFFDC2626),
  yellow('yellow', 'पीला', 'Yellow', 0xFFEAB308),
  green('green', 'हरा', 'Green', 0xFF16A34A),
  silver('silver', 'ग्रे / सिल्वर', 'Grey / Silver', 0xFF94A3B8),
  black('black', 'काला', 'Black', 0xFF1E293B);

  final String code;
  final String labelHi;
  final String labelEn;
  final int colorHex;

  const VehicleColorOption(
    this.code,
    this.labelHi,
    this.labelEn,
    this.colorHex,
  );

  String label(bool isHi) => isHi ? labelHi : labelEn;

  static VehicleColorOption? fromCode(String? code) {
    if (code == null || code.trim().isEmpty) return null;
    final clean = code.trim().toLowerCase();
    for (final c in VehicleColorOption.values) {
      if (c.code == clean) return c;
    }
    return null;
  }
}

class Vehicle {
  final String id;
  final String registrationNumber;
  final TruckType truckType;
  final String brandModel;
  final String ownerName;
  final String color;
  final bool hasPhoto;
  final String? photoPath;

  const Vehicle({
    required this.id,
    required this.registrationNumber,
    required this.truckType,
    required this.brandModel,
    this.ownerName = '',
    this.color = '',
    this.hasPhoto = false,
    this.photoPath,
  });

  VehicleColorOption? get colorOption => VehicleColorOption.fromCode(color);
}

class EarningsSummary {
  final int todayInr;
  final int weekInr;
  final int completedJobs;
  final int cashCommissionDueInr;
  final bool isPro;
  final double acceptanceRatePct;
  final double ratingAvg;

  const EarningsSummary({
    required this.todayInr,
    required this.weekInr,
    required this.completedJobs,
    required this.cashCommissionDueInr,
    required this.isPro,
    required this.acceptanceRatePct,
    required this.ratingAvg,
  });
}

class LedgerEntry {
  final String jobCode;
  final String title;
  final String dateLabel;
  final int grossInr;
  final int commissionInr;
  final int netInr;
  final String paymentMode; // upi | cash | razorpay_route
  final bool isSettled;

  const LedgerEntry({
    required this.jobCode,
    required this.title,
    required this.dateLabel,
    required this.grossInr,
    required this.commissionInr,
    required this.netInr,
    required this.paymentMode,
    required this.isSettled,
  });
}

class DailyEarningBar {
  final String day;
  final int amountInr;
  const DailyEarningBar(this.day, this.amountInr);
}

/// Generates a deterministic, unique, unambiguous referral code starting with `Margly`.
abstract final class MarglyReferralCode {
  static const String prefix = 'Margly';
  static const String _alphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';

  /// Returns a unique code such as `Margly7K4MP9` derived from `userId` and `phone`.
  static String forUser({
    required String userId,
    required String phone,
  }) {
    final normalizedPhone = phone.replaceAll(RegExp(r'\D'), '');
    final seed = '${userId.trim()}|$normalizedPhone';
    // FNV-1a 32-bit hash for deterministic distribution across users.
    int hash = 0x811c9dc5;
    for (final codeUnit in seed.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    // Second pass with reversed seed to reduce collision likelihood.
    int hash2 = 0x9e3779b9;
    for (final codeUnit in seed.codeUnits.reversed) {
      hash2 ^= codeUnit;
      hash2 = (hash2 * 0x01000193) & 0xFFFFFFFF;
    }
    final buf = StringBuffer(prefix);
    int val = hash;
    for (int i = 0; i < 4; i++) {
      buf.write(_alphabet[val % _alphabet.length]);
      val = val ~/ _alphabet.length;
    }
    int val2 = hash2;
    for (int i = 0; i < 2; i++) {
      buf.write(_alphabet[val2 % _alphabet.length]);
      val2 = val2 ~/ _alphabet.length;
    }
    return buf.toString();
  }

  /// Validates that a user-entered referral code starts with `Margly` and has valid suffix length.
  static bool isValid(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.startsWith(prefix)) return false;
    final suffix = trimmed.substring(prefix.length);
    return RegExp(r'^[A-Za-z0-9]{4,10}$').hasMatch(suffix);
  }
}

class ReferralEntry {
  final String name;
  final String maskedPhone;
  final String dateLabel;
  final int rewardInr;
  final bool isCompleted;

  const ReferralEntry({
    required this.name,
    required this.maskedPhone,
    required this.dateLabel,
    required this.rewardInr,
    required this.isCompleted,
  });
}

enum EmergencyRelation {
  family('परिवार', 'Family'),
  owner('गाड़ी मालिक', 'Truck Owner'),
  fleetManager('फ़्लीट मैनेजर', 'Fleet Manager'),
  coDriver('साथी ड्राइवर', 'Co-driver'),
  friend('दोस्त', 'Friend');

  final String labelHi;
  final String labelEn;
  const EmergencyRelation(this.labelHi, this.labelEn);
  String label(bool isHi) => isHi ? labelHi : labelEn;
}

class EmergencyContact {
  final String id;
  final String name;
  final String phone;
  final EmergencyRelation relation;
  final bool fromDeviceContacts;

  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    this.relation = EmergencyRelation.family,
    this.fromDeviceContacts = false,
  });
}

enum TicketStatus { open, closed }

class TicketMessage {
  final bool fromUser;
  final String text;
  final DateTime sentAt;

  const TicketMessage({
    required this.fromUser,
    required this.text,
    required this.sentAt,
  });
}

class SupportTicket {
  final String ticketNumber;
  final bool isGrievance;
  final String category;
  final String subject;
  final String? linkedJobCode;
  final TicketStatus status;
  final DateTime createdAt;
  final DateTime? closedAt;
  final String? resolutionNote;
  final List<TicketMessage> messages;

  const SupportTicket({
    required this.ticketNumber,
    required this.isGrievance,
    required this.category,
    required this.subject,
    this.linkedJobCode,
    required this.status,
    required this.createdAt,
    this.closedAt,
    this.resolutionNote,
    this.messages = const [],
  });

  bool get isOpen => status == TicketStatus.open;

  SupportTicket copyWith({
    TicketStatus? status,
    DateTime? closedAt,
    String? resolutionNote,
    List<TicketMessage>? messages,
  }) {
    return SupportTicket(
      ticketNumber: ticketNumber,
      isGrievance: isGrievance,
      category: category,
      subject: subject,
      linkedJobCode: linkedJobCode,
      status: status ?? this.status,
      createdAt: createdAt,
      closedAt: closedAt ?? this.closedAt,
      resolutionNote: resolutionNote ?? this.resolutionNote,
      messages: messages ?? this.messages,
    );
  }
}
