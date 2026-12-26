import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

enum DriverStage { splash, login, home }

final driverLanguageProvider = StateProvider<AppLanguage>((ref) => AppLanguage.hi);
final driverStageProvider = StateProvider<DriverStage>((ref) => DriverStage.splash);
final driverTabIndexProvider = StateProvider<int>((ref) => 0);

final driverRepositoryProvider = Provider<MockMarglyRepository>((ref) {
  final repo = MockMarglyRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final driverUserProvider = StateProvider<AppUser>((ref) {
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
