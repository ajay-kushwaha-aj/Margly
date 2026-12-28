import 'package:flutter/material.dart';

import '../l10n/margly_strings.dart';
import '../theme/margly_theme.dart';

/// Animated launch splash screen shared by Margly Driver and Margly Partner apps.
///
/// Sequence (~2.1s total, driven by a single AnimationController for clean lifecycle & tests):
/// 1. Emblem scales smoothly from small (0.28) to full size (1.0) with subtle fade.
/// 2. Official "Margly" wordmark (TT Supermolot Neue asset) slides up and fades in underneath.
/// 3. Subtle tagline (and optional PARTNER badge) settles in, then [onComplete] fires
///    so the parent can cross-fade smoothly into onboarding.
class MarglySplashIntro extends StatefulWidget {
  final AppLanguage language;
  final VoidCallback onComplete;
  final String? badgeLabel;
  final Color accentColor;

  const MarglySplashIntro({
    super.key,
    required this.language,
    required this.onComplete,
    this.badgeLabel,
    this.accentColor = MarglyColors.highwayOrange,
  });

  @override
  State<MarglySplashIntro> createState() => _MarglySplashIntroState();
}

class _MarglySplashIntroState extends State<MarglySplashIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _emblemScale;
  late final Animation<double> _emblemOpacity;
  late final Animation<double> _wordmarkOpacity;
  late final Animation<Offset> _wordmarkSlide;
  late final Animation<double> _footerOpacity;
  late final Animation<double> _progress;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2150),
    );

    _emblemScale = Tween<double>(begin: 0.28, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.56, curve: Curves.easeOutBack),
      ),
    );
    _emblemOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.28, curve: Curves.easeOut),
      ),
    );
    _wordmarkOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.32, 0.64, curve: Curves.easeOut),
      ),
    );
    _wordmarkSlide = Tween<Offset>(
      begin: const Offset(0, 0.36),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.32, 0.68, curve: Curves.easeOutCubic),
      ),
    );
    _footerOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.52, 0.78, curve: Curves.easeOut),
      ),
    );
    _progress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 0.98, curve: Curves.easeInOutCubic),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _finish();
      }
    });
    _controller.forward();
  }

  void _finish() {
    if (_completed || !mounted) return;
    _completed = true;
    widget.onComplete();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;

    return GestureDetector(
      onTap: _finish,
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        backgroundColor: MarglyColors.midnightSlate,
        body: SafeArea(
          child: SizedBox.expand(
            child: Column(
              children: [
                const Spacer(flex: 3),
                // Emblem zooms smoothly from small to full size
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _emblemOpacity.value.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: _emblemScale.value,
                        child: child,
                      ),
                    );
                  },
                  child: Image.asset(
                    'assets/images/margly_emblem_white.png',
                    height: 92,
                    fit: BoxFit.contain,
                    semanticLabel: 'Margly Logo',
                  ),
                ),
                const SizedBox(height: 22),
                // Official "Margly" wordmark (TT Supermolot Neue) reveals underneath
                SlideTransition(
                  position: _wordmarkSlide,
                  child: FadeTransition(
                    opacity: _wordmarkOpacity,
                    child: Image.asset(
                      'assets/images/margly_wordmark_white.png',
                      height: 38,
                      fit: BoxFit.contain,
                      semanticLabel: 'Margly',
                    ),
                  ),
                ),
                if (widget.badgeLabel != null) ...[
                  const SizedBox(height: 12),
                  FadeTransition(
                    opacity: _footerOpacity,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: MarglyColors.emerald.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: MarglyColors.emerald.withValues(alpha: 0.55),
                        ),
                      ),
                      child: Text(
                        widget.badgeLabel!,
                        style: const TextStyle(
                          color: MarglyColors.emerald,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                FadeTransition(
                  opacity: _footerOpacity,
                  child: Text(
                    isHi ? 'हर मार्ग का भरोसेमंद मैकेनिक' : 'Highway Breakdowns, Fixed Fast',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                const Spacer(flex: 3),
                // Minimal subtle bottom hairline progress indicator
                Padding(
                  padding: const EdgeInsets.only(bottom: 36),
                  child: AnimatedBuilder(
                    animation: _progress,
                    builder: (context, _) {
                      return Opacity(
                        opacity: _footerOpacity.value.clamp(0.0, 1.0),
                        child: Container(
                          width: 96,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: _progress.value.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: widget.accentColor,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
