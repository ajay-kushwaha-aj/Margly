import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

enum DriverStage { splash, onboarding, permissions, login, home }

final driverLanguageProvider = StateProvider<AppLanguage>((ref) => AppLanguage.hi);
final driverStageProvider = StateProvider<DriverStage>((ref) => DriverStage.splash);
final driverTabIndexProvider = StateProvider<int>((ref) => 0);
final driverTabHistoryProvider = StateProvider<List<int>>((ref) => const [0]);

final driverRepositoryProvider = Provider<MarglyRepository>((ref) {
  if (MarglySupabase.isLive) {
    final repo = SupabaseMarglyRepository(
      MarglySupabase.client,
      isPartner: false,
    );
    ref.onDispose(repo.dispose);
    return repo;
  }
  final repo = MockMarglyRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final driverUserProvider = StateProvider<AppUser>((ref) {
  if (MarglySupabase.isLive) {
    final current = MarglySupabase.currentUser;
    return AppUser(
      id: current?.id ?? '',
      role: UserRole.driver,
      name: '',
      phone: current?.phone ?? '',
      isKycVerified: false,
      hasActiveFleetPlan: false,
    );
  }
  return const AppUser(
    id: 'driver-demo-01',
    role: UserRole.driver,
    name: 'Ramesh Yadav',
    phone: '+919876543210',
    isKycVerified: true,
    hasActiveFleetPlan: false,
  );
});

final activeDriverJobProvider = StreamProvider<BreakdownJob?>((ref) {
  final repo = ref.watch(driverRepositoryProvider);
  return repo.watchActiveJob();
});

final driverVehiclesProvider = StateProvider<List<Vehicle>>((ref) {
  return ref.read(driverRepositoryProvider).getVehicles();
});

final driverEmergencyContactsProvider =
    StateProvider<List<EmergencyContact>>((ref) {
  if (MarglySupabase.isLive) {
    return const [];
  }
  return const [
    EmergencyContact(
      id: 'ec-driver-1',
      name: 'Fleet Manager / Family',
      phone: '+917510066167',
      relation: EmergencyRelation.fleetManager,
    ),
  ];
});

final driverAppliedReferralProvider = StateProvider<String?>((ref) => null);
