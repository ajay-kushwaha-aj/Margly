import 'package:flutter/material.dart';

import '../l10n/margly_strings.dart';
import '../theme/margly_theme.dart';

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
    return InkWell(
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
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 22),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, letterSpacing: 0.2),
        ),
      ),
    );
  }
}
