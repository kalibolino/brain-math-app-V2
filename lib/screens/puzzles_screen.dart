import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/progress_store.dart';
import '../core/theme.dart';
import '../generators/dedup.dart';
import '../generators/puzzle_generators.dart';
import '../localization/app_strings.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/matchstick_view.dart';
import '../widgets/sliding_view.dart';
import '../widgets/sudoku_view.dart';

class PuzzlesScreen extends StatefulWidget {
  final GameMode mode;
  final int? seed;
  const PuzzlesScreen({super.key, required this.mode, this.seed});

  @override
  State<PuzzlesScreen> createState() => _PuzzlesScreenState();
}

class _PuzzlesScreenState extends State<PuzzlesScreen> {
  static const Color _color = AppColors.puzzle;

  late final SlidingPuzzleGenerator _sliding;
  late final SudokuGenerator _sudoku;
  late final MatchstickGenerator _match;

  PuzzleType _type = PuzzleType.sliding3;
  Object? _puzzle;
  int _puzzleId = 0, _solvedCount = 0, _score = 0, _seconds = 60;
  bool _solved = false;
  Timer? _timer;

  bool get _isDaily => widget.mode == GameMode.daily;
  bool get _isArcade => widget.mode == GameMode.arcade;

  @override
  void initState() {
    super.initState();
    final seed = widget.seed;
    if (_isDaily && seed != null) {
      final rng = Random(seed);
      final dedup = Dedup();
      _sliding = SlidingPuzzleGenerator(rng: rng, dedup: dedup);
      _sudoku = SudokuGenerator(rng: rng, dedup: dedup);
      _match = MatchstickGenerator(rng: rng, dedup: dedup);
      _type = PuzzleType.values[seed % PuzzleType.values.length];
    } else {
      _sliding = SlidingPuzzleGenerator();
      _sudoku = SudokuGenerator();
      _match = MatchstickGenerator();
    }
    _newPuzzle();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _label(AppStrings s, PuzzleType t) {
    switch (t) {
      case PuzzleType.sliding3:
        return s.t('sliding3');
      case PuzzleType.sliding4:
        return s.t('sliding4');
      case PuzzleType.sudoku:
        return s.t('sudoku');
      case PuzzleType.matchstick:
        return s.t('matchstick');
    }
  }

  String _instruction(AppStrings s) {
    switch (_type) {
      case PuzzleType.sliding3:
      case PuzzleType.sliding4:
        return s.t('slide_instr');
      case PuzzleType.sudoku:
        return s.t('sudoku_instr');
      case PuzzleType.matchstick:
        return s.t('match_instr');
    }
  }

  int _baseXp() {
    switch (_type) {
      case PuzzleType.sliding3:
        return 40;
      case PuzzleType.sliding4:
        return 80;
      case PuzzleType.sudoku:
        return 50;
      case PuzzleType.matchstick:
        return 40;
    }
  }

  // Mutation only (callers wrap in setState when needed).
  void _newPuzzle() {
    final easy = _isArcade;
    switch (_type) {
      case PuzzleType.sliding3:
        _puzzle = _sliding.next(3, easy: easy);
        break;
      case PuzzleType.sliding4:
        _puzzle = _sliding.next(4, easy: easy);
        break;
      case PuzzleType.sudoku:
        _puzzle = _sudoku.next(blanks: easy ? 6 : 9);
        break;
      case PuzzleType.matchstick:
        _puzzle = _match.next();
        break;
    }
    _puzzleId++;
    _solved = false;
    _timer?.cancel();
    if (_isArcade) {
      _seconds = 60;
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted || _solved) return;
        setState(() => _seconds--);
        if (_seconds <= 0) {
          t.cancel();
          _timeUp();
        }
      });
    }
  }

  ({String question, String answer}) _describe(AppStrings s) {
    final p = _puzzle;
    if (p is MatchstickPuzzle) {
      return (
        question: '${s.t('matchstick')}: ${MatchstickGenerator.show(p.masks)}',
        answer: MatchstickGenerator.show(p.solution),
      );
    }
    if (p is SudokuPuzzle) {
      String rows(List<List<int>> g, {bool blanks = false}) =>
          g.map((r) => r.map((v) => (blanks && v == 0) ? '.' : '$v').join(' ')).join('  /  ');
      return (question: '${s.t('sudoku')}: ${rows(p.grid, blanks: true)}', answer: rows(p.solution));
    }
    final sp = p as SlidingPuzzle;
    final n = sp.size * sp.size;
    return (
      question: '${_label(s, _type)}: ${sp.tiles.map((t) => t == 0 ? '_' : '$t').join(' ')}',
      answer: List<int>.generate(n - 1, (i) => i + 1).join(' ') + ' _',
    );
  }

  Future<void> _timeUp() async {
    if (_solved) return;
    final store = context.read<ProgressStore>();
    final s = store.s;
    final d = _describe(s);
    store.logError(ErrorEntry(
      category: 'puzzle',
      question: d.question,
      userAnswer: '—',
      correctAnswer: d.answer,
      explanation: '',
      time: DateTime.now().millisecondsSinceEpoch,
    ));
    final again = await showResultDialog(
      context,
      title: s.t('time_up'),
      body: s.t('solved_count', {'n': _solvedCount}),
      primary: s.t('new_puzzle'),
      secondary: s.t('home'),
    );
    if (!mounted) return;
    if (again) {
      setState(_newPuzzle);
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _onSolved() async {
    if (_solved) return;
    _timer?.cancel();
    final store = context.read<ProgressStore>();
    final s = store.s;
    final xp = _baseXp() + (_isArcade ? max(0, _seconds) ~/ 5 : 0);
    setState(() {
      _solved = true;
      _solvedCount++;
      _score += xp;
    });
    store.addXp(xp).then((up) {
      if (up && mounted) toast(context, s.t('level_up', {'n': store.level}));
    });
    final next = await showResultDialog(
      context,
      title: s.t('puzzle_solved'),
      body: s.t('xp_gain', {'n': xp}),
      primary: _isDaily ? s.t('continue') : s.t('new_puzzle'),
      secondary: _isDaily ? null : s.t('home'),
    );
    if (!mounted) return;
    if (_isDaily) {
      Navigator.of(context).pop(true);
    } else if (next) {
      setState(_newPuzzle);
    } else {
      Navigator.of(context).pop();
    }
  }

  Widget _board() {
    final key = ValueKey('$_type-$_puzzleId');
    final p = _puzzle;
    if (p is SlidingPuzzle) {
      return SlidingView(key: key, puzzle: p, color: _color, onSolved: _onSolved);
    }
    if (p is SudokuPuzzle) {
      return SudokuView(key: key, puzzle: p, color: _color, onSolved: _onSolved);
    }
    return MatchstickView(key: key, puzzle: p as MatchstickPuzzle, color: _color, onSolved: _onSolved);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProgressStore>();
    final s = store.s;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('puzzles')),
        actions: [
          if (_isArcade)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: TimerChip(seconds: _seconds, color: _color, warn: _seconds <= 10),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (!_isDaily)
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final t in PuzzleType.values)
                      ChoiceChip(
                        label: Text(_label(s, t)),
                        selected: _type == t,
                        selectedColor: tint(_color, 0.2),
                        onSelected: (_) {
                          if (_type != t) {
                            setState(() {
                              _type = t;
                              _newPuzzle();
                            });
                          }
                        },
                      ),
                  ],
                ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${s.t('score')}: $_score',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                  Text(
                    _isDaily ? _label(s, _type) : s.t('solved_count', {'n': _solvedCount}),
                    style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(_instruction(s),
                  textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 14),
              _board(),
              const SizedBox(height: 18),
              if (!_isDaily)
                OutlinedButton.icon(
                  onPressed: () => setState(_newPuzzle),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(s.t('new_puzzle')),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
