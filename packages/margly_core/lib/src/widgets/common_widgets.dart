import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/margly_strings.dart';
import '../theme/margly_theme.dart';

/// Adds crisp physical press-down scale animation + subtle haptic feedback
/// to any button, card, or tile without stealing gestures from inner InkWells/Buttons.
class MarglyPressScale extends StatefulWidget {
  final Widget child;
  final double pressedScale;
  final bool haptic;
  final bool strongHaptic;
  final bool enabled;

  const MarglyPressScale({
    super.key,
    required this.child,
    this.pressedScale = 0.96,
    this.haptic = true,
    this.strongHaptic = false,
    this.enabled = true,
  });

  @override
  State<MarglyPressScale> createState() => _MarglyPressScaleState();
}

class _MarglyPressScaleState extends State<MarglyPressScale> {
  bool _pressed = false;

  void _onDown(PointerDownEvent _) {
    if (!widget.enabled) return;
    setState(() => _pressed = true);
    if (widget.haptic) {
      if (widget.strongHaptic) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    }
  }

  void _onUp(PointerEvent _) {
    if (_pressed) setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _onDown,
      onPointerUp: _onUp,
      onPointerCancel: _onUp,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class LanguageTogglePill extends StatelessWidget {
  final AppLanguage current;
  final VoidCallback onToggle;
  final bool darkBg;

  const LanguageTogglePill({
    super.key,
    required this.current,
    required this.onToggle,
    this.darkBg = true,
  });

  @override
  Widget build(BuildContext context) {
    final s = MarglyStrings(current);
    return MarglyPressScale(
      pressedScale: 0.94,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: darkBg ? Colors.white.withValues(alpha: 0.14) : MarglyColors.pearlCanvas,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: darkBg ? Colors.white.withValues(alpha: 0.28) : MarglyColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.translate, size: 15, color: darkBg ? Colors.white : MarglyColors.royalBlue),
              const SizedBox(width: 6),
              Text(
                s.t('lang_toggle'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: darkBg ? Colors.white : MarglyColors.royalBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VerifiedBadge extends StatelessWidget {
  final String label;
  final bool isPro;

  const VerifiedBadge({super.key, required this.label, this.isPro = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: MarglyColors.emeraldTint,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified, size: 14, color: MarglyColors.emeraldDark),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: MarglyColors.emeraldDark,
                ),
              ),
            ],
          ),
        ),
        if (isPro) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: MarglyColors.royalBlue,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'PRO',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ),
        ],
      ],
    );
  }
}

class MockModeBanner extends StatelessWidget {
  final String text;
  const MockModeBanner({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      color: MarglyColors.warningTint,
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 15, color: MarglyColors.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
            ),
          ),
        ],
      ),
    );
  }
}

class OtpDisplayCard extends StatelessWidget {
  final String title;
  final String otp;
  final Color accent;

  const OtpDisplayCard({
    super.key,
    required this.title,
    required this.otp,
    this.accent = MarglyColors.royalBlue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MarglyColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: accent)),
          const SizedBox(height: 10),
          Row(
            children: otp.split('').map((digit) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: MarglyColors.pearlCanvas,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: MarglyColors.border),
                  ),
                  child: Center(
                    child: Text(
                      digit,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: accent),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class TransparentFareRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  const TransparentFareRow({
    super.key,
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: bold ? 15 : 13.5,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                color: bold ? MarglyColors.textPrimary : MarglyColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 16 : 14,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
              color: valueColor ?? (bold ? MarglyColors.royalBlue : MarglyColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class SosPrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color color;

  const SosPrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = MarglyColors.highwayOrange,
  });

  @override
  Widget build(BuildContext context) {
    return MarglyPressScale(
      enabled: onPressed != null,
      pressedScale: 0.965,
      strongHaptic: true,
      child: SizedBox(
        width: double.infinity,
        height: 58,
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 22),
          label: Text(label),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            elevation: onPressed != null ? 2 : 0,
            shadowColor: color.withValues(alpha: 0.35),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, letterSpacing: 0.2),
          ),
        ),
      ),
    );
  }
}

/// Pixel-perfect official WhatsApp logo rendered from bundled 192x192 transparent PNG
/// and tinted cleanly to [color] (white, green, emerald, etc.).
class MarglyWhatsAppIcon extends StatelessWidget {
  final double size;
  final Color color;

  const MarglyWhatsAppIcon({
    super.key,
    this.size = 19,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/whatsapp_logo_white.png',
      width: size,
      height: size,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      fit: BoxFit.contain,
      semanticLabel: 'WhatsApp',
      errorBuilder: (_, _, _) => Icon(Icons.chat_rounded, size: size, color: color),
    );
  }
}

class MarglyPillNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Color activeColor;

  const MarglyPillNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.activeColor,
  });
}

/// Sleek floating stadium-pill bottom navigation bar with animated active pill highlight
/// and tactile press feedback, shared across Margly Driver & Partner apps.
class MarglyFloatingPillNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<MarglyPillNavItem> items;

  const MarglyFloatingPillNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFE5E7EB), width: 0.9),
                boxShadow: [
                  BoxShadow(
                    color: MarglyColors.midnightSlate.withValues(alpha: 0.10),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: items.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final item = entry.value;
                  final selected = idx == currentIndex;

                  return Flexible(
                    flex: selected ? 5 : 3,
                    child: MarglyPressScale(
                      pressedScale: 0.92,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onTap(idx);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          height: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: selected ? 14 : 6,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? item.activeColor.withValues(alpha: 0.12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Icon(
                                selected ? item.selectedIcon : item.icon,
                                size: 22,
                                color: selected
                                    ? item.activeColor
                                    : MarglyColors.textMuted,
                              ),
                              if (selected) ...[
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.2,
                                      fontWeight: FontWeight.w800,
                                      color: item.activeColor,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sleek 10-dash visual progress counter rendered beneath Indian mobile number inputs.
/// Turns emerald green with a checkmark once a valid 10-digit number is entered.
class PhoneDigitDashCounter extends StatelessWidget {
  final int digitCount;
  final int totalDigits;
  final Color activeColor;
  final bool isValidComplete;

  const PhoneDigitDashCounter({
    super.key,
    required this.digitCount,
    this.totalDigits = 10,
    this.activeColor = MarglyColors.royalBlue,
    this.isValidComplete = false,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = digitCount.clamp(0, totalDigits);
    final fill = isValidComplete ? MarglyColors.emerald : activeColor;
    return Row(
      children: [
        Expanded(
          child: Row(
            children: List.generate(totalDigits, (i) {
              final filled = i < clamped;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOutCubic,
                  height: 3.2,
                  margin: EdgeInsets.only(right: i < totalDigits - 1 ? 4 : 0),
                  decoration: BoxDecoration(
                    color: filled ? fill : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          isValidComplete ? '$clamped/$totalDigits ✓' : '$clamped/$totalDigits',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: isValidComplete ? MarglyColors.emeraldDark : MarglyColors.textMuted,
          ),
        ),
      ],
    );
  }
}

/// Requires two back presses within 2 seconds on the root screen before exiting
/// the Android app. Optionally intercepts back first (e.g. to return to tab 0).
class MarglyDoubleBackExit extends StatefulWidget {
  final Widget child;
  final AppLanguage language;
  final bool Function()? onInterceptBack;
  final VoidCallback? onExit;

  const MarglyDoubleBackExit({
    super.key,
    required this.child,
    required this.language,
    this.onInterceptBack,
    this.onExit,
  });

  @override
  State<MarglyDoubleBackExit> createState() => _MarglyDoubleBackExitState();
}

class _MarglyDoubleBackExitState extends State<MarglyDoubleBackExit> {
  DateTime? _lastBackPress;

  void _handlePop(bool didPop, Object? _) {
    if (didPop) return;
    if (widget.onInterceptBack?.call() == true) {
      _lastBackPress = null;
      return;
    }
    final now = DateTime.now();
    if (_lastBackPress != null &&
        now.difference(_lastBackPress!) <= const Duration(seconds: 2)) {
      if (widget.onExit != null) {
        widget.onExit!.call();
      } else {
        SystemNavigator.pop();
      }
      return;
    }
    _lastBackPress = now;
    HapticFeedback.selectionClick();
    final isHi = widget.language == AppLanguage.hi;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        content: Text(
          isHi
              ? 'बाहर निकलने के लिए दोबारा बैक दबाएँ'
              : 'Press back again to exit',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _handlePop,
      child: widget.child,
    );
  }
}

/// Immutable back-stack helper for bottom navigation tabs.
/// Keeps the most recent visit order without duplicates (Material/YouTube pattern),
/// so pressing Back retraces the user's exact navigation path before exiting.
abstract final class MarglyTabHistory {
  static List<int> push(List<int> stack, int tabIndex) {
    if (stack.isNotEmpty && stack.last == tabIndex) return stack;
    final next = List<int>.from(stack)..remove(tabIndex)..add(tabIndex);
    return List.unmodifiable(next);
  }

  /// Pops the current tab and returns `(updatedStack, previousTab)`.
  /// Returns `null` when already at the root entry of the history stack.
  static (List<int>, int)? pop(List<int> stack) {
    if (stack.length <= 1) return null;
    final next = List<int>.from(stack)..removeLast();
    return (List.unmodifiable(next), next.last);
  }
}
