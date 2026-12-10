import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/progress_store.dart';
import '../core/theme.dart';
import '../models/models.dart';

class SudokuView extends StatefulWidget {
  final SudokuPuzzle puzzle;
  final Color color;
  final VoidCallback onSolved;
  const SudokuView({super.key, required this.puzzle, required this.color, required this.onSolved});

  @override
  State<SudokuView> createState() => _SudokuViewState();
}

class _SudokuViewState extends State<SudokuView> {
  late List<List<int>> _g;
  int _sr = -1, _sc = -1;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _g = widget.puzzle.grid.map((r) => List<int>.from(r)).toList();
  }

  bool _given(int r, int c) => widget.puzzle.grid[r][c] != 0;

  bool _conflict(int r, int c) {
    final v = _g[r][c];
    if (v == 0) return false;
    for (var i = 0; i < 4; i++) {
      if (i != c && _g[r][i] == v) return true;
      if (i != r && _g[i][c] == v) return true;
    }
    final br = (r ~/ 2) * 2, bc = (c ~/ 2) * 2;
    for (var i = br; i < br + 2; i++) {
      for (var j = bc; j < bc + 2; j++) {
        if ((i != r || j != c) && _g[i][j] == v) return true;
      }
    }
    return false;
  }

  void _set(int v) {
    if (_done || _sr < 0 || _given(_sr, _sc)) return;
    setState(() => _g[_sr][_sc] = v);
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        if (_g[r][c] != widget.puzzle.solution[r][c]) return;
      }
    }
    _done = true;
    widget.onSolved();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ProgressStore>().s;
    final color = widget.color;
    const thick = 2.5, thin = 0.5;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Column(
              children: [
                for (var r = 0; r < 4; r++)
                  Row(
                    children: [
                      for (var c = 0; c < 4; c++)
                        Expanded(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: GestureDetector(
                              onTap: () => setState(() {
                                _sr = r;
                                _sc = c;
                              }),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: (r == _sr && c == _sc)
                                      ? tint(color, 0.22)
                                      : (_given(r, c) ? const Color(0xFFF1F2F6) : Colors.white),
                                  border: Border(
                                    top: BorderSide(width: r % 2 == 0 ? thick : thin, color: AppColors.ink),
                                    left: BorderSide(width: c % 2 == 0 ? thick : thin, color: AppColors.ink),
                                    right: BorderSide(width: c == 3 ? thick : thin, color: AppColors.ink),
                                    bottom: BorderSide(width: r == 3 ? thick : thin, color: AppColors.ink),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    _g[r][c] == 0 ? '' : '${_g[r][c]}',
                                    style: TextStyle(
                                      fontSize: 30,
                                      fontWeight: _given(r, c) ? FontWeight.w800 : FontWeight.w600,
                                      color: _conflict(r, c)
                                          ? AppColors.danger
                                          : (_given(r, c) ? AppColors.ink : color),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Row(
              children: [
                for (var v = 1; v <= 4; v++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: color),
                        onPressed: () => _set(v),
                        child: Text('$v', style: const TextStyle(fontSize: 20)),
                      ),
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: OutlinedButton(
                      onPressed: () => _set(0),
                      child: Directionality(
                        textDirection: Directionality.of(context),
                        child: Text(s.t('erase'), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
