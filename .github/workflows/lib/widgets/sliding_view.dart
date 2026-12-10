import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/progress_store.dart';
import '../core/theme.dart';
import '../generators/puzzle_generators.dart';
import '../models/models.dart';

class SlidingView extends StatefulWidget {
  final SlidingPuzzle puzzle;
  final Color color;
  final VoidCallback onSolved;
  const SlidingView({super.key, required this.puzzle, required this.color, required this.onSolved});

  @override
  State<SlidingView> createState() => _SlidingViewState();
}

class _SlidingViewState extends State<SlidingView> {
  late List<int> _tiles;
  int _moves = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _tiles = List<int>.from(widget.puzzle.tiles);
  }

  void _tap(int i) {
    if (_done) return;
    final n = widget.puzzle.size;
    final b = _tiles.indexOf(0);
    final dist = (i ~/ n - b ~/ n).abs() + (i % n - b % n).abs();
    if (dist != 1) return;
    setState(() {
      _tiles[b] = _tiles[i];
      _tiles[i] = 0;
      _moves++;
      _done = SlidingPuzzleGenerator.isSolved(_tiles);
    });
    if (_done) widget.onSolved();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ProgressStore>().s;
    final n = widget.puzzle.size;
    return Column(
      children: [
        Text(s.t('moves', {'n': _moves}),
            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.muted)),
        const SizedBox(height: 10),
        // Boards always stay left-to-right so the number order is identical in Arabic.
        Directionality(
          textDirection: TextDirection.ltr,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: tint(widget.color, 0.10),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: GridView.count(
                  crossAxisCount: n,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (var i = 0; i < _tiles.length; i++)
                      _tiles[i] == 0
                          ? const SizedBox.shrink()
                          : Material(
                              color: widget.color,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _tap(i),
                                child: Center(
                                  child: Text(
                                    '${_tiles[i]}',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: n == 3 ? 34 : 26,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
