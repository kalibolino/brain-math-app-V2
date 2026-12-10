import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Numeric keypad. Keys: 0-9, '-' (or 'C' when negatives are not needed) and backspace.
class NumberPad extends StatelessWidget {
  final Color color;
  final bool enabled;
  final bool allowMinus;
  final ValueChanged<String> onKey;

  const NumberPad({
    super.key,
    required this.color,
    required this.onKey,
    this.enabled = true,
    this.allowMinus = false,
  });

  /// Applies a key press to the current input string.
  static String apply(String cur, String k) {
    if (k == '⌫') return cur.isEmpty ? cur : cur.substring(0, cur.length - 1);
    if (k == 'C') return '';
    if (k == '-') return cur.startsWith('-') ? cur.substring(1) : '-$cur';
    if (cur.length >= 7) return cur;
    return cur == '0' ? k : cur + k;
  }

  @override
  Widget build(BuildContext context) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', allowMinus ? '-' : 'C', '0', '⌫'];
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (final k in keys)
                Material(
                  color: (k == '-' || k == 'C' || k == '⌫') ? tint(color, 0.14) : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: enabled ? () => onKey(k) : null,
                    child: Center(
                      child: k == '⌫'
                          ? const Icon(Icons.backspace_outlined, color: AppColors.ink)
                          : Text(
                              k,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
