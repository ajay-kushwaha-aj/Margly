/// Single Source of Truth for Margly pricing & monetization defaults.
/// Mirrors `public.app_config` in Supabase so updates remain consistent.
class PricingConfig {
  final int baseInspectionFee;
  final int emergencySurgeFee;
  final int nightStartHourIst;
  final int nightEndHourIst;
  final int commissionFreePct;
  final int commissionProPct;
  final int commissionPartsPct;
  final int mechanicProMonthlyInr;
  final int fleetTruckMonthlyInr;
  final List<int> waveRadiiKm;
  final int cashCommissionBlockLimitInr;
  final String nhaiHelpline;

  const PricingConfig({
    this.baseInspectionFee = 300,
    this.emergencySurgeFee = 299,
    this.nightStartHourIst = 22,
    this.nightEndHourIst = 6,
    this.commissionFreePct = 10,
    this.commissionProPct = 5,
    this.commissionPartsPct = 0,
    this.mechanicProMonthlyInr = 399,
    this.fleetTruckMonthlyInr = 199,
    this.waveRadiiKm = const [15, 35, 60],
    this.cashCommissionBlockLimitInr = 1000,
    this.nhaiHelpline = '1033',
  });

  static const defaults = PricingConfig();

  /// Checks whether [utcTime] falls inside the IST night surge window (22:00-06:00).
  bool isNightSurgeIst(DateTime utcTime) {
    final ist = utcTime.toUtc().add(const Duration(hours: 5, minutes: 30));
    final hour = ist.hour;
    if (nightStartHourIst > nightEndHourIst) {
      return hour >= nightStartHourIst || hour < nightEndHourIst;
    }
    return hour >= nightStartHourIst && hour < nightEndHourIst;
  }

  /// Calculates Emergency/Night surge fee (always 0 for active fleet plan).
  int calculateEmergencyFee({
    required bool isEmergencyRequested,
    required bool hasActiveFleetPlan,
    required DateTime timestampUtc,
  }) {
    if (hasActiveFleetPlan) return 0;
    if (isEmergencyRequested || isNightSurgeIst(timestampUtc)) {
      return emergencySurgeFee;
    }
    return 0;
  }

  /// Commission applies ONLY to labour + inspection (0% on spare parts).
  int calculateCommission({
    required int labourAmount,
    required int inspectionFee,
    required bool isProMechanic,
    int partsAmount = 0,
  }) {
    final rate = isProMechanic ? commissionProPct : commissionFreePct;
    final serviceComm = ((labourAmount + inspectionFee) * rate) / 100.0;
    final partsComm = (partsAmount * commissionPartsPct) / 100.0;
    return (serviceComm + partsComm).round();
  }

  QuoteSummary summarizeQuote({
    required int partsTotal,
    required int labourTotal,
    required int inspectionFee,
    required int emergencyFee,
    required bool isProMechanic,
  }) {
    final commission = calculateCommission(
      labourAmount: labourTotal,
      inspectionFee: inspectionFee,
      partsAmount: partsTotal,
      isProMechanic: isProMechanic,
    );
    final grandTotal = partsTotal + labourTotal + inspectionFee + emergencyFee;
    final mechanicNet = partsTotal + labourTotal + inspectionFee - commission;
    return QuoteSummary(
      partsTotal: partsTotal,
      labourTotal: labourTotal,
      inspectionFee: inspectionFee,
      emergencyFee: emergencyFee,
      commissionRatePct: isProMechanic ? commissionProPct : commissionFreePct,
      commissionAmount: commission,
      grandTotal: grandTotal,
      mechanicNetPayout: mechanicNet,
    );
  }
}

class QuoteSummary {
  final int partsTotal;
  final int labourTotal;
  final int inspectionFee;
  final int emergencyFee;
  final int commissionRatePct;
  final int commissionAmount;
  final int grandTotal;
  final int mechanicNetPayout;

  const QuoteSummary({
    required this.partsTotal,
    required this.labourTotal,
    required this.inspectionFee,
    required this.emergencyFee,
    required this.commissionRatePct,
    required this.commissionAmount,
    required this.grandTotal,
    required this.mechanicNetPayout,
  });
}
