import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/progress_store.dart';
import '../core/theme.dart';
import '../generators/puzzle_generators.dart';
import '../models/models.dart';

/// Tap a lit stick to pick it up, then tap an empty slot to place it.
/// Exactly one move is allowed; the equation must be true afterwards.
class MatchstickView extends StatefulWidget {
  final MatchstickPuzzle puzzle;
  final Color color;
  final VoidCallback onSolved;
  const MatchstickView({super.key, required this.puzzle, required this.color, required this.onSolved});

  @override
  State<MatchstickView> createState() => _MatchstickViewState();
}

class _MatchstickViewState extends State<MatchstickView> {
  late List<int> _m;
  bool _held = false;
  bool _moved = false;
  bool _solved = false;
  int _fromSlot = -1, _fromBit = -1;

  @override
  void initState() {
    super.initState();
    _m = List<int>.from(widget.puzzle.masks);
  }

  bool _on(int slot, int bit) => ((_m[slot] >> bit) & 1) == 1;

  void _reset() => setState(() {
        _m = List<int>.from(widget.puzzle.masks);
        _held = false;
        _moved = false;
      });

  void _tap(int slot, int bit) {
    if (_solved || _moved) return;
    if (!_held && _on(slot, bit)) {
      setState(() {
        _m[slot] &= ~(1 << bit);
        _held = true;
        _fromSlot = slot;
        _fromBit = bit;
      });
      return;
    }
    if (_held && !_on(slot, bit)) {
      final back = slot == _fromSlot && bit == _fromBit;
      setState(() {
        _m[slot] |= (1 << bit);
        _held = false;
      });
      if (back) return;
      if (MatchstickGenerator.isTrue(_m) == true) {
        setState(() => _solved = true);
        widget.onSolved();
      } else {
        setState(() => _moved = true);
      }
    }
  }

  Widget _seg(int slot, int bit, double l, double t, double w, double h) {
    final on = _on(slot, bit);
    final slotOpen = _held && !on;
    final Color c = on
        ? widget.color
        : (slotOpen ? tint(widget.color, 0.25) : const Color(0xFFE5E7EB));
    const pad = 4.0;
    return Positioned(
      left: l - pad,
      top: t - pad,
      width: w + pad * 2,
      height: h + pad * 2,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tap(slot, bit),
        child: Center(
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(5),
              border: slotOpen ? Border.all(color: widget.color, width: 1.5) : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _digit(int slot) => SizedBox(
        width: 60,
        height: 104,
        child: Stack(
          children: [
            _seg(slot, 0, 10, 0, 40, 10), // a
            _seg(slot, 1, 50, 7, 10, 40), // b
            _seg(slot, 2, 50, 54, 10, 40), // c
            _seg(slot, 3, 10, 94, 40, 10), // d
            _seg(slot, 4, 0, 54, 10, 40), // e
            _seg(slot, 5, 0, 7, 10, 40), // f
            _seg(slot, 6, 10, 47, 40, 10), // g
          ],
        ),
      );

  Widget _operator() => SizedBox(
        width: 56,
        height: 104,
        child: Stack(
          children: [
            _seg(1, 0, 8, 47, 40, 10),
            _seg(1, 1, 23, 32, 10, 40),
          ],
        ),
      );

  Widget _equals() => SizedBox(
        width: 56,
        height: 104,
        child: Stack(
          children: [
            Positioned(left: 8, top: 37, width: 40, height: 10, child: _bar()),
            Positioned(left: 8, top: 57, width: 40, height: 10, child: _bar()),
          ],
        ),
      );

  Widget _bar() => Container(
        decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(5)),
      );

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ProgressStore>().s;
    final String status;
    if (_moved && !_solved) {
      status = s.t('match_wrong', {'eq': MatchstickGenerator.show(_m)});
    } else if (_held) {
      status = s.t('stick_held');
    } else {
      status = s.t('match_instr');
    }
    return Column(
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _digit(0),
                  const SizedBox(width: 8),
                  _operator(),
                  const SizedBox(width: 8),
                  _digit(2),
                  const SizedBox(width: 8),
                  _equals(),
                  const SizedBox(width: 8),
                  _digit(3),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          status,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: (_moved && !_solved) ? AppColors.danger : AppColors.muted,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _solved ? null : _reset,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(s.t('reset')),
        ),
      ],
    );
  }
}
