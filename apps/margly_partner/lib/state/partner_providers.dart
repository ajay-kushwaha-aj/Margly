import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:margly_core/margly_core.dart';

enum PartnerStage { splash, login, home }

final partnerLanguageProvider = StateProvider<AppLanguage>((ref) => AppLanguage.hi);
final partnerStageProvider = StateProvider<PartnerStage>((ref) => PartnerStage.splash);
final partnerTabProvider = StateProvider<int>((ref) => 0);
final partnerOnlineProvider = StateProvider<bool>((ref) => true);
final partnerIsProProvider = StateProvider<bool>((ref) => false);
final partnerKycVerifiedProvider = StateProvider<bool>((ref) => true);

final partnerRepositoryProvider = Provider<MockMarglyRepository>((ref) {
  final repo = MockMarglyRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final incomingSosProvider = StateProvider<BreakdownJob?>((ref) => null);
final activePartnerJobProvider = StreamProvider<BreakdownJob?>((ref) {
  return ref.watch(partnerRepositoryProvider).watchActiveJob();
});
