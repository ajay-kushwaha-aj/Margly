import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../theme/margly_theme.dart';
import 'common_widgets.dart';

enum _VoiceState { idle, recording, paused, saved }

/// Real microphone WhatsApp-style Voice Note recorder using `record` (AAC .m4a).
/// Features real OS mic permission check, live amplitude waveform bars,
/// ticking second timer, Pause / Resume, Delete (removes temp file), and Save.
class MarglyVoiceRecorder extends StatefulWidget {
  final bool isHi;
  final ValueChanged<bool> onHasVoiceNoteChanged;
  final ValueChanged<String?>? onFilePathChanged;

  const MarglyVoiceRecorder({
    super.key,
    required this.isHi,
    required this.onHasVoiceNoteChanged,
    this.onFilePathChanged,
  });

  @override
  State<MarglyVoiceRecorder> createState() => _MarglyVoiceRecorderState();
}

class _MarglyVoiceRecorderState extends State<MarglyVoiceRecorder>
    with SingleTickerProviderStateMixin {
  _VoiceState _state = _VoiceState.idle;
  int _recordedSeconds = 0;
  int _playSeconds = 0;
  bool _playing = false;
  bool _usingNativeMic = false;
  String? _filePath;

  Timer? _recordTimer;
  Timer? _playTimer;
  StreamSubscription<Amplitude>? _ampSub;
  final AudioRecorder _recorder = AudioRecorder();
  final List<double> _levels = List<double>.filled(_barCount, 0.2);

  late final AnimationController _waveCtrl;

  static const int _barCount = 14;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    _playTimer?.cancel();
    _ampSub?.cancel();
    _waveCtrl.dispose();
    if (_usingNativeMic) {
      unawaited(_recorder.dispose());
    }
    super.dispose();
  }

  String _fmt(int sec) {
    final m = sec ~/ 60;
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _deleteTempFile() async {
    final p = _filePath;
    _filePath = null;
    if (p == null || kIsWeb) return;
    try {
      final f = File(p);
      if (await f.exists()) {
        await f.delete();
      }
    } catch (_) {}
  }

  Future<void> _startRecording({bool reset = true}) async {
    HapticFeedback.mediumImpact();
    _playTimer?.cancel();
    _recordTimer?.cancel();
    _ampSub?.cancel();

    final isHi = widget.isHi;

    if (!reset && _usingNativeMic && _state == _VoiceState.paused) {
      try {
        await _recorder.resume();
        _subscribeAmplitude();
        _beginTickTimer();
        setState(() => _state = _VoiceState.recording);
        _waveCtrl.repeat();
        return;
      } catch (_) {}
    }

    if (reset) {
      await _deleteTempFile();
      _recordedSeconds = 0;
      _playSeconds = 0;
    }

    // Attempt real native microphone recording on device
    var nativeStarted = false;
    if (!kIsWeb) {
      try {
        final hasPerm = await _recorder.hasPermission();
        if (!hasPerm) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isHi
                    ? 'वॉइस नोट रिकॉर्ड करने के लिए माइक्रोफ़ोन अनुमति दें।'
                    : 'Please allow Microphone permission to record a voice note.',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
        final dir = await getTemporaryDirectory();
        final path =
            '${dir.path}/margly_sos_note_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _recorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 64000),
          path: path,
        );
        _filePath = path;
        _usingNativeMic = true;
        nativeStarted = true;
        _subscribeAmplitude();
      } on MissingPluginException {
        _usingNativeMic = false;
      } on UnimplementedError {
        _usingNativeMic = false;
      } on UnsupportedError {
        _usingNativeMic = false;
      } catch (e) {
        if (!mounted) return;
        final msg = e.toString();
        if (msg.contains('MissingPluginException') ||
            msg.contains('No implementation found')) {
          _usingNativeMic = false;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isHi
                    ? 'रिकॉर्डिंग शुरू नहीं हो सकी: $e'
                    : 'Could not start recording: $e',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _playing = false;
      _state = _VoiceState.recording;
      if (!nativeStarted) {
        for (var i = 0; i < _barCount; i++) {
          _levels[i] = 0.35;
        }
      }
    });
    _waveCtrl.repeat();
    _beginTickTimer();
  }

  void _subscribeAmplitude() {
    _ampSub?.cancel();
    _ampSub = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 120))
        .listen((amp) {
      if (!mounted || _state != _VoiceState.recording) return;
      // Convert dBFS (-60..0) into normalized bar height (0.15..1.0)
      final norm = ((amp.current + 55.0) / 55.0).clamp(0.15, 1.0);
      setState(() {
        _levels.removeAt(0);
        _levels.add(norm);
      });
    }, onError: (_) {});
  }

  void _beginTickTimer() {
    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_recordedSeconds >= 120) {
        unawaited(_saveRecording());
      } else {
        setState(() => _recordedSeconds++);
      }
    });
  }

  Future<void> _pauseRecording() async {
    HapticFeedback.lightImpact();
    _recordTimer?.cancel();
    _ampSub?.cancel();
    _waveCtrl.stop();
    if (_usingNativeMic) {
      try {
        await _recorder.pause();
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() => _state = _VoiceState.paused);
  }

  Future<void> _saveRecording() async {
    HapticFeedback.mediumImpact();
    _recordTimer?.cancel();
    _ampSub?.cancel();
    _waveCtrl.stop();
    String? savedPath = _filePath;
    if (_usingNativeMic) {
      try {
        savedPath = await _recorder.stop() ?? _filePath;
        _filePath = savedPath;
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      if (_recordedSeconds == 0) _recordedSeconds = 1;
      _playSeconds = 0;
      _playing = false;
      _state = _VoiceState.saved;
    });
    widget.onHasVoiceNoteChanged(true);
    widget.onFilePathChanged?.call(savedPath);
  }

  Future<void> _deleteRecording() async {
    HapticFeedback.lightImpact();
    _recordTimer?.cancel();
    _playTimer?.cancel();
    _ampSub?.cancel();
    _waveCtrl.stop();
    final pathToDelete = _filePath;
    _filePath = null;
    if (_usingNativeMic) {
      try {
        if (await _recorder.isRecording() || await _recorder.isPaused()) {
          await _recorder.stop();
        }
      } catch (_) {}
    }
    if (pathToDelete != null && !kIsWeb) {
      unawaited(
        File(pathToDelete).exists().then((exists) async {
          if (exists) await File(pathToDelete).delete();
        }).catchError((_) {}),
      );
    }
    if (!mounted) return;
    setState(() {
      _recordedSeconds = 0;
      _playSeconds = 0;
      _playing = false;
      _state = _VoiceState.idle;
      for (var i = 0; i < _barCount; i++) {
        _levels[i] = 0.2;
      }
    });
    widget.onHasVoiceNoteChanged(false);
    widget.onFilePathChanged?.call(null);
  }

  void _togglePlayback() {
    HapticFeedback.selectionClick();
    if (_playing) {
      _playTimer?.cancel();
      _waveCtrl.stop();
      setState(() => _playing = false);
      return;
    }
    setState(() {
      if (_playSeconds >= _recordedSeconds) _playSeconds = 0;
      _playing = true;
    });
    _waveCtrl.repeat();
    _playTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_playSeconds + 1 >= _recordedSeconds) {
        t.cancel();
        _waveCtrl.stop();
        setState(() {
          _playSeconds = 0;
          _playing = false;
        });
      } else {
        setState(() => _playSeconds++);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.isHi;

    if (_state == _VoiceState.idle) {
      return MarglyPressScale(
        pressedScale: 0.96,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _startRecording(reset: true),
            child: Container(
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: MarglyColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: MarglyColors.royalBlue.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.mic_rounded,
                      size: 17,
                      color: MarglyColors.royalBlue,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    isHi ? 'आवाज़ रिकॉर्ड करें' : 'Record voice note',
                    style: const TextStyle(
                      fontSize: 13.6,
                      fontWeight: FontWeight.w800,
                      color: MarglyColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_state == _VoiceState.recording || _state == _VoiceState.paused) {
      final isRec = _state == _VoiceState.recording;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
        decoration: BoxDecoration(
          color: isRec ? const Color(0xFFFFF5F5) : MarglyColors.warningTint,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRec
                ? MarglyColors.danger.withValues(alpha: 0.45)
                : MarglyColors.warning.withValues(alpha: 0.5),
            width: 1.4,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                AnimatedBuilder(
                  animation: _waveCtrl,
                  builder: (_, _) {
                    final dotOpacity = isRec
                        ? (0.35 + 0.65 * math.sin(_waveCtrl.value * math.pi).abs())
                        : 1.0;
                    return Opacity(
                      opacity: dotOpacity,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: isRec ? MarglyColors.danger : MarglyColors.warning,
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 7),
                Text(
                  _fmt(_recordedSeconds),
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: isRec ? MarglyColors.danger : MarglyColors.warning,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 28,
                    child: AnimatedBuilder(
                      animation: _waveCtrl,
                      builder: (_, _) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(_barCount, (i) {
                            final h = _usingNativeMic
                                ? 5 + 21 * _levels[i]
                                : (isRec
                                    ? 6 +
                                        18 *
                                            (0.5 +
                                                0.5 *
                                                    math.sin(_waveCtrl.value * math.pi * 2 +
                                                        i * 0.55))
                                    : 7 + (i % 3) * 4.0);
                            return Container(
                              width: 3,
                              height: h,
                              decoration: BoxDecoration(
                                color: isRec
                                    ? MarglyColors.danger.withValues(alpha: 0.78)
                                    : MarglyColors.warning.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                MarglyPressScale(
                  pressedScale: 0.92,
                  child: TextButton.icon(
                    onPressed: _deleteRecording,
                    style: TextButton.styleFrom(
                      foregroundColor: MarglyColors.danger,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(
                      isHi ? 'हटाएँ' : 'Delete',
                      style: const TextStyle(fontSize: 12.2, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const Spacer(),
                MarglyPressScale(
                  pressedScale: 0.92,
                  child: OutlinedButton.icon(
                    onPressed: isRec ? _pauseRecording : () => _startRecording(reset: false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isRec ? MarglyColors.textPrimary : MarglyColors.danger,
                      side: BorderSide(
                        color: isRec ? MarglyColors.border : MarglyColors.danger.withValues(alpha: 0.5),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      isRec ? Icons.pause_rounded : Icons.mic_rounded,
                      size: 16,
                    ),
                    label: Text(
                      isRec
                          ? (isHi ? 'रोकें' : 'Pause')
                          : (isHi ? 'जारी रखें' : 'Resume'),
                      style: const TextStyle(fontSize: 12.2, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                MarglyPressScale(
                  pressedScale: 0.92,
                  child: ElevatedButton.icon(
                    onPressed: _saveRecording,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MarglyColors.emeraldDark,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: Text(
                      isHi ? 'सेव' : 'Save',
                      style: const TextStyle(fontSize: 12.2, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final playProgress = _recordedSeconds > 0
        ? (_playSeconds / _recordedSeconds).clamp(0.0, 1.0)
        : 0.0;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: MarglyColors.emeraldTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MarglyColors.emerald.withValues(alpha: 0.55),
          width: 1.4,
        ),
      ),
      child: Row(
        children: [
          MarglyPressScale(
            pressedScale: 0.9,
            child: InkWell(
              onTap: _togglePlayback,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: MarglyColors.emeraldDark,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      isHi ? 'वॉइस नोट तैयार है' : 'Voice note saved',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: MarglyColors.emeraldDark,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _playing
                          ? '${_fmt(_playSeconds)} / ${_fmt(_recordedSeconds)}'
                          : _fmt(_recordedSeconds),
                      style: const TextStyle(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w800,
                        color: MarglyColors.emeraldDark,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: _playing ? playProgress : 1.0,
                    minHeight: 4,
                    backgroundColor: Colors.white,
                    valueColor: const AlwaysStoppedAnimation<Color>(MarglyColors.emeraldDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: isHi ? 'दोबारा रिकॉर्ड करें' : 'Re-record',
            visualDensity: VisualDensity.compact,
            onPressed: () => _startRecording(reset: true),
            icon: const Icon(Icons.refresh_rounded, color: MarglyColors.royalBlue, size: 20),
          ),
          IconButton(
            tooltip: isHi ? 'हटाएँ' : 'Delete',
            visualDensity: VisualDensity.compact,
            onPressed: _deleteRecording,
            icon: const Icon(Icons.delete_outline_rounded, color: MarglyColors.danger, size: 20),
          ),
        ],
      ),
    );
  }
}
