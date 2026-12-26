import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  const cfg = PricingConfig.defaults;

  group('PricingConfig IST night surge & fleet override', () {
    test('detects IST 22:00 - 05:59 night window accurately', () {
      // 16:29 UTC == 21:59 IST -> day
      expect(cfg.isNightSurgeIst(DateTime.utc(2026, 12, 27, 16, 29)), false);
      // 16:30 UTC == 22:00 IST -> night
      expect(cfg.isNightSurgeIst(DateTime.utc(2026, 12, 27, 16, 30)), true);
      // 00:29 UTC == 05:59 IST -> night
      expect(cfg.isNightSurgeIst(DateTime.utc(2026, 12, 27, 0, 29)), true);
      // 00:30 UTC == 06:00 IST -> day
      expect(cfg.isNightSurgeIst(DateTime.utc(2026, 12, 27, 0, 30)), false);
    });

    test('fleet plan overrides emergency surge to 0', () {
      final fee = cfg.calculateEmergencyFee(
        isEmergencyRequested: true,
        hasActiveFleetPlan: true,
        timestampUtc: DateTime.utc(2026, 12, 27, 18, 0),
      );
      expect(fee, 0);
    });

    test('emergency toggle charges 299 during daytime without fleet plan', () {
      final fee = cfg.calculateEmergencyFee(
        isEmergencyRequested: true,
        hasActiveFleetPlan: false,
        timestampUtc: DateTime.utc(2026, 12, 27, 8, 0),
      );
      expect(fee, 299);
    });
  });

  group('Commission math (0% on parts, 10% free / 5% pro on labour+inspection)', () {
    test('free mechanic pays 10% on labour + inspection only', () {
      final s = cfg.summarizeQuote(
        partsTotal: 2000,
        labourTotal: 1000,
        inspectionFee: 300,
        emergencyFee: 299,
        isProMechanic: false,
      );
      // 10% of (1000 + 300) = 130 (0% on 2000 parts!)
      expect(s.commissionAmount, 130);
      expect(s.grandTotal, 3599);
      expect(s.mechanicNetPayout, 3170);
    });

    test('pro mechanic pays 5% on labour + inspection only', () {
      final s = cfg.summarizeQuote(
        partsTotal: 2000,
        labourTotal: 1000,
        inspectionFee: 300,
        emergencyFee: 0,
        isProMechanic: true,
      );
      expect(s.commissionAmount, 65);
      expect(s.mechanicNetPayout, 3235);
    });
  });

  group('Localization key parity', () {
    test('Hindi and English maps have identical keys', () {
      expect(MarglyStrings.hi.keys.toSet(), MarglyStrings.en.keys.toSet());
    });
  });
}
