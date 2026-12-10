import 'dart:math';

import '../models/models.dart';
import 'dedup.dart';

/// Rapid mental-math questions and solvable target-number puzzles.
/// Every item is checked against [Dedup] so nothing repeats.
class MentalMathGenerator {
  final Random rng;
  final Dedup dedup;

  MentalMathGenerator({Random? rng, Dedup? dedup})
      : rng = rng ?? Random(),
        dedup = dedup ?? _shared;

  static final Dedup _shared = Dedup();

  int _r(int a, int b) => a + rng.nextInt(b - a + 1);

  // ---------------------------------------------------------------- rapid
  MathQuestion rapid(int level) {
    MathQuestion? last;
    for (var i = 0; i < 300; i++) {
      final lv = (level + i ~/ 30).clamp(1, 12).toInt();
      final builders = [_add, _sub, _mul, _div, _square, _percent, _mixed, _mixed];
      final q = builders[rng.nextInt(builders.length)](lv);
      last = q;
      if (dedup.claim('r|${q.prompt}')) return q;
    }
    return last!;
  }

  MathQuestion _add(int lv) {
    final top = 20 + lv * 25;
    final a = _r(10, top), b = _r(10, top);
    final ones = b % 10;
    final mid = a + b - ones;
    return MathQuestion('$a + $b', a + b, '$a + ${b - ones} = $mid,  $mid + $ones = ${a + b}');
  }

  MathQuestion _sub(int lv) {
    final a = _r(30, 40 + lv * 30);
    final b = _r(10, a - 1);
    final ones = b % 10;
    final mid = a - (b - ones);
    return MathQuestion('$a - $b', a - b, '$a - ${b - ones} = $mid,  $mid - $ones = ${a - b}');
  }

  MathQuestion _mul(int lv) {
    final a = _r(3, 11 + lv), b = _r(3, 9 + lv ~/ 2);
    final bt = (b ~/ 10) * 10, bo = b % 10;
    final String split;
    if (bt > 0) {
      split = '$a × $bt + $a × $bo = ${a * bt} + ${a * bo}';
    } else {
      final h = b ~/ 2, g = b - b ~/ 2;
      split = '$a × $h + $a × $g = ${a * h} + ${a * g}';
    }
    return MathQuestion('$a × $b', a * b, '$split = ${a * b}');
  }

  MathQuestion _div(int lv) {
    final d = _r(2, 8 + lv), q = _r(2, 9 + lv * 2);
    final a = d * q;
    return MathQuestion('$a ÷ $d', q, '$d × $q = $a  ⇒  $a ÷ $d = $q');
  }

  MathQuestion _square(int lv) {
    final n = _r(4, 9 + lv * 2);
    return MathQuestion('$n²', n * n, '$n × $n = ${n * n}');
  }

  MathQuestion _percent(int lv) {
    final ps = lv < 3 ? [10, 20, 25, 50] : [5, 10, 15, 20, 25, 30, 50, 75];
    final p = ps[rng.nextInt(ps.length)];
    final base = 20 * _r(1, 4 + lv);
    final ans = base * p ~/ 100;
    return MathQuestion('$p% × $base', ans, '$base × $p = ${base * p},  ${base * p} ÷ 100 = $ans');
  }

  MathQuestion _mixed(int lv) {
    final a = _r(2, 15 + lv * 3), b = _r(2, 9), c = _r(2, 9);
    switch (rng.nextInt(3)) {
      case 0:
        return MathQuestion('$a + $b × $c', a + b * c, '$b × $c = ${b * c},  $a + ${b * c} = ${a + b * c}');
      case 1:
        final k = _r(1, min(a * b - 1, 20));
        return MathQuestion('$a × $b - $k', a * b - k, '$a × $b = ${a * b},  ${a * b} - $k = ${a * b - k}');
      default:
        return MathQuestion('($a + $b) × $c', (a + b) * c, '$a + $b = ${a + b},  ${a + b} × $c = ${(a + b) * c}');
    }
  }

  // --------------------------------------------------------------- target
  /// Builds a puzzle FROM a real expression, so it is always solvable.
  TargetPuzzle target(int level) {
    TargetPuzzle? last;
    for (var attempt = 0; attempt < 600; attempt++) {
      final lv = (level + attempt ~/ 100).clamp(1, 12).toInt();
      final n = lv < 3 ? 3 : (lv < 7 ? 4 : 5);
      final maxN = 8 + lv;
      final nums = List<int>.generate(n, (_) => 1 + rng.nextInt(maxN));
      final order = List<int>.from(nums)..shuffle(rng);

      var value = order[0];
      var expr = '${order[0]}';
      var prec = 3; // 3 = atom, 2 = × ÷, 1 = + -
      for (var i = 1; i < n; i++) {
        final x = order[i];
        final ops = <String>['+', '+'];
        if (value - x > 0) ops.add('-');
        if (x > 1 && value * x <= 300) ops.addAll(['×', '×']);
        if (x > 1 && value % x == 0) ops.add('÷');
        final op = ops[rng.nextInt(ops.length)];
        final high = op == '×' || op == '÷';
        if (high && prec < 2) expr = '($expr)';
        expr = '$expr $op $x';
        prec = high ? 2 : 1;
        switch (op) {
          case '+':
            value += x;
            break;
          case '-':
            value -= x;
            break;
          case '×':
            value *= x;
            break;
          default:
            value ~/= x;
        }
      }
      if (value < 5 || value > 300 || nums.contains(value)) continue;

      final shown = List<int>.from(nums)..shuffle(rng);
      final puzzle = TargetPuzzle(shown, value, expr);
      last = puzzle;
      final sorted = (List<int>.from(nums)..sort()).join(',');
      if (dedup.claim('t|$sorted|$value')) return puzzle;
    }
    return last ?? const TargetPuzzle([2, 3, 4], 14, '2 + 3 × 4');
  }
}
