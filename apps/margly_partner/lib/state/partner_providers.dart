import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

enum PartnerStage { splash, onboarding, permissions, login, home }

final partnerLanguageProvider = StateProvider<AppLanguage>((ref) => AppLanguage.hi);
final partnerStageProvider = StateProvider<PartnerStage>((ref) => PartnerStage.splash);
final partnerTabProvider = StateProvider<int>((ref) => 0);
final partnerTabHistoryProvider = StateProvider<List<int>>((ref) => const [0]);
final partnerOnlineProvider = StateProvider<bool>((ref) => true);
final partnerIsProProvider = StateProvider<bool>((ref) => false);
final partnerKycVerifiedProvider =
    StateProvider<bool>((ref) => !MarglySupabase.isLive);

final partnerRepositoryProvider = Provider<MarglyRepository>((ref) {
  if (MarglySupabase.isLive) {
    final repo = SupabaseMarglyRepository(
      MarglySupabase.client,
      isPartner: true,
    );
    ref.onDispose(repo.dispose);
    return repo;
  }
  final repo = MockMarglyRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final partnerUserProvider = StateProvider<AppUser>((ref) {
  if (MarglySupabase.isLive) {
    final current = MarglySupabase.currentUser;
    return AppUser(
      id: current?.id ?? '',
      role: UserRole.mechanic,
      name: '',
      phone: current?.phone ?? '',
      isKycVerified: false,
      hasActiveFleetPlan: false,
    );
  }
  return const AppUser(
    id: 'partner-demo-01',
    role: UserRole.mechanic,
    name: 'Rajesh Sharma',
    phone: '+917510066167',
    isKycVerified: true,
    hasActiveFleetPlan: false,
    fleetName: 'Sharma Highway Truck Care',
  );
});

final incomingSosProvider = StateProvider<BreakdownJob?>((ref) => null);
final cancelledJobAlertProvider =
    StateProvider<JobCancellationEvent?>((ref) => null);
final lastCancelledJobProvider =
    StateProvider<JobCancellationEvent?>((ref) => null);
final activePartnerJobProvider = StreamProvider<BreakdownJob?>((ref) {
  return ref.watch(partnerRepositoryProvider).watchActiveJob();
});
final partnerJobCancellationStreamProvider =
    StreamProvider<JobCancellationEvent>((ref) {
  return ref.watch(partnerRepositoryProvider).watchJobCancellations();
});

final partnerIncomingSosStreamProvider = StreamProvider<BreakdownJob?>((ref) {
  final repo = ref.watch(partnerRepositoryProvider);
  if (repo is SupabaseMarglyRepository) {
    return repo.watchIncomingSosJobs();
  }
  return const Stream<BreakdownJob?>.empty();
});

final partnerEmergencyContactsProvider =
    StateProvider<List<EmergencyContact>>((ref) {
  if (MarglySupabase.isLive) {
    return const [];
  }
  return const [
    EmergencyContact(
      id: 'ec-partner-1',
      name: 'Garage Partner / Family',
      phone: '+917510066167',
      relation: EmergencyRelation.family,
    ),
  ];
});

final partnerAppliedReferralProvider = StateProvider<String?>((ref) => null);
