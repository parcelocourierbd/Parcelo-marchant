import 'package:flutter/material.dart';
import 'app_theme.dart';

/// White rounded card used for every block of content.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTokens.surface,
      borderRadius: BorderRadius.circular(AppTokens.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radius),
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTokens.radius),
            border: Border.all(color: AppTokens.border),
          ),
          child: child,
        ),
      ),
    );
  }
}

enum ChipTone { neutral, success, warning, danger, info }

class StatusChip extends StatelessWidget {
  final String label;
  final ChipTone tone;
  const StatusChip(this.label, {super.key, this.tone = ChipTone.neutral});

  @override
  Widget build(BuildContext context) {
    late Color fg, bg;
    switch (tone) {
      case ChipTone.success:
        fg = AppTokens.primaryDark;
        bg = AppTokens.primarySoft;
        break;
      case ChipTone.warning:
        fg = const Color(0xFF9A5B00);
        bg = AppTokens.warnSoft;
        break;
      case ChipTone.danger:
        fg = AppTokens.danger;
        bg = AppTokens.dangerSoft;
        break;
      case ChipTone.info:
        fg = AppTokens.info;
        bg = AppTokens.infoSoft;
        break;
      case ChipTone.neutral:
        fg = AppTokens.textMuted;
        bg = AppTokens.bg;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style:
              TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const SectionTitle(this.title, {super.key, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTokens.text)),
        ),
        if (actionLabel != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}

/// Label + big value + optional caption (used for balances, totals).
class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final String? caption;
  final IconData? icon;
  final VoidCallback? onTap;
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      color: AppTokens.textMuted,
                      fontWeight: FontWeight.w600)),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right, color: AppTokens.textMuted),
          ]),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppTokens.text)),
          if (caption != null) ...[
            const SizedBox(height: 4),
            Row(children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: AppTokens.textMuted),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(caption!,
                    style: const TextStyle(
                        color: AppTokens.textMuted, fontSize: 13)),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const EmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 48, color: AppTokens.textMuted),
          const SizedBox(height: 12),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTokens.textMuted)),
        ]),
      ),
    );
  }
}

/// Shown on screens whose backend API does not exist yet, so nobody
/// mistakes sample data for real data.
class DemoDataBanner extends StatelessWidget {
  const DemoDataBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTokens.warnSoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(children: [
        Icon(Icons.science_outlined, size: 18, color: Color(0xFF9A5B00)),
        SizedBox(width: 8),
        Expanded(
          child: Text('Demo data: backend API not connected yet.',
              style: TextStyle(color: Color(0xFF9A5B00), fontSize: 13)),
        ),
      ]),
    );
  }
}
