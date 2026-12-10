import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/progress_store.dart';
import '../core/theme.dart';
import '../generators/dedup.dart';
import '../generators/expression.dart';
import '../generators/mental_math_generator.dart';
import '../localization/app_strings.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/number_pad.dart';

enum MathKind { rapid, target }

class _Tok {
  final String text;
  final int? idx; // index of the source number, null for operators
  const _Tok(this.text, [this.idx]);
}

class MentalMathScreen extends StatefulWidget {
  final GameMode mode;
  final int? seed;
  const MentalMathScreen({super.key, required this.mode, this.seed});

  @override
  State<MentalMathScreen> createState() => _MentalMathScreenState();
}

class _MentalMathScreenState extends State<MentalMathScreen> {
  static const int _dailyCount = 5;
  static const List<MathKind> _dailyKinds = [
    MathKind.rapid,
    MathKind.rapid,
    MathKind.target,
    MathKind.rapid,
    MathKind.target,
  ];
  static const Color _color = AppColors.mental;

  late final MentalMathGenerator _gen;
  MathKind _kind = MathKind.rapid;
  MathQuestion? _q;
  TargetPuzzle? _tp;
  String _input = '';
  final List<_Tok> _tokens = [];
  int _score = 0, _correct = 0, _asked = 0, _seconds = 0, _epoch = 0;
  Timer? _timer;
  bool _revealed = false, _finished = false;
  bool? _lastOk;
  String _feedback = '';

  bool get _isDaily => widget.mode == GameMode.daily;
  bool get _isArcade => widget.mode == GameMode.arcade;

  @override
  void initState() {
    super.initState();
    final seed = widget.seed;
    _gen = (_isDaily && seed != null)
        ? MentalMathGenerator(rng: Random(seed), dedup: Dedup())
        : MentalMathGenerator();
    _startRound();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Mutation only (callers wrap in setState when needed).
  void _startRound() {
    _timer?.cancel();
    _epoch++;
    _score = 0;
    _correct = 0;
    _asked = 0;
    _finished = false;
    _seconds = _isArcade ? 60 : 0;
    _prepare();
    if (widget.mode != GameMode.zen) {
      _timer = Timer.periodic(const Duration(seconds: 1), _tick);
    }
  }

  void _tick(Timer t) {
    if (!mounted || _finished) return;
    setState(() => _seconds += _isArcade ? -1 : 1);
    if (_isArcade && _seconds <= 0) _finish();
  }

  void _prepare() {
    if (_isDaily) _kind = _dailyKinds[min(_asked, _dailyCount - 1)];
    final level = _isDaily ? 3 : context.read<ProgressStore>().level;
    _input = '';
    _tokens.clear();
    _revealed = false;
    _lastOk = null;
    _feedback = '';
    if (_kind == MathKind.rapid) {
      _q = _gen.rapid(level);
      _tp = null;
    } else {
      _tp = _gen.target(level);
      _q = null;
    }
  }

  void _submit() {
    if (_revealed || _finished) return;
    final store = context.read<ProgressStore>();
    final s = store.s;
    final bool ok;
    final String user, correctText, question, expl;

    if (_kind == MathKind.rapid) {
      final v = int.tryParse(_input);
      if (v == null) return;
      final q = _q!;
      ok = v == q.answer;
      user = _input;
      correctText = '${q.answer}';
      question = '${q.prompt} = ?';
      expl = q.explanation;
    } else {
      final tp = _tp!;
      final val = ExprEval.evaluate(_tokens.map((t) => t.text).toList());
      if (val == null) {
        setState(() {
          _feedback = s.t('invalid_expr');
          _lastOk = false;
        });
        return;
      }
      ok = (val - tp.target).abs() < 1e-9;
      final shown = val == val.roundToDouble() ? val.toInt().toString() : val.toStringAsFixed(2);
      user = '${_tokens.map((t) => t.text).join(' ')} = $shown';
      correctText = '${tp.solution} = ${tp.target}';
      question = '${tp.numbers.join(', ')}  →  ${tp.target}';
      expl = '${tp.solution} = ${tp.target}';
    }

    _asked++;
    var xp = 0;
    if (ok) {
      _correct++;
      xp = _kind == MathKind.rapid ? 10 : 25;
      _score += xp;
      store.addXp(xp).then((up) {
        if (up && mounted) toast(context, s.t('level_up', {'n': store.level}));
      });
    } else {
      store.logError(ErrorEntry(
        category: 'mental',
        question: question,
        userAnswer: user,
        correctAnswer: correctText,
        explanation: expl,
        time: DateTime.now().millisecondsSinceEpoch,
      ));
    }
    setState(() {
      _revealed = true;
      _lastOk = ok;
      _feedback = ok
          ? '${s.t('correct_msg')}  ${s.t('xp_gain', {'n': xp})}'
          : s.t('answer_is', {'a': correctText});
    });
    _afterAnswer(ok);
  }

  void _afterAnswer(bool ok) {
    // Correct answers (and every answer in Arcade) advance automatically.
    if (!ok && !_isArcade) return;
    final e = _epoch;
    Future.delayed(Duration(milliseconds: ok ? 500 : 1400), () {
      if (mounted && e == _epoch && !_finished) _advance();
    });
  }

  void _advance() {
    if (_isDaily && _asked >= _dailyCount) {
      _finish();
      return;
    }
    setState(_prepare);
  }

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    final s = context.read<ProgressStore>().s;
    if (mounted) setState(() {});
    final again = await showResultDialog(
      context,
      title: _isDaily ? s.t('round_over') : s.t('time_up'),
      body: _isDaily ? s.t('daily_set_done', {'n': _correct}) : s.t('final_score', {'n': _score}),
      primary: _isDaily ? s.t('continue') : s.t('play_again'),
      secondary: _isDaily ? null : s.t('home'),
    );
    if (!mounted) return;
    if (_isDaily) {
      Navigator.of(context).pop(true);
    } else if (again) {
      setState(_startRound);
    } else {
      Navigator.of(context).pop();
    }
  }

  // ------------------------------------------------------------------ UI
  Widget _keyButton(String label, VoidCallback? onTap, {bool wide = false}) {
    return SizedBox(
      width: wide ? 64 : 52,
      height: 48,
      child: FilledButton.tonal(
        style: FilledButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: onTap,
        child: Text(label, style: const TextStyle(fontSize: 20)),
      ),
    );
  }

  Widget _targetBoard(AppStrings s) {
    final tp = _tp!;
    final used = _tokens.where((t) => t.idx != null).map((t) => t.idx!).toSet();
    final locked = _revealed;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          Text('${s.t('target_label')}: ${tp.target}',
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: _color)),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tint(_color, 0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _tokens.isEmpty ? '...' : _tokens.map((t) => t.text).join(' '),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < tp.numbers.length; i++)
                _keyButton(
                  '${tp.numbers[i]}',
                  (used.contains(i) || locked)
                      ? null
                      : () => setState(() => _tokens.add(_Tok('${tp.numbers[i]}', i))),
                  wide: true,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final op in ['+', '-', '×', '÷', '(', ')'])
                _keyButton(op, locked ? null : () => setState(() => _tokens.add(_Tok(op)))),
              _keyButton('←', locked || _tokens.isEmpty ? null : () => setState(() => _tokens.removeLast())),
              _keyButton('C', locked ? null : () => setState(() => _tokens.clear())),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProgressStore>();
    final s = store.s;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('mental_math')),
        actions: [
          if (widget.mode != GameMode.zen)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: TimerChip(seconds: _seconds, color: _color, warn: _isArcade && _seconds <= 10),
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
                  children: [
                    for (final k in MathKind.values)
                      ChoiceChip(
                        label: Text(k == MathKind.rapid ? s.t('rapid') : s.t('target')),
                        selected: _kind == k,
                        selectedColor: tint(_color, 0.2),
                        onSelected: (_) {
                          if (_kind != k) {
                            setState(() {
                              _kind = k;
                              _startRound();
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
                    _isDaily
                        ? s.t('stage', {'i': min(_asked + 1, _dailyCount), 'n': _dailyCount})
                        : '${s.t('correct')}: $_correct',
                    style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              AppCard(
                borderColor: tint(_color, 0.35),
                child: _kind == MathKind.rapid && _q != null
                    ? Directionality(
                        textDirection: TextDirection.ltr,
                        child: Column(
                          children: [
                            Text('${_q!.prompt} = ?',
                                style: const TextStyle(
                                    fontSize: 40, fontWeight: FontWeight.w900, color: AppColors.ink)),
                            const SizedBox(height: 8),
                            Text(_input.isEmpty ? ' ' : _input,
                                style: const TextStyle(
                                    fontSize: 34, fontWeight: FontWeight.w800, color: _color)),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          Text(s.t('target_instr'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.muted)),
                          const SizedBox(height: 10),
                          if (_tp != null) _targetBoard(s),
                        ],
                      ),
              ),
              const SizedBox(height: 10),
              if (_feedback.isNotEmpty) FeedbackBanner(text: _feedback, ok: _lastOk == true),
              if (_revealed && _lastOk == false && !_isArcade) ...[
                const SizedBox(height: 8),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      _kind == MathKind.rapid ? _q!.explanation : _tp!.solution,
                      style: const TextStyle(height: 1.5, color: AppColors.muted),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _color),
                  onPressed: _advance,
                  child: Text(s.t('next')),
                ),
              ],
              const SizedBox(height: 10),
              if (_kind == MathKind.rapid)
                NumberPad(
                  color: _color,
                  allowMinus: true,
                  enabled: !_revealed,
                  onKey: (k) => setState(() => _input = NumberPad.apply(_input, k)),
                ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _color),
                  onPressed: _revealed ? null : _submit,
                  child: Text(s.t('check')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
