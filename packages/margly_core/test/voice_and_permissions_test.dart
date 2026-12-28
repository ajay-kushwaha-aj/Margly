import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:margly_core/margly_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const permChannel = MethodChannel('flutter.baseflow.com/permissions/methods');
  const recordChannel = MethodChannel('com.llfbandit.record/messages');
  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permChannel, (call) async {
      if (call.method == 'checkPermissionStatus') return 0; // denied initially
      if (call.method == 'requestPermissions') {
        final perms = (call.arguments as List?) ?? const [];
        return {for (final p in perms) p: 1}; // granted
      }
      return 1;
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, (call) async {
      switch (call.method) {
        case 'hasPermission':
          return true;
        case 'create':
        case 'start':
        case 'pause':
        case 'resume':
        case 'dispose':
          return null;
        case 'stop':
          return 'C:/tmp/mock_note.m4a';
        case 'isRecording':
          return false;
        case 'isPaused':
          return false;
        case 'getAmplitude':
          return {'current': -18.0, 'max': -5.0};
      }
      return null;
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, (call) async {
      return 'C:/tmp';
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, null);
  });

  testWidgets('Voice recorder records with timer, pauses, resumes, saves, and deletes', (tester) async {
    bool? hasVoice;
    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: MarglyVoiceRecorder(
              isHi: true,
              onHasVoiceNoteChanged: (v) => hasVoice = v,
            ),
          ),
        ),
      ),
    );

    // Idle state
    expect(find.text('आवाज़ रिकॉर्ड करें'), findsOneWidget);

    // Start recording -> await async mic check & live timer advances
    await tester.tap(find.text('आवाज़ रिकॉर्ड करें'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('0:02'), findsOneWidget);

    // Pause -> freezes timer and shows Resume
    await tester.tap(find.text('रोकें'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('जारी रखें'), findsOneWidget);

    // Resume -> timer ticks to 0:03
    await tester.tap(find.text('जारी रखें'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('0:03'), findsOneWidget);

    // Save -> persists audio chip
    await tester.tap(find.text('सेव'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(hasVoice, isTrue);
    expect(find.text('वॉइस नोट तैयार है'), findsOneWidget);

    // Delete -> resets cleanly back to idle
    await tester.tap(find.byTooltip('हटाएँ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(hasVoice, isFalse);
    expect(find.text('आवाज़ रिकॉर्ड करें'), findsOneWidget);
  });

  testWidgets('Permissions screen displays required cards and continues', (tester) async {
    var continued = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: MarglyTheme.light(isPartner: true),
        home: MarglyPermissionsScreen(
          language: AppLanguage.hi,
          isPartner: true,
          onToggleLanguage: () {},
          onContinue: () => continued = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('कुछ ज़रूरी अनुमतियाँ'), findsOneWidget);
    expect(find.text('सटीक लोकेशन (GPS)'), findsOneWidget);
    expect(find.text('नोटिफ़िकेशन और अलर्ट'), findsOneWidget);
    expect(find.text('माइक्रोफ़ोन और कैमरा'), findsOneWidget);
    final batteryCard = find.text('बैकग्राउंड बैटरी (Unrestricted)');
    await tester.scrollUntilVisible(batteryCard, 120, scrollable: find.byType(Scrollable).first);
    expect(batteryCard, findsOneWidget);

    await tester.tap(find.text('अनुमति दें और आगे बढ़ें'));
    await tester.pumpAndSettle();
    expect(continued, isTrue);
  });
}
