import 'dart:math';

import '../models/models.dart';
import 'dedup.dart';

// ====================================================================
// Sliding tiles (3x3 / 4x4) - scrambled by legal moves => always solvable
// ====================================================================
class SlidingPuzzleGenerator {
  final Random rng;
  final Dedup dedup;

  SlidingPuzzleGenerator({Random? rng, Dedup? dedup})
      : rng = rng ?? Random(),
        dedup = dedup ?? _shared;

  static final Dedup _shared = Dedup();

  SlidingPuzzle next(int size, {bool easy = false}) {
    final n = size * size;
    var tiles = <int>[];
    for (var attempt = 0; attempt < 200; attempt++) {
      tiles = List<int>.generate(n, (i) => (i + 1) % n);
      var blank = n - 1;
      var prev = -1;
      final steps = (easy ? size * 6 : size * size * 7) + rng.nextInt(6);
      for (var s = 0; s < steps; s++) {
        final options = _neighbors(blank, size).where((x) => x != prev).toList();
        final to = options[rng.nextInt(options.length)];
        tiles[blank] = tiles[to];
        tiles[to] = 0;
        prev = blank;
        blank = to;
      }
      if (isSolved(tiles)) continue;
      if (dedup.claim('s$size|${tiles.join(',')}')) break;
    }
    return SlidingPuzzle(size, tiles);
  }

  static bool isSolved(List<int> tiles) {
    final n = tiles.length;
    for (var i = 0; i < n; i++) {
      if (tiles[i] != (i + 1) % n) return false;
    }
    return true;
  }

  static List<int> _neighbors(int i, int size) {
    final r = i ~/ size, c = i % size;
    return [
      if (r > 0) i - size,
      if (r < size - 1) i + size,
      if (c > 0) i - 1,
      if (c < size - 1) i + 1,
    ];
  }
}

// ====================================================================
// Mini-Sudoku 4x4 (2x2 boxes) - unique-solution puzzles
// ====================================================================
class SudokuGenerator {
  final Random rng;
  final Dedup dedup;

  SudokuGenerator({Random? rng, Dedup? dedup})
      : rng = rng ?? Random(),
        dedup = dedup ?? _shared;

  static final Dedup _shared = Dedup();

  SudokuPuzzle next({int blanks = 9}) {
    late SudokuPuzzle result;
    for (var attempt = 0; attempt < 200; attempt++) {
      final sol = _fullGrid();
      final grid = sol.map((r) => List<int>.from(r)).toList();
      final cells = List<int>.generate(16, (i) => i)..shuffle(rng);
      var removed = 0;
      for (final c in cells) {
        if (removed >= blanks) break;
        final r = c ~/ 4, cc = c % 4;
        final saved = grid[r][cc];
        grid[r][cc] = 0;
        if (_count(grid, 2) == 1) {
          removed++;
        } else {
          grid[r][cc] = saved;
        }
      }
      result = SudokuPuzzle(grid, sol);
      if (removed < blanks - 2) continue;
      final key = grid.expand((r) => r).join();
      if (dedup.claim('u|$key')) break;
    }
    return result;
  }

  List<List<int>> _fullGrid() {
    final digits = [1, 2, 3, 4]..shuffle(rng);
    final rows = _order();
    final cols = _order();
    return List.generate(4, (r) {
      return List.generate(4, (c) {
        final rr = rows[r], cc = cols[c];
        return digits[(2 * (rr % 2) + rr ~/ 2 + cc) % 4];
      });
    });
  }

  List<int> _order() {
    final bands = [0, 1]..shuffle(rng);
    final out = <int>[];
    for (final b in bands) {
      final p = [0, 1]..shuffle(rng);
      for (final x in p) {
        out.add(b * 2 + x);
      }
    }
    return out;
  }

  static bool _ok(List<List<int>> g, int r, int c, int v) {
    for (var i = 0; i < 4; i++) {
      if (g[r][i] == v || g[i][c] == v) return false;
    }
    final br = (r ~/ 2) * 2, bc = (c ~/ 2) * 2;
    for (var i = 0; i < 2; i++) {
      for (var j = 0; j < 2; j++) {
        if (g[br + i][bc + j] == v) return false;
      }
    }
    return true;
  }

  static int _count(List<List<int>> g, int limit) {
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        if (g[r][c] != 0) continue;
        var total = 0;
        for (var v = 1; v <= 4; v++) {
          if (_ok(g, r, c, v)) {
            g[r][c] = v;
            total += _count(g, limit - total);
            g[r][c] = 0;
            if (total >= limit) return total;
          }
        }
        return total;
      }
    }
    return 1;
  }
}

// ====================================================================
// Matchstick equations "a ± b = c" on seven-segment digits.
// A puzzle is built by taking a TRUE equation and moving ONE stick, so a
// one-move solution always exists.
// ====================================================================
class MatchstickGenerator {
  final Random rng;
  final Dedup dedup;

  MatchstickGenerator({Random? rng, Dedup? dedup})
      : rng = rng ?? Random(),
        dedup = dedup ?? _shared;

  static final Dedup _shared = Dedup();

  /// Segment bits: a=1 b=2 c=4 d=8 e=16 f=32 g=64 for digits 0-9.
  static const List<int> digitMasks = [63, 6, 91, 79, 102, 109, 125, 7, 127, 111];

  /// Segments per slot: digit1, operator, digit2, digit3.
  static const List<int> slotBits = [7, 2, 7, 7];

  static int digitOf(int mask) => digitMasks.indexOf(mask);

  static bool validSlot(int slot, int mask) =>
      slot == 1 ? (mask == 1 || mask == 3) : digitMasks.contains(mask);

  /// null when some symbol is not a legal digit / operator.
  static bool? isTrue(List<int> m) {
    for (var i = 0; i < 4; i++) {
      if (!validSlot(i, m[i])) return null;
    }
    final a = digitOf(m[0]), b = digitOf(m[2]), c = digitOf(m[3]);
    final r = m[1] == 3 ? a + b : a - b;
    return r == c;
  }

  static String show(List<int> m) {
    String d(int mask) {
      final v = digitOf(mask);
      return v < 0 ? '?' : '$v';
    }

    final op = m[1] == 3 ? '+' : (m[1] == 1 ? '-' : '?');
    return '${d(m[0])}$op${d(m[2])}=${d(m[3])}';
  }

  MatchstickPuzzle next() {
    MatchstickPuzzle? any;
    for (var attempt = 0; attempt < 500; attempt++) {
      final a = rng.nextInt(10), b = rng.nextInt(10);
      final plus = rng.nextBool();
      final c = plus ? a + b : a - b;
      if (c < 0 || c > 9) continue;
      final solved = [digitMasks[a], plus ? 3 : 1, digitMasks[b], digitMasks[c]];

      final options = <List<int>>[];
      for (var i = 0; i < 4; i++) {
        for (var p = 0; p < slotBits[i]; p++) {
          if (((solved[i] >> p) & 1) == 0) continue;
          for (var j = 0; j < 4; j++) {
            for (var q = 0; q < slotBits[j]; q++) {
              if (((solved[j] >> q) & 1) == 1) continue;
              final m = List<int>.from(solved);
              m[i] &= ~(1 << p);
              m[j] |= (1 << q);
              if (isTrue(m) == false) options.add(m);
            }
          }
        }
      }
      if (options.isEmpty) continue;
      options.shuffle(rng);
      any ??= MatchstickPuzzle(options.first, solved);
      for (final m in options) {
        if (dedup.claim('m|${m.join(',')}')) return MatchstickPuzzle(m, solved);
      }
    }
    return any ?? const MatchstickPuzzle([63, 1, 63, 127], [63, 3, 63, 63]);
  }
}
