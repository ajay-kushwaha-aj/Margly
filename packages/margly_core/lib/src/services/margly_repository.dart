import 'dart:async';
import 'dart:math';

import '../config/pricing_config.dart';
import '../models/models.dart';

/// Abstract repository shared between Driver & Partner apps.
/// Swap MockMarglyRepository with SupabaseMarglyRepository once live keys are configured.
abstract class MarglyRepository {
  PricingConfig get pricing;
  Stream<BreakdownJob?> watchActiveJob();
  Stream<JobCancellationEvent> watchJobCancellations();
  List<BreakdownJob> getJobHistory();
  List<Vehicle> getVehicles();
  EarningsSummary getPartnerEarnings();
  List<LedgerEntry> getPartnerLedger();
  List<DailyEarningBar> getWeeklyEarningsBars();
  void addVehicle(Vehicle vehicle);
  void removeVehicle(String vehicleId);
  Future<void> payCommissionDue();

  Future<BreakdownJob> createSosJob({
    required String driverName,
    required String driverPhone,
    required String truckRegistration,
    required TruckType truckType,
    required IssueCategory issue,
    required String landmarkText,
    required String highwayDirection,
    required double lat,
    required double lng,
    required bool isEmergency,
    required bool hasActiveFleetPlan,
    required bool hasVoiceNote,
    required int photoCount,
    String? vehicleColor,
    bool hasVehiclePhoto = false,
  });

  Future<void> triggerPanicSos(String jobId);
  Future<void> cancelJob(String jobId, {String? reason});
  Future<void> acceptIncomingJob(BreakdownJob job, {required bool isPro});
  Future<bool> verifyStartOtp(String jobId, String otp);
  Future<JobQuote> submitQuote(String jobId, List<QuoteItem> items, {required bool isPro, String? notes});
  Future<void> respondQuote(String jobId, {required bool approve});
  Future<bool> verifyEndOtp(String jobId, String otp);
  Future<void> markPaid(String jobId, String method);
  Future<void> submitRating(String jobId, int stars);
  Future<void> upgradePartnerToPro();
}

/// Interactive NH-48 Pilot Mock Repository — lets both apps run end-to-end with zero paid keys.
class MockMarglyRepository implements MarglyRepository {
  @override
  final PricingConfig pricing;

  MockMarglyRepository({this.pricing = PricingConfig.defaults});

  final _jobController = StreamController<BreakdownJob?>.broadcast();
  final _cancelController = StreamController<JobCancellationEvent>.broadcast();
  BreakdownJob? _activeJob;
  Timer? _dispatchTimer;
  bool _partnerIsPro = false;
  int _todayEarnings = 2450;
  int _completedJobs = 142;
  int _cashCommissionDue = 240;

  static const demoMechanic = MechanicCard(
    id: 'mech-sharma-01',
    name: 'Rajesh Sharma',
    shopName: 'Sharma Highway Truck Care',
    phone: '+917510066167',
    rating: 4.8,
    totalJobs: 142,
    isVerified: true,
    isPro: true,
    baseInspectionFee: 300,
    distanceKm: 8.4,
    etaMinutes: 22,
    lat: 27.9889,
    lng: 76.3820,
  );

  final List<BreakdownJob> _history = [
    BreakdownJob(
      id: 'job-hist-01',
      jobCode: 'MRG-84A21C',
      trackingToken: 'demo-track-01',
      driverName: 'Ramesh Yadav',
      driverPhone: '+919876543210',
      truckRegistration: 'HR55AB1234',
      truckType: TruckType.wheeler12,
      issue: IssueCategory.airBrake,
      landmarkText: 'Near Neemrana Flyover, KM 122',
      highwayDirection: 'Delhi → Jaipur side',
      pickupLat: 27.9881,
      pickupLng: 76.3812,
      priority: JobPriority.emergency,
      status: JobStatus.completed,
      inspectionFee: 300,
      emergencyFee: 299,
      totalAmount: 1999,
      commissionAmount: 80,
      mechanic: demoMechanic,
      isPaid: true,
      paymentMethod: 'upi',
      rating: 5,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  final List<Vehicle> _vehicles = [
    const Vehicle(
      id: 'veh-1',
      registrationNumber: 'HR55AB1234',
      truckType: TruckType.wheeler12,
      brandModel: 'Tata Prima 5530.S',
      ownerName: 'Ramesh Yadav',
      color: 'white',
      hasPhoto: true,
      photoPath: 'demo:camera',
    ),
    const Vehicle(
      id: 'veh-2',
      registrationNumber: 'RJ14GC8890',
      truckType: TruckType.wheeler14,
      brandModel: 'Ashok Leyland 4220',
      ownerName: 'Bharat Cargo Logistics',
      color: 'blue',
      hasPhoto: false,
    ),
  ];

  final List<LedgerEntry> _ledger = [
    const LedgerEntry(
      jobCode: 'MRG-84A21C',
      title: 'Air Brake Leak · 12-Wheeler',
      dateLabel: 'Today, 01:40 AM',
      grossInr: 1999,
      commissionInr: 80,
      netInr: 1919,
      paymentMode: 'upi',
      isSettled: true,
    ),
    const LedgerEntry(
      jobCode: 'MRG-77C09K',
      title: 'Tyre Burst · 14-Wheeler',
      dateLabel: 'Yesterday',
      grossInr: 1400,
      commissionInr: 140,
      netInr: 1260,
      paymentMode: 'cash',
      isSettled: false,
    ),
    const LedgerEntry(
      jobCode: 'MRG-51D44N',
      title: 'Clutch Adjustment · 10-Wheeler',
      dateLabel: '26 Dec',
      grossInr: 1000,
      commissionInr: 100,
      netInr: 900,
      paymentMode: 'cash',
      isSettled: false,
    ),
    const LedgerEntry(
      jobCode: 'MRG-62B18P',
      title: 'Battery Jumpstart · Trailer',
      dateLabel: '25 Dec',
      grossInr: 950,
      commissionInr: 95,
      netInr: 855,
      paymentMode: 'razorpay_route',
      isSettled: true,
    ),
  ];

  static BreakdownJob sampleIncomingSosJob() => BreakdownJob(
        id: 'sos-incoming-101',
        jobCode: 'MRG-9F42D1',
        trackingToken: 'live-track-demo-101',
        driverName: 'Suresh Gurjar',
        driverPhone: '+919988776655',
        truckRegistration: 'HR55CD7788',
        truckType: TruckType.wheeler12,
        issue: IssueCategory.airBrake,
        landmarkText: 'Behror Toll Plaza se 2 km pehle, NH-48',
        highwayDirection: 'Jaipur → Delhi side',
        pickupLat: 27.8902,
        pickupLng: 76.2801,
        priority: JobPriority.emergency,
        status: JobStatus.dispatching,
        currentWave: 1,
        mechanicsAlerted: 4,
        hasVoiceNote: true,
        photoCount: 2,
        inspectionFee: 300,
        emergencyFee: 299,
        totalAmount: 599,
        startOtp: '4821',
        endOtp: '7394',
        vehicleColor: 'orange',
        hasVehiclePhoto: true,
        createdAt: DateTime.now(),
      );

  @override
  Stream<BreakdownJob?> watchActiveJob() async* {
    yield _activeJob;
    yield* _jobController.stream;
  }

  @override
  Stream<JobCancellationEvent> watchJobCancellations() =>
      _cancelController.stream;

  @override
  List<BreakdownJob> getJobHistory() => List.unmodifiable(_history);

  @override
  List<Vehicle> getVehicles() => List.unmodifiable(_vehicles);

  @override
  EarningsSummary getPartnerEarnings() => EarningsSummary(
        todayInr: _todayEarnings,
        weekInr: _todayEarnings + 11400,
        completedJobs: _completedJobs,
        cashCommissionDueInr: _cashCommissionDue,
        isPro: _partnerIsPro,
        acceptanceRatePct: 92.5,
        ratingAvg: 4.8,
      );

  @override
  List<LedgerEntry> getPartnerLedger() => List.unmodifiable(_ledger);

  @override
  List<DailyEarningBar> getWeeklyEarningsBars() => [
        const DailyEarningBar('Mon', 1800),
        const DailyEarningBar('Tue', 2400),
        const DailyEarningBar('Wed', 1450),
        const DailyEarningBar('Thu', 2950),
        const DailyEarningBar('Fri', 2100),
        const DailyEarningBar('Sat', 3150),
        DailyEarningBar('Today', _todayEarnings),
      ];

  @override
  void addVehicle(Vehicle vehicle) {
    _vehicles.insert(0, vehicle);
  }

  @override
  void removeVehicle(String vehicleId) {
    _vehicles.removeWhere((v) => v.id == vehicleId);
  }

  @override
  Future<void> payCommissionDue() async {
    _cashCommissionDue = 0;
    for (var i = 0; i < _ledger.length; i++) {
      final e = _ledger[i];
      if (!e.isSettled) {
        _ledger[i] = LedgerEntry(
          jobCode: e.jobCode,
          title: e.title,
          dateLabel: e.dateLabel,
          grossInr: e.grossInr,
          commissionInr: e.commissionInr,
          netInr: e.netInr,
          paymentMode: e.paymentMode,
          isSettled: true,
        );
      }
    }
  }

  void _emit(BreakdownJob? job) {
    _activeJob = job;
    _jobController.add(job);
  }

  @override
  Future<BreakdownJob> createSosJob({
    required String driverName,
    required String driverPhone,
    required String truckRegistration,
    required TruckType truckType,
    required IssueCategory issue,
    required String landmarkText,
    required String highwayDirection,
    required double lat,
    required double lng,
    required bool isEmergency,
    required bool hasActiveFleetPlan,
    required bool hasVoiceNote,
    required int photoCount,
    String? vehicleColor,
    bool hasVehiclePhoto = false,
  }) async {
    final emergencyFee = pricing.calculateEmergencyFee(
      isEmergencyRequested: isEmergency,
      hasActiveFleetPlan: hasActiveFleetPlan,
      timestampUtc: DateTime.now().toUtc(),
    );
    final code = 'MRG-${Random().nextInt(899999) + 100000}';
    final job = BreakdownJob(
      id: 'job-${DateTime.now().millisecondsSinceEpoch}',
      jobCode: code,
      trackingToken: 'track-$code'.toLowerCase(),
      driverName: driverName,
      driverPhone: driverPhone,
      truckRegistration: truckRegistration.isEmpty ? 'HR55AB1234' : truckRegistration.toUpperCase(),
      truckType: truckType,
      issue: issue,
      landmarkText: landmarkText.isEmpty ? 'NH-48 Near Neemrana Flyover' : landmarkText,
      highwayDirection: highwayDirection,
      pickupLat: lat,
      pickupLng: lng,
      priority: emergencyFee > 0 || isEmergency ? JobPriority.emergency : JobPriority.standard,
      status: JobStatus.dispatching,
      currentWave: 1,
      mechanicsAlerted: 5,
      hasVoiceNote: hasVoiceNote,
      photoCount: photoCount,
      inspectionFee: pricing.baseInspectionFee,
      emergencyFee: emergencyFee,
      totalAmount: pricing.baseInspectionFee + emergencyFee,
      startOtp: '4821',
      endOtp: '7394',
      vehicleColor: vehicleColor,
      hasVehiclePhoto: hasVehiclePhoto,
      createdAt: DateTime.now(),
    );

    _emit(job);

    // Simulate realistic Wave 1 accept after 3 seconds for smooth interactive demo
    _dispatchTimer?.cancel();
    _dispatchTimer = Timer(const Duration(seconds: 3), () {
      if (_activeJob?.id == job.id && _activeJob?.status == JobStatus.dispatching) {
        _emit(_activeJob!.copyWith(
          status: JobStatus.accepted,
          mechanic: demoMechanic,
        ));
      }
    });

    return job;
  }

  @override
  Future<void> triggerPanicSos(String jobId) async {
    if (_activeJob?.id == jobId) {
      _emit(_activeJob!.copyWith(isPanic: true));
    }
  }

  @override
  Future<void> cancelJob(String jobId, {String? reason}) async {
    _dispatchTimer?.cancel();
    if (_activeJob?.id == jobId) {
      final job = _activeJob!;
      final isActiveCancellation = job.status != JobStatus.completed &&
          job.status != JobStatus.inspectionOnly &&
          (job.mechanic != null || (reason != null && reason.trim().isNotEmpty));
      _history.insert(
        0,
        job.copyWith(
          status: JobStatus.cancelled,
          cancelReason: reason,
        ),
      );
      _emit(null);
      if (isActiveCancellation) {
        _cancelController.add(
          JobCancellationEvent(
            jobId: job.id,
            jobCode: job.jobCode,
            truckRegistration: job.truckRegistration,
            driverName: job.driverName,
            issue: job.issue,
            reason: (reason != null && reason.trim().isNotEmpty)
                ? reason.trim()
                : 'Cancelled by driver',
            cancelledAt: DateTime.now(),
          ),
        );
      }
    }
  }

  @override
  Future<void> acceptIncomingJob(BreakdownJob job, {required bool isPro}) async {
    _emit(job.copyWith(
      status: JobStatus.accepted,
      mechanic: MechanicCard(
        id: demoMechanic.id,
        name: demoMechanic.name,
        shopName: demoMechanic.shopName,
        phone: demoMechanic.phone,
        rating: demoMechanic.rating,
        totalJobs: _completedJobs,
        isVerified: true,
        isPro: isPro,
        baseInspectionFee: pricing.baseInspectionFee,
        distanceKm: 6.2,
        etaMinutes: 16,
        lat: demoMechanic.lat,
        lng: demoMechanic.lng,
      ),
    ));
  }

  @override
  Future<bool> verifyStartOtp(String jobId, String otp) async {
    if (_activeJob == null || _activeJob!.id != jobId) return false;
    if (otp.trim() != _activeJob!.startOtp) return false;
    _emit(_activeJob!.copyWith(status: JobStatus.arrived));
    return true;
  }

  @override
  Future<JobQuote> submitQuote(
    String jobId,
    List<QuoteItem> items, {
    required bool isPro,
    String? notes,
  }) async {
    final partsTotal = items.where((i) => i.type == QuoteItemType.parts).fold<int>(0, (s, i) => s + i.lineTotal);
    final labourTotal = items.where((i) => i.type == QuoteItemType.labour).fold<int>(0, (s, i) => s + i.lineTotal);
    final summary = pricing.summarizeQuote(
      partsTotal: partsTotal,
      labourTotal: labourTotal,
      inspectionFee: _activeJob?.inspectionFee ?? pricing.baseInspectionFee,
      emergencyFee: _activeJob?.emergencyFee ?? 0,
      isProMechanic: isPro,
    );

    final quote = JobQuote(
      id: 'qt-${DateTime.now().millisecondsSinceEpoch}',
      items: items,
      partsTotal: summary.partsTotal,
      labourTotal: summary.labourTotal,
      inspectionFee: summary.inspectionFee,
      emergencyFee: summary.emergencyFee,
      commissionAmount: summary.commissionAmount,
      grandTotal: summary.grandTotal,
      notes: notes,
    );

    if (_activeJob?.id == jobId) {
      _emit(_activeJob!.copyWith(
        status: JobStatus.quoteSubmitted,
        quote: quote,
        totalAmount: quote.grandTotal,
        commissionAmount: quote.commissionAmount,
      ));
    }
    return quote;
  }

  @override
  Future<void> respondQuote(String jobId, {required bool approve}) async {
    if (_activeJob?.id != jobId) return;
    if (approve) {
      _emit(_activeJob!.copyWith(status: JobStatus.quoteApproved));
    } else {
      final inspOnly = _activeJob!.inspectionFee + _activeJob!.emergencyFee;
      _emit(_activeJob!.copyWith(
        status: JobStatus.inspectionOnly,
        totalAmount: inspOnly,
      ));
    }
  }

  @override
  Future<bool> verifyEndOtp(String jobId, String otp) async {
    if (_activeJob == null || _activeJob!.id != jobId) return false;
    if (otp.trim() != _activeJob!.endOtp) return false;
    _todayEarnings += _activeJob!.totalAmount - _activeJob!.commissionAmount;
    _completedJobs += 1;
    _ledger.insert(
      0,
      LedgerEntry(
        jobCode: _activeJob!.jobCode,
        title: '${_activeJob!.issue.labelEn} · ${_activeJob!.truckType.label}',
        dateLabel: 'Just now',
        grossInr: _activeJob!.totalAmount,
        commissionInr: _activeJob!.commissionAmount,
        netInr: _activeJob!.totalAmount - _activeJob!.commissionAmount,
        paymentMode: 'upi',
        isSettled: true,
      ),
    );
    _emit(_activeJob!.copyWith(status: JobStatus.completed));
    return true;
  }

  @override
  Future<void> markPaid(String jobId, String method) async {
    if (_activeJob?.id != jobId) return;
    _emit(_activeJob!.copyWith(paymentMethod: method, isPaid: true));
  }

  @override
  Future<void> submitRating(String jobId, int stars) async {
    if (_activeJob?.id != jobId) return;
    final done = _activeJob!.copyWith(rating: stars);
    _history.insert(0, done);
    _emit(done);
  }

  @override
  Future<void> upgradePartnerToPro() async {
    _partnerIsPro = true;
  }

  void dispose() {
    _dispatchTimer?.cancel();
    _jobController.close();
    _cancelController.close();
  }
}
