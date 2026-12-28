import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  test('OtpRateLimiter.strict enforces 3/15m window and 5-fail 30m lockout', () {
    final t0 = DateTime(2026, 12, 28, 12, 0);
    final limiter = OtpRateLimiter.strict();

    expect(limiter.canAttemptWindow(t0), isTrue);
    expect(limiter.recordFailure(t0), isFalse);
    expect(limiter.recordFailure(t0.add(const Duration(minutes: 1))), isFalse);
    expect(limiter.recordFailure(t0.add(const Duration(minutes: 2))), isFalse);
    expect(limiter.canAttemptWindow(t0.add(const Duration(minutes: 3))), isFalse);

    expect(limiter.recordFailure(t0.add(const Duration(minutes: 4))), isFalse);
    expect(limiter.recordFailure(t0.add(const Duration(minutes: 5))), isTrue);
    expect(limiter.isLocked(t0.add(const Duration(minutes: 20))), isTrue);
    expect(limiter.isLocked(t0.add(const Duration(minutes: 36))), isFalse);
  });

  test('CancellationFraudShield flags driver after >3 cancels in 24h', () {
    final t0 = DateTime(2026, 12, 28, 9, 0);
    final shield = CancellationFraudShield();

    expect(shield.recordCancellation(t0), isFalse);
    expect(shield.recordCancellation(t0.add(const Duration(hours: 1))), isFalse);
    expect(shield.recordCancellation(t0.add(const Duration(hours: 2))), isFalse);
    expect(shield.isFlagged(t0.add(const Duration(hours: 3))), isFalse);

    expect(shield.recordCancellation(t0.add(const Duration(hours: 3))), isTrue);
    expect(shield.requiresAdvanceFee(t0.add(const Duration(hours: 3))), isTrue);
    expect(shield.isInCooldown(t0.add(const Duration(hours: 3, minutes: 10))), isTrue);
    expect(shield.isInCooldown(t0.add(const Duration(hours: 4))), isFalse);
  });

  test('CallMaskingGuard hides phone numbers after completion/cancellation', () {
    expect(CallMaskingGuard.displayPhone('+917510066167', JobStatus.accepted), '+917510066167');
    expect(CallMaskingGuard.displayPhone('+917510066167', JobStatus.arrived), '+917510066167');
    expect(CallMaskingGuard.displayPhone('+917510066167', JobStatus.completed), '+91****6167');
    expect(CallMaskingGuard.displayPhone('+917510066167', JobStatus.cancelled), '+91****6167');
    expect(CallMaskingGuard.displayPhone('+917510066167', JobStatus.inspectionOnly), '+91****6167');
  });

  test('GpsThrottlePolicy emits on >=10s elapsed or >=50m movement', () {
    final t0 = DateTime(2026, 12, 28, 12, 0, 0);
    final policy = GpsThrottlePolicy();

    expect(policy.shouldEmit(lat: 28.4595, lng: 77.0266, now: t0), isTrue);
    // 2s later, almost identical point -> suppressed
    expect(policy.shouldEmit(lat: 28.45951, lng: 77.02661, now: t0.add(const Duration(seconds: 2))), isFalse);
    // 11s later, same point -> allowed
    expect(policy.shouldEmit(lat: 28.45951, lng: 77.02661, now: t0.add(const Duration(seconds: 11))), isTrue);
    // 2s later, ~110m north -> allowed
    expect(policy.shouldEmit(lat: 28.46051, lng: 77.02661, now: t0.add(const Duration(seconds: 13))), isTrue);
  });

  test('ImageCompressionSpec and DeviceIntegrity rules', () {
    expect(ImageCompressionSpec.isAllowedUpload(fileName: 'tyre.jpg', byteLength: 150000), isTrue);
    expect(ImageCompressionSpec.needsCompression(150000), isFalse);
    expect(ImageCompressionSpec.needsCompression(450000), isTrue);
    expect(ImageCompressionSpec.isAllowedUpload(fileName: 'evil.apk', byteLength: 1024), isFalse);
    expect(ImageCompressionSpec.isAllowedUpload(fileName: 'huge.png', byteLength: 6 * 1024 * 1024), isFalse);

    expect(MarglyDeviceIntegrityService.isFakeGpsFix(isMocked: true), isTrue);
    expect(MarglyDeviceIntegrityService.isFakeGpsFix(isMocked: false, speedMps: 60), isTrue);
    expect(MarglyDeviceIntegrityService.isFakeGpsFix(isMocked: false, speedMps: 20), isFalse);
  });

  test('MarglySecureStorage stores, reads, and clears values safely', () async {
    final store = MarglySecureStorage(useNativeChannel: false);
    await store.write(key: 'session_token', value: 'tok_secret_123');
    expect(await store.read(key: 'session_token'), 'tok_secret_123');
    await store.deleteAll();
    expect(await store.read(key: 'session_token'), isNull);
  });

  testWidgets('AppSettingsScreen shows DPDP Delete Account flow and triggers callback', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('in.margly.app/secure_storage'),
      (call) async => null,
    );
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('in.margly.app/secure_storage'),
        null,
      );
    });

    var deleted = false;
    await tester.pumpWidget(
      MaterialApp(
        home: MarglyAppSettingsScreen(
          language: AppLanguage.hi,
          onLanguageChanged: (_) {},
          onDeleteAccount: () => deleted = true,
        ),
      ),
    );

    await tester.scrollUntilVisible(find.text('मेरा अकाउंट और डेटा हटाएँ'), 200);
    await tester.tap(find.text('मेरा अकाउंट और डेटा हटाएँ'));
    await tester.pumpAndSettle();

    expect(find.text('अकाउंट और डेटा हमेशा के लिए हटाएँ?'), findsOneWidget);
    await tester.tap(find.text('हाँ, हटाएँ'));
    await tester.pumpAndSettle();

    expect(deleted, isTrue);
  });
}
