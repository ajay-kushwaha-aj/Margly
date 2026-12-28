import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/margly_theme.dart';
import 'common_widgets.dart';

enum _VoiceState { idle, recording, paused, saved }

/// WhatsApp-style interactive Voice Note recorder with live waveform animation,
/// ticking second timer, Pause / Resume, Delete (reset & re-record), and saved playback preview.
class MarglyVoiceRecorder extends StatefulWidget {
  final bool isHi;
  final ValueChanged<bool> onHasVoiceNoteChanged;

  const MarglyVoiceRecorder({
    super.key,
    required this.isHi,
    required this.onHasVoiceNoteChanged,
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
  Timer? _recordTimer;
  Timer? _playTimer;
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
    _waveCtrl.dispose();
    super.dispose();
  }

  String _fmt(int sec) {
    final m = sec ~/ 60;
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _startRecording({bool reset = true}) {
    HapticFeedback.mediumImpact();
    _playTimer?.cancel();
    _recordTimer?.cancel();
    setState(() {
      if (reset) {
        _recordedSeconds = 0;
        _playSeconds = 0;
      }
      _playing = false;
      _state = _VoiceState.recording;
    });
    _waveCtrl.repeat();
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_recordedSeconds >= 120) {
        _saveRecording();
      } else {
        setState(() => _recordedSeconds++);
      }
    });
  }

  void _pauseRecording() {
    HapticFeedback.lightImpact();
    _recordTimer?.cancel();
    _waveCtrl.stop();
    setState(() => _state = _VoiceState.paused);
  }

  void _saveRecording() {
    HapticFeedback.mediumImpact();
    _recordTimer?.cancel();
    _waveCtrl.stop();
    setState(() {
      if (_recordedSeconds == 0) _recordedSeconds = 1;
      _playSeconds = 0;
      _playing = false;
      _state = _VoiceState.saved;
    });
    widget.onHasVoiceNoteChanged(true);
  }

  void _deleteRecording() {
    HapticFeedback.lightImpact();
    _recordTimer?.cancel();
    _playTimer?.cancel();
    _waveCtrl.stop();
    setState(() {
      _recordedSeconds = 0;
      _playSeconds = 0;
      _playing = false;
      _state = _VoiceState.idle;
    });
    widget.onHasVoiceNoteChanged(false);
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

    // Active Recording / Paused Bar (WhatsApp-inspired!)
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
                // Blinking Red Dot / Amber Pause Icon + Timer
                AnimatedBuilder(
                  animation: _waveCtrl,
                  builder: (_, _) {
                    final dotOpacity =
                        isRec ? (0.35 + 0.65 * math.sin(_waveCtrl.value * math.pi).abs()) : 1.0;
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
                // Live Animated Equalizer Waveform Bars
                Expanded(
                  child: SizedBox(
                    height: 28,
                    child: AnimatedBuilder(
                      animation: _waveCtrl,
                      builder: (_, _) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(_barCount, (i) {
                            final phase = _waveCtrl.value * math.pi * 2 + i * 0.55;
                            final h = isRec
                                ? 6 + 18 * (0.5 + 0.5 * math.sin(phase))
                                : 7 + (i % 3) * 4.0;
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
                // Delete / Reset & Re-record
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
                // Pause OR Resume Button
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
                // Save / Done Button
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

    // Saved Voice Clip (safe — cannot be accidentally lost on one tap!)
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
