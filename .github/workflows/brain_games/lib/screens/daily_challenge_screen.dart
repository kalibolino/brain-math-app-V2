import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/progress_store.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'mental_math_screen.dart';
import 'puzzles_screen.dart';
import 'word_problems_screen.dart';

/// Three-stage daily run (mental math, word problem, puzzle).
/// The content is seeded by the date, so it is identical for the whole day.
class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  static const int bonusXp = 100;
  final List<bool> _done = [false, false, false];

  Future<void> _run(int i) async {
    final seed = dailySeed();
    final Widget screen = i == 0
        ? MentalMathScreen(mode: GameMode.daily, seed: seed)
        : (i == 1
            ? WordProblemsScreen(mode: GameMode.daily, seed: seed)
            : PuzzlesScreen(mode: GameMode.daily, seed: seed));
    final ok = await Navigator.of(context)
        .push<bool>(MaterialPageRoute<bool>(builder: (_) => screen));
    if (!mounted) return;
    if (ok == true) {
      setState(() => _done[i] = true);
      if (_done.every((d) => d)) await _complete();
    }
  }

  Future<void> _complete() async {
    final store = context.read<ProgressStore>();
    final s = store.s;
    final first = !store.dailyDoneToday;
    if (first) {
      await store.completeDaily();
      await store.addXp(bonusXp);
    }
    if (!mounted) return;
    await showResultDialog(
      context,
      title: s.t('daily_complete'),
      body: first
          ? '${s.t('daily_bonus', {'n': bonusXp})}\n${store.activeStreak} ${s.t('streak')}'
          : s.t('daily_done'),
      primary: s.t('continue'),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProgressStore>();
    final s = store.s;
    final stages = <({String id, IconData icon, String title})>[
      (id: 'mental', icon: Icons.calculate_rounded, title: s.t('mental_math')),
      (id: 'word', icon: Icons.menu_book_rounded, title: s.t('word_problems')),
      (id: 'puzzle', icon: Icons.extension_rounded, title: s.t('puzzles')),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(s.t('daily_challenge'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              borderColor: tint(AppColors.daily, 0.4),
              fill: tint(AppColors.daily, 0.08),
              child: Row(
                children: [
                  const Icon(Icons.local_fire_department_rounded, color: AppColors.daily, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      store.dailyDoneToday ? s.t('daily_done') : s.t('daily_sub'),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
                    ),
                  ),
                  Text('${store.activeStreak}',
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.daily)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < stages.length; i++) ...[
              Material(
                color: tint(categoryColor(stages[i].id), 0.08),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _run(i),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: tint(categoryColor(stages[i].id), 0.35)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: categoryColor(stages[i].id),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(stages[i].icon, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.t('stage', {'i': i + 1, 'n': 3}),
                                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                              Text(stages[i].title,
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink)),
                            ],
                          ),
                        ),
                        Icon(
                          _done[i] ? Icons.check_circle_rounded : Icons.play_circle_fill_rounded,
                          color: _done[i] ? AppColors.word : categoryColor(stages[i].id),
                          size: 32,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
