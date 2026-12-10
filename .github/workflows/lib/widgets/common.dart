import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../localization/app_strings.dart';
import '../models/models.dart';

String modeLabel(AppStrings s, GameMode m) {
  switch (m) {
    case GameMode.arcade:
      return s.t('mode_arcade');
    case GameMode.zen:
      return s.t('mode_zen');
    case GameMode.daily:
      return s.t('mode_daily');
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? fill;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.fill,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: fill ?? AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor ?? AppColors.border),
      ),
      child: child,
    );
  }
}

class TimerChip extends StatelessWidget {
  final int seconds;
  final Color color;
  final bool warn;
  const TimerChip({super.key, required this.seconds, required this.color, this.warn = false});

  @override
  Widget build(BuildContext context) {
    final sec = seconds < 0 ? 0 : seconds;
    final text =
        '${(sec ~/ 60).toString().padLeft(2, '0')}:${(sec % 60).toString().padLeft(2, '0')}';
    final c = warn ? AppColors.danger : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: tint(c, 0.12), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, size: 18, color: c),
          const SizedBox(width: 4),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(text, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ],
      ),
    );
  }
}

class FeedbackBanner extends StatelessWidget {
  final String text;
  final bool ok;
  const FeedbackBanner({super.key, required this.text, required this.ok});

  @override
  Widget build(BuildContext context) {
    final c = ok ? AppColors.word : AppColors.danger;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: tint(c, 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tint(c, 0.35)),
      ),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle_rounded : Icons.info_outline_rounded, color: c, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(color: c, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

/// Shows a modal result dialog. Returns true when the primary button is tapped.
Future<bool> showResultDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String primary,
  String? secondary,
}) async {
  final r = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        if (secondary != null)
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(secondary)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(primary)),
      ],
    ),
  );
  return r ?? false;
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
}
