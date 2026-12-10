import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/progress_store.dart';
import '../core/theme.dart';
import '../generators/dedup.dart';
import '../generators/word_problem_generator.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/number_pad.dart';

class WordProblemsScreen extends StatefulWidget {
  final GameMode mode;
  final int? seed;
  const WordProblemsScreen({super.key, required this.mode, this.seed});

  @override
  State<WordProblemsScreen> createState() => _WordProblemsScreenState();
}

class _WordProblemsScreenState extends State<WordProblemsScreen> {
  static const int _dailyCount = 3;
  static const Color _color = AppColors.word;

  late final WordProblemGenerator _gen;
  WordProblem? _p;
  int _hints = 0, _attempts = 0, _asked = 0, _solved = 0, _score = 0, _seconds = 0;
  String _input = '';
  bool _revealed = false;
  bool? _ok;
  String _feedback = '';
  Timer? _timer;

  bool get _isDaily => widget.mode == GameMode.daily;
  bool get _isArcade => widget.mode == GameMode.arcade;

  @override
  void initState() {
    super.initState();
    final seed = widget.seed;
    _gen = (_isDaily && seed != null)
        ? WordProblemGenerator(rng: Random(seed), dedup: Dedup())
        : WordProblemGenerator();
    _newProblem();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Mutation only (callers wrap in setState when needed).
  void _newProblem() {
    final store = context.read<ProgressStore>();
    _p = _gen.next(store.lang, _isDaily ? 3 : store.level);
    _hints = 0;
    _attempts = 0;
    _input = '';
    _revealed = false;
    _ok = null;
    _feedback = '';
    _timer?.cancel();
    if (_isArcade) {
      _seconds = 60;
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted || _revealed) return;
        setState(() => _seconds--);
        if (_seconds <= 0) _reveal(false, user: '—');
      });
    }
  }

  void _check() {
    if (_revealed) return;
    final v = int.tryParse(_input);
    if (v == null) return;
    if (v == _p!.answer) {
      _reveal(true);
      return;
    }
    _attempts++;
    if (_attempts >= 2) {
      _reveal(false, user: _input);
    } else {
      setState(() {
        _ok = false;
        _feedback = context.read<ProgressStore>().s.t('try_again');
        _input = '';
      });
    }
  }

  void _reveal(bool ok, {String user = ''}) {
    if (_revealed) return;
    _timer?.cancel();
    final store = context.read<ProgressStore>();
    final s = store.s;
    final p = _p!;
    var xp = 0;
    if (ok) {
      xp = max(10, 30 - _hints * 10) + (_isArcade ? max(0, _seconds) ~/ 10 : 0);
      _solved++;
      _score += xp;
      store.addXp(xp).then((up) {
        if (up && mounted) toast(context, s.t('level_up', {'n': store.level}));
      });
    } else {
      store.logError(ErrorEntry(
        category: 'word',
        question: p.text,
        userAnswer: user.isEmpty ? '—' : user,
        correctAnswer: '${p.answer} ${p.unit}',
        explanation: p.explanation,
        time: DateTime.now().millisecondsSinceEpoch,
      ));
    }
    setState(() {
      _asked++;
      _revealed = true;
      _ok = ok;
      _feedback = ok
          ? '${s.t('correct_msg')}  ${s.t('xp_gain', {'n': xp})}'
          : s.t('answer_is', {'a': '${p.answer} ${p.unit}'});
    });
  }

  Future<void> _next() async {
    if (_isDaily && _asked >= _dailyCount) {
      final s = context.read<ProgressStore>().s;
      await showResultDialog(
        context,
        title: s.t('round_over'),
        body: s.t('daily_set_done', {'n': _solved}),
        primary: s.t('continue'),
      );
      if (mounted) Navigator.of(context).pop(true);
      return;
    }
    setState(_newProblem);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProgressStore>();
    final s = store.s;
    final p = _p!;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('word_problems')),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${s.t('score')}: $_score',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                  Text(
                    _isDaily
                        ? s.t('stage', {'i': min(_asked + 1, _dailyCount), 'n': _dailyCount})
                        : s.t('solved_count', {'n': _solved}),
                    style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              AppCard(
                borderColor: tint(_color, 0.35),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.text,
                        style: const TextStyle(
                            fontSize: 18, height: 1.55, fontWeight: FontWeight.w600, color: AppColors.ink)),
                    const SizedBox(height: 12),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Center(
                        child: Text(
                          '${_input.isEmpty ? '?' : _input} ${p.unit}',
                          style: const TextStyle(
                              fontSize: 32, fontWeight: FontWeight.w900, color: _color),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_hints >= 1) ...[
                const SizedBox(height: 8),
                _hintCard('1', p.hint1),
              ],
              if (_hints >= 2) ...[
                const SizedBox(height: 8),
                _hintCard('2', p.hint2, ltr: true),
              ],
              const SizedBox(height: 10),
              if (_feedback.isNotEmpty) FeedbackBanner(text: _feedback, ok: _ok == true),
              if (_revealed) ...[
                const SizedBox(height: 8),
                AppCard(
                  borderColor: tint(_color, 0.35),
                  fill: tint(_color, 0.06),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.t('explanation'),
                          style: const TextStyle(fontWeight: FontWeight.w800, color: _color)),
                      const SizedBox(height: 6),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(p.explanation, style: const TextStyle(height: 1.6)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: _color),
                    onPressed: _next,
                    child: Text(s.t('next')),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _hints >= 2 ? null : () => setState(() => _hints++),
                        icon: const Icon(Icons.lightbulb_outline_rounded),
                        label: Text(s.t('hint', {'n': _hints}), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _reveal(false, user: _input),
                        icon: const Icon(Icons.visibility_outlined),
                        label: Text(s.t('show_answer'), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                NumberPad(
                  color: _color,
                  onKey: (k) => setState(() => _input = NumberPad.apply(_input, k)),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: _color),
                    onPressed: _check,
                    child: Text(s.t('check')),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _hintCard(String n, String text, {bool ltr = false}) {
    final child = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.lightbulb_rounded, color: AppColors.daily, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(height: 1.45, fontWeight: FontWeight.w600))),
      ],
    );
    return AppCard(
      padding: const EdgeInsets.all(12),
      borderColor: tint(AppColors.daily, 0.4),
      fill: tint(AppColors.daily, 0.07),
      child: ltr ? Directionality(textDirection: TextDirection.ltr, child: child) : child,
    );
  }
}
