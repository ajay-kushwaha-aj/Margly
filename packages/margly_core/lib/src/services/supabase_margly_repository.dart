import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/pricing_config.dart';
import '../models/models.dart';
import 'margly_repository.dart';

/// Live Supabase-backed repository shared by Margly Driver & Partner apps.
/// Uses atomic PostgreSQL RPCs (`create_sos_job`, `accept_job_atomic`,
/// `complete_job_atomic`, `cancel_job_atomic`) and Supabase Realtime
/// (`postgres_changes`) so Driver, Partner, and Admin stay synchronized live.
class SupabaseMarglyRepository implements MarglyRepository {
  @override
  final PricingConfig pricing;

  final SupabaseClient _client;
  final bool isPartner;

  final _jobController = StreamController<BreakdownJob?>.broadcast();
  final _incomingSosController = StreamController<BreakdownJob?>.broadcast();
  final _cancelController = StreamController<JobCancellationEvent>.broadcast();

  RealtimeChannel? _jobsChannel;
  StreamSubscription<AuthState>? _authSub;
  BreakdownJob? _activeJob;
  List<BreakdownJob> _historyCache = const [];
  List<Vehicle> _vehiclesCache = const [];
  bool _partnerIsAvailable = true;
  bool _partnerIsPro = false;
  int _partnerCashDueInr = 0;
  double _partnerRatingAvg = 5.0;

  SupabaseMarglyRepository(
    this._client, {
    this.pricing = PricingConfig.defaults,
    this.isPartner = false,
  }) {
    _subscribeRealtime();
    _authSub = _client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedIn ||
          data.event == AuthChangeEvent.tokenRefreshed) {
        unawaited(_refreshInitialState());
      } else if (data.event == AuthChangeEvent.signedOut) {
        _activeJob = null;
        _historyCache = const [];
        _vehiclesCache = const [];
        _jobController.add(null);
        _incomingSosController.add(null);
      }
    });
    unawaited(_refreshInitialState());
  }

  /// Manually refreshes active jobs, vehicles, and open SOS alerts after login.
  Future<void> refreshSessionData() => _refreshInitialState();

  String? get _uid => _client.auth.currentUser?.id;

  void _subscribeRealtime() {
    final channelName =
        isPartner ? 'margly-partner-jobs-rt' : 'margly-driver-jobs-rt';
    _jobsChannel = _client
        .channel(channelName)
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'jobs',
          callback: (payload) {
            unawaited(_handleJobChange(payload));
          },
        )
        .subscribe();
  }

  Future<void> _refreshInitialState() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      if (isPartner) {
        try {
          final mRow = await _client
              .from('mechanics')
              .select('subscription_tier, cash_commission_due_inr, rating_avg, is_online, availability_status')
              .eq('user_id', uid)
              .maybeSingle();
          if (mRow != null) {
            _partnerIsPro = mRow['subscription_tier'] == 'pro';
            _partnerCashDueInr =
                (mRow['cash_commission_due_inr'] as num?)?.toInt() ?? 0;
            _partnerRatingAvg =
                (mRow['rating_avg'] as num?)?.toDouble() ?? 5.0;
            _partnerIsAvailable = mRow['is_online'] == true &&
                mRow['availability_status'] == 'available';
          }
        } catch (_) {}
      }

      // Load driver's vehicles if present
      final vehRows = await _client
          .from('vehicles')
          .select()
          .eq('owner_id', uid)
          .order('created_at', ascending: false);
      _vehiclesCache = vehRows.map<Vehicle>(_vehicleFromRow).toList();

      // Load active job for driver or assigned mechanic
      final jobQuery = _client
          .from('jobs')
          .select()
          .inFilter('status', [
            'searching',
            'dispatching',
            'accepted',
            'arrived',
            'quote_submitted',
            'quote_approved',
          ]);
      final activeRows = isPartner
          ? await jobQuery.eq('mechanic_id', uid).limit(1)
          : await jobQuery.eq('driver_id', uid).limit(1);

      if (activeRows.isNotEmpty) {
        final job = await _hydrateJob(activeRows.first);
        _activeJob = job;
        _partnerIsAvailable = false;
        _jobController.add(job);
      } else if (isPartner && _partnerIsAvailable) {
        // Surface any already-waiting searching SOS job immediately after login.
        final openRows = await _client
            .from('jobs')
            .select()
            .inFilter('status', ['searching', 'dispatching'])
            .isFilter('mechanic_id', null)
            .order('created_at', ascending: false)
            .limit(1);
        if (openRows.isNotEmpty) {
          final incoming = await _hydrateJob(openRows.first);
          _incomingSosController.add(incoming);
        }
      }

      // Load completed/cancelled history
      final histRows = isPartner
          ? await _client
              .from('jobs')
              .select()
              .eq('mechanic_id', uid)
              .order('created_at', ascending: false)
              .limit(20)
          : await _client
              .from('jobs')
              .select()
              .eq('driver_id', uid)
              .order('created_at', ascending: false)
              .limit(20);
      _historyCache = histRows.map<BreakdownJob>(_jobFromRowBasic).toList();
    } catch (e) {
      debugPrint('[SupabaseMarglyRepository] initial refresh failed: $e');
    }
  }

  Future<void> _handleJobChange(PostgresChangePayload payload) async {
    final uid = _uid;
    final row = payload.newRecord;
    if (row.isEmpty) return;

    final status = (row['status'] ?? '').toString();
    final driverId = row['driver_id']?.toString();
    final mechanicId = row['mechanic_id']?.toString();
    final jobId = row['id']?.toString() ?? '';

    if (isPartner) {
      // Zero-distraction rule: ONLY show incoming SOS when partner is `available`
      if ((status == 'searching' || status == 'dispatching') &&
          mechanicId == null &&
          _activeJob == null &&
          _partnerIsAvailable) {
        final incoming = await _hydrateJob(row);
        _incomingSosController.add(incoming);
        return;
      }

      // Cancellation alert when driver cancels partner's active job
      if (status == 'cancelled' &&
          _activeJob != null &&
          _activeJob!.id == jobId) {
        final cancelled = _activeJob!;
        _activeJob = null;
        _partnerIsAvailable = true;
        _jobController.add(null);
        _incomingSosController.add(null);
        _cancelController.add(
          JobCancellationEvent(
            jobId: cancelled.id,
            jobCode: cancelled.jobCode,
            truckRegistration: cancelled.truckRegistration,
            driverName: cancelled.driverName,
            issue: cancelled.issue,
            reason: (row['cancel_reason'] ?? 'Cancelled by driver').toString(),
            cancelledAt: DateTime.now(),
          ),
        );
        return;
      }

      if (uid != null && mechanicId == uid) {
        final updated = await _hydrateJob(row);
        _activeJob = status == 'completed' || status == 'cancelled' ? null : updated;
        _partnerIsAvailable = _activeJob == null;
        _jobController.add(_activeJob);
      }
      return;
    }

    // Driver Realtime updates
    if (uid != null && driverId == uid) {
      if (status == 'cancelled' || status == 'completed') {
        final updated = await _hydrateJob(row);
        _historyCache = [updated, ..._historyCache.where((j) => j.id != updated.id)];
        _activeJob = status == 'completed' ? updated : null;
        _jobController.add(_activeJob);
      } else {
        final updated = await _hydrateJob(row);
        _activeJob = updated;
        _jobController.add(updated);
      }
    }
  }

  /// Live stream of incoming SOS jobs for Partner App (respects Busy Lock).
  Stream<BreakdownJob?> watchIncomingSosJobs() => _incomingSosController.stream;

  /// Updates mechanic online/available state via `set_mechanic_availability` RPC.
  Future<bool> setAvailability(bool online) async {
    try {
      final res = await _client.rpc(
        'set_mechanic_availability',
        params: {'p_online': online},
      );
      if (res is Map && res['ok'] == true) {
        _partnerIsAvailable = res['availability_status'] == 'available';
        if (!_partnerIsAvailable) {
          _incomingSosController.add(null);
        }
        return true;
      }
    } catch (e) {
      debugPrint('[SupabaseMarglyRepository] setAvailability error: $e');
    }
    return false;
  }

  @override
  Stream<BreakdownJob?> watchActiveJob() async* {
    yield _activeJob;
    yield* _jobController.stream;
  }

  @override
  Stream<JobCancellationEvent> watchJobCancellations() =>
      _cancelController.stream;

  @override
  List<BreakdownJob> getJobHistory() => List.unmodifiable(_historyCache);

  @override
  List<Vehicle> getVehicles() => List.unmodifiable(_vehiclesCache);

  @override
  EarningsSummary getPartnerEarnings() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekStart = todayStart.subtract(const Duration(days: 6));
    final completed = _historyCache.where((j) => j.status == JobStatus.completed).toList();
    var todayInr = 0;
    var weekInr = 0;
    for (final j in completed) {
      final net = j.totalAmount - j.commissionAmount;
      if (!j.createdAt.isBefore(todayStart)) todayInr += net;
      if (!j.createdAt.isBefore(weekStart)) weekInr += net;
    }
    return EarningsSummary(
      todayInr: todayInr,
      weekInr: weekInr,
      completedJobs: completed.length,
      cashCommissionDueInr: _partnerCashDueInr,
      isPro: _partnerIsPro,
      acceptanceRatePct: 100,
      ratingAvg: _partnerRatingAvg,
    );
  }

  @override
  List<LedgerEntry> getPartnerLedger() {
    return _historyCache
        .where((j) => j.status == JobStatus.completed)
        .map((j) => LedgerEntry(
              jobCode: j.jobCode,
              title: '${j.truckRegistration} • ${j.issue.code}',
              dateLabel:
                  '${j.createdAt.day.toString().padLeft(2, '0')}/${j.createdAt.month.toString().padLeft(2, '0')}',
              grossInr: j.totalAmount,
              commissionInr: j.commissionAmount,
              netInr: j.totalAmount - j.commissionAmount,
              paymentMode: j.paymentMethod ?? 'upi',
              isSettled: j.isPaid || (j.paymentMethod ?? 'upi') != 'cash',
            ))
        .toList();
  }

  @override
  List<DailyEarningBar> getWeeklyEarningsBars() {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final bars = <DailyEarningBar>[];
    for (var i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final nextDay = day.add(const Duration(days: 1));
      var sum = 0;
      for (final j in _historyCache) {
        if (j.status == JobStatus.completed &&
            !j.createdAt.isBefore(day) &&
            j.createdAt.isBefore(nextDay)) {
          sum += j.totalAmount - j.commissionAmount;
        }
      }
      bars.add(DailyEarningBar(i == 0 ? 'Today' : names[day.weekday - 1], sum));
    }
    return bars;
  }

  @override
  void addVehicle(Vehicle vehicle) {
    _vehiclesCache = [vehicle, ..._vehiclesCache];
    final uid = _uid;
    if (uid != null) {
      unawaited(
        _client.from('vehicles').insert({
          'owner_id': uid,
          'registration_number': vehicle.registrationNumber.toUpperCase(),
          'truck_type': vehicle.truckType.label,
          'brand_model': vehicle.brandModel,
        }).then((_) {}, onError: (e) {
          debugPrint('[SupabaseMarglyRepository] addVehicle error: $e');
        }),
      );
    }
  }

  @override
  void removeVehicle(String vehicleId) {
    _vehiclesCache = _vehiclesCache.where((v) => v.id != vehicleId).toList();
    unawaited(
      _client.from('vehicles').delete().eq('id', vehicleId).then((_) {}, onError: (e) {
        debugPrint('[SupabaseMarglyRepository] removeVehicle error: $e');
      }),
    );
  }

  @override
  Future<void> payCommissionDue() async {
    // Handled via Razorpay Edge Function webhook in live mode.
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
    final uid = _uid;
    if (uid == null) {
      throw StateError('Please sign in with your mobile OTP before sending SOS.');
    }

    final res = await _client.rpc(
      'create_sos_job',
      params: {
        'p_driver_id': uid,
        'p_lat': lat,
        'p_lng': lng,
        'p_truck_type': truckType.label,
        'p_issue': issue.code,
        'p_priority': isEmergency ? 'emergency' : 'standard',
        'p_landmark': '$landmarkText ($highwayDirection)',
        'p_truck_registration': truckRegistration,
      },
    );

    final map = Map<String, dynamic>.from(res as Map);
    final job = BreakdownJob(
      id: (map['job_id'] ?? '').toString(),
      jobCode: (map['job_code'] ?? 'MRG-LIVE').toString(),
      trackingToken: (map['tracking_token'] ?? '').toString(),
      driverName: driverName,
      driverPhone: driverPhone,
      truckRegistration: truckRegistration,
      truckType: truckType,
      issue: issue,
      landmarkText: landmarkText,
      highwayDirection: highwayDirection,
      pickupLat: lat,
      pickupLng: lng,
      priority: isEmergency ? JobPriority.emergency : JobPriority.standard,
      status: _parseStatus(map['status']?.toString()),
      inspectionFee: (map['inspection_fee'] as num?)?.toInt() ?? pricing.baseInspectionFee,
      emergencyFee: (map['emergency_fee'] as num?)?.toInt() ?? 0,
      totalAmount: (map['total_amount'] as num?)?.toInt() ?? pricing.baseInspectionFee,
      startOtp: map['start_otp']?.toString() ?? '',
      endOtp: map['end_otp']?.toString() ?? '',
      hasVoiceNote: hasVoiceNote,
      photoCount: photoCount,
      vehicleColor: vehicleColor,
      hasVehiclePhoto: hasVehiclePhoto,
      createdAt: DateTime.now(),
    );

    _activeJob = job;
    _jobController.add(job);
    return job;
  }

  @override
  Future<void> triggerPanicSos(String jobId) async {
    await _client.from('jobs').update({'is_panic': true}).eq('id', jobId);
    if (_activeJob?.id == jobId) {
      _activeJob = _activeJob!.copyWith(isPanic: true);
      _jobController.add(_activeJob);
    }
  }

  @override
  Future<void> cancelJob(String jobId, {String? reason}) async {
    final uid = _uid;
    if (uid == null) return;
    await _client.rpc(
      'cancel_job_atomic',
      params: {
        'p_job_id': jobId,
        'p_user_id': uid,
        'p_reason': reason ?? 'user_cancelled',
      },
    );
    _activeJob = null;
    _partnerIsAvailable = true;
    _jobController.add(null);
  }

  @override
  Future<void> acceptIncomingJob(BreakdownJob job, {required bool isPro}) async {
    final uid = _uid;
    if (uid == null) {
      throw StateError('Please sign in first.');
    }
    final res = await _client.rpc(
      'accept_job_atomic',
      params: {'p_job_id': job.id, 'p_mechanic_id': uid},
    );
    final map = Map<String, dynamic>.from(res as Map);
    if (map['ok'] != true) {
      throw StateError(
        (map['message'] ?? 'Job already accepted by another mechanic.').toString(),
      );
    }
    _partnerIsAvailable = false;
    _incomingSosController.add(null);
    _activeJob = job.copyWith(status: JobStatus.accepted);
    _jobController.add(_activeJob);
  }

  @override
  Future<bool> verifyStartOtp(String jobId, String otp) async {
    final res = await _client.rpc(
      'verify_start_otp',
      params: {'p_job_id': jobId, 'p_otp': otp.trim()},
    );
    final ok = res is Map && res['ok'] == true;
    if (ok && _activeJob?.id == jobId) {
      _activeJob = _activeJob!.copyWith(status: JobStatus.arrived);
      _jobController.add(_activeJob);
    }
    return ok;
  }

  @override
  Future<JobQuote> submitQuote(
    String jobId,
    List<QuoteItem> items, {
    required bool isPro,
    String? notes,
  }) async {
    final payload = items
        .map((i) => {
              'item_type': i.type == QuoteItemType.parts ? 'parts' : 'labour',
              'title': i.title,
              'quantity': i.quantity,
              'unit_price': i.unitPrice,
            })
        .toList();
    final res = await _client.rpc(
      'submit_quote',
      params: {'p_job_id': jobId, 'p_items': payload, 'p_notes': notes},
    );
    final m = Map<String, dynamic>.from(res as Map);
    return JobQuote(
      id: (m['quote_id'] ?? '').toString(),
      items: items,
      partsTotal: (m['parts_total'] as num?)?.toInt() ?? 0,
      labourTotal: (m['labour_total'] as num?)?.toInt() ?? 0,
      inspectionFee: _activeJob?.inspectionFee ?? pricing.baseInspectionFee,
      emergencyFee: _activeJob?.emergencyFee ?? 0,
      commissionAmount: (m['commission'] as num?)?.toInt() ?? 0,
      grandTotal: (m['grand_total'] as num?)?.toInt() ?? 0,
      notes: notes,
    );
  }

  @override
  Future<void> respondQuote(String jobId, {required bool approve}) async {
    final qRow = await _client
        .from('quotes')
        .select('id')
        .eq('job_id', jobId)
        .eq('status', 'pending')
        .order('version', ascending: false)
        .limit(1)
        .maybeSingle();
    if (qRow != null) {
      await _client.rpc(
        'respond_quote',
        params: {'p_quote_id': qRow['id'], 'p_approve': approve},
      );
    }
  }

  @override
  Future<bool> verifyEndOtp(String jobId, String otp) async {
    final uid = _uid;
    if (uid == null) return false;
    final res = await _client.rpc(
      'complete_job_atomic',
      params: {
        'p_job_id': jobId,
        'p_mechanic_id': uid,
        'p_end_otp': otp.trim(),
      },
    );
    final ok = res is Map && res['ok'] == true;
    if (ok) {
      _partnerIsAvailable = true;
      _activeJob = _activeJob?.copyWith(status: JobStatus.completed);
      _jobController.add(_activeJob);
    }
    return ok;
  }

  @override
  Future<void> markPaid(String jobId, String method) async {
    await _client.from('jobs').update({
      'payment_method': method,
      'payment_status': 'paid',
    }).eq('id', jobId);
  }

  @override
  Future<void> submitRating(String jobId, int stars) async {
    final uid = _uid;
    final mechId = _activeJob?.mechanic?.id;
    if (uid == null || mechId == null) return;
    await _client.from('reviews').insert({
      'job_id': jobId,
      'from_user_id': uid,
      'to_user_id': mechId,
      'rating': stars,
    });
  }

  @override
  Future<void> upgradePartnerToPro() async {
    _partnerIsPro = true;
  }

  Future<BreakdownJob> _hydrateJob(Map<String, dynamic> row) async {
    var base = _jobFromRowBasic(row);
    final driverId = row['driver_id']?.toString();
    if (isPartner && driverId != null && driverId.isNotEmpty) {
      try {
        final dRow = await _client
            .from('users')
            .select('name, phone')
            .eq('id', driverId)
            .maybeSingle();
        if (dRow != null) {
          base = BreakdownJob(
            id: base.id,
            jobCode: base.jobCode,
            trackingToken: base.trackingToken,
            driverName: (dRow['name'] ?? 'Driver').toString(),
            driverPhone: (dRow['phone'] ?? '').toString(),
            truckRegistration: base.truckRegistration,
            truckType: base.truckType,
            issue: base.issue,
            landmarkText: base.landmarkText,
            highwayDirection: base.highwayDirection,
            pickupLat: base.pickupLat,
            pickupLng: base.pickupLng,
            priority: base.priority,
            status: base.status,
            inspectionFee: base.inspectionFee,
            emergencyFee: base.emergencyFee,
            totalAmount: base.totalAmount,
            commissionAmount: base.commissionAmount,
            isPaid: base.isPaid,
            paymentMethod: base.paymentMethod,
            cancelReason: base.cancelReason,
            createdAt: base.createdAt,
          );
        }
      } catch (_) {}
    }
    final mechId = row['mechanic_id']?.toString();
    MechanicCard? mech;
    if (mechId != null && mechId.isNotEmpty) {
      try {
        final mRow = await _client
            .from('mechanics')
            .select('user_id, shop_name, rating_avg, total_jobs, subscription_tier, base_inspection_fee')
            .eq('user_id', mechId)
            .maybeSingle();
        final uRow = await _client
            .from('users')
            .select('name, phone, kyc_status')
            .eq('id', mechId)
            .maybeSingle();
        if (mRow != null && uRow != null) {
          mech = MechanicCard(
            id: mechId,
            name: (uRow['name'] ?? 'Mechanic').toString(),
            shopName: (mRow['shop_name'] ?? '').toString(),
            phone: (uRow['phone'] ?? '').toString(),
            rating: (mRow['rating_avg'] as num?)?.toDouble() ?? 4.8,
            totalJobs: (mRow['total_jobs'] as num?)?.toInt() ?? 0,
            isVerified: uRow['kyc_status'] == 'verified',
            isPro: mRow['subscription_tier'] == 'pro',
            baseInspectionFee: (mRow['base_inspection_fee'] as num?)?.toInt() ?? 300,
            distanceKm: (row['distance_km'] as num?)?.toDouble() ?? 0,
            etaMinutes: (row['eta_minutes'] as num?)?.toInt() ?? 15,
            lat: 27.9889,
            lng: 76.3820,
          );
        }
      } catch (_) {}
    }
    return base.copyWith(mechanic: mech);
  }

  BreakdownJob _jobFromRowBasic(Map<String, dynamic> row) {
    final issueCode = (row['issue_category'] ?? 'tyre').toString();
    final issue = IssueCategory.values.firstWhere(
      (e) => e.code == issueCode,
      orElse: () => IssueCategory.tyre,
    );
    return BreakdownJob(
      id: (row['id'] ?? '').toString(),
      jobCode: (row['job_code'] ?? '').toString(),
      trackingToken: (row['tracking_token'] ?? '').toString(),
      driverName: 'Driver',
      driverPhone: '',
      truckRegistration: (row['truck_registration'] ?? '').toString(),
      truckType: TruckType.wheeler12,
      issue: issue,
      landmarkText: (row['landmark_text'] ?? '').toString(),
      highwayDirection: (row['highway_direction'] ?? 'NH-48').toString(),
      pickupLat: (row['pickup_lat'] as num?)?.toDouble() ?? 27.9881,
      pickupLng: (row['pickup_lng'] as num?)?.toDouble() ?? 76.3812,
      priority: row['priority'] == 'emergency'
          ? JobPriority.emergency
          : JobPriority.standard,
      status: _parseStatus(row['status']?.toString()),
      inspectionFee: (row['inspection_fee'] as num?)?.toInt() ?? pricing.baseInspectionFee,
      emergencyFee: (row['emergency_fee'] as num?)?.toInt() ?? 0,
      totalAmount: (row['total_amount'] as num?)?.toInt() ?? 0,
      commissionAmount: (row['commission_amount'] as num?)?.toInt() ?? 0,
      isPaid: row['payment_status'] == 'paid',
      paymentMethod: row['payment_method']?.toString(),
      cancelReason: row['cancel_reason']?.toString(),
      createdAt: DateTime.tryParse((row['created_at'] ?? '').toString()) ?? DateTime.now(),
    );
  }

  Vehicle _vehicleFromRow(Map<String, dynamic> row) {
    final typeLabel = (row['truck_type'] ?? '').toString();
    final t = TruckType.values.firstWhere(
      (e) => e.label == typeLabel,
      orElse: () => TruckType.wheeler12,
    );
    return Vehicle(
      id: (row['id'] ?? '').toString(),
      registrationNumber: (row['registration_number'] ?? '').toString(),
      truckType: t,
      brandModel: (row['brand_model'] ?? '').toString(),
    );
  }

  JobStatus _parseStatus(String? raw) => switch (raw) {
        'searching' => JobStatus.searching,
        'dispatching' => JobStatus.dispatching,
        'accepted' => JobStatus.accepted,
        'arrived' => JobStatus.arrived,
        'quote_submitted' => JobStatus.quoteSubmitted,
        'quote_approved' => JobStatus.quoteApproved,
        'completed' => JobStatus.completed,
        'inspection_only' => JobStatus.inspectionOnly,
        'cancelled' => JobStatus.cancelled,
        'no_mechanic_found' => JobStatus.noMechanicFound,
        _ => JobStatus.searching,
      };

  void dispose() {
    _authSub?.cancel();
    _jobsChannel?.unsubscribe();
    _jobController.close();
    _incomingSosController.close();
    _cancelController.close();
  }
}

