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
    required this.createdAt,
  });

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
      createdAt: createdAt,
    );
  }
}

class Vehicle {
  final String id;
  final String registrationNumber;
  final TruckType truckType;
  final String brandModel;

  const Vehicle({
    required this.id,
    required this.registrationNumber,
    required this.truckType,
    required this.brandModel,
  });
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
