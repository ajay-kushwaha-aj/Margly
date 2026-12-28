import 'package:flutter/material.dart';

import '../l10n/margly_strings.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';

class MarglyOnboardingSlide {
  final String imageAsset;
  final String titleEn;
  final String titleHi;
  final String subtitleEn;
  final String subtitleHi;

  const MarglyOnboardingSlide({
    required this.imageAsset,
    required this.titleEn,
    required this.titleHi,
    required this.subtitleEn,
    required this.subtitleHi,
  });
}

/// Shared seamless Midnight Slate 3D Onboarding Carousel used by both
/// Margly (Driver) and Margly Partner (Mechanic) mobile apps.
class MarglyOnboardingCarousel extends StatefulWidget {
  final List<MarglyOnboardingSlide> slides;
  final AppLanguage language;
  final VoidCallback onToggleLanguage;
  final VoidCallback onFinish;
  final Color accentColor;
  final String? badgeLabel;
  final Widget? footerExtra;

  const MarglyOnboardingCarousel({
    super.key,
    required this.slides,
    required this.language,
    required this.onToggleLanguage,
    required this.onFinish,
    this.accentColor = MarglyColors.highwayOrange,
    this.badgeLabel,
    this.footerExtra,
  });

  @override
  State<MarglyOnboardingCarousel> createState() => _MarglyOnboardingCarouselState();
}

class _MarglyOnboardingCarouselState extends State<MarglyOnboardingCarousel> {
  final _pageCtrl = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_index >= widget.slides.length - 1) {
      widget.onFinish();
    } else {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final isLast = _index == widget.slides.length - 1;

    return Scaffold(
      backgroundColor: MarglyColors.midnightSlate,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
              child: Column(
                children: [
                  // Top Bar: Brand mark + Badge + Language toggle + Skip
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Image.asset(
                                  'assets/images/margly_logo_horizontal_white.png',
                                  height: widget.badgeLabel != null ? 24 : 28,
                                  fit: BoxFit.contain,
                                  semanticLabel: 'Margly',
                                ),
                              ),
                              if (widget.badgeLabel != null) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: MarglyColors.emerald,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    widget.badgeLabel!,
                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      LanguageTogglePill(
                        current: widget.language,
                        onToggle: widget.onToggleLanguage,
                      ),
                      const SizedBox(width: 6),
                      TextButton(
                        onPressed: widget.onFinish,
                        child: Text(
                          isHi ? 'स्किप' : 'Skip',
                          style: const TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),

                  // 3D Slide PageView
                  Expanded(
                    child: PageView.builder(
                      controller: _pageCtrl,
                      itemCount: widget.slides.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (ctx, i) {
                        final slide = widget.slides[i];
                        return LayoutBuilder(
                          builder: (ctx, constraints) {
                            final imgSize = (constraints.maxHeight * 0.56).clamp(140.0, 320.0);
                            return SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      slide.imageAsset,
                                      height: imgSize,
                                      width: imgSize,
                                      fit: BoxFit.contain,
                                    ),
                                    const SizedBox(height: 18),
                                    Text(
                                      isHi ? slide.titleHi : slide.titleEn,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 23,
                                        fontWeight: FontWeight.w800,
                                        height: 1.25,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      child: Text(
                                        isHi ? slide.subtitleHi : slide.subtitleEn,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Color(0xFFCBD5E1),
                                          fontSize: 14.5,
                                          height: 1.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),

                  // Indicator Dots
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(widget.slides.length, (i) {
                        final active = i == _index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 7,
                          width: active ? 26 : 7,
                          decoration: BoxDecoration(
                            color: active ? widget.accentColor : const Color(0xFF334155),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                  ),

                  // Primary CTA
                  SosPrimaryButton(
                    label: isLast
                        ? (isHi ? 'शुरू करें' : 'Get Started')
                        : (isHi ? 'आगे बढ़ें' : 'Next'),
                    icon: isLast ? Icons.check_circle_outline : Icons.arrow_forward_rounded,
                    color: widget.accentColor,
                    onPressed: _next,
                  ),
                  if (widget.footerExtra != null) ...[
                    const SizedBox(height: 6),
                    widget.footerExtra!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
