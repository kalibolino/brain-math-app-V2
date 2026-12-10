import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/progress_store.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/category_card.dart';
import '../widgets/common.dart';
import 'daily_challenge_screen.dart';
import 'error_review_screen.dart';
import 'mental_math_screen.dart';
import 'puzzles_screen.dart';
import 'word_problems_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GameMode _mode = GameMode.arcade;
  Timer? _timer;
  Duration _left = _untilMidnight();

  static Duration _untilMidnight() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + 1).difference(n);
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _left = _untilMidnight());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _fmt(Duration d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  void _push(Widget w) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProgressStore>();
    final s = store.s;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // ---------------------------------------------------- header
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.t('app_title'),
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.ink),
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    style: const ButtonStyle(visualDensity: VisualDensity.compact),
                    segments: const [
                      ButtonSegment<String>(value: 'ar', label: Text('AR')),
                      ButtonSegment<String>(value: 'fr', label: Text('FR')),
                      ButtonSegment<String>(value: 'en', label: Text('EN')),
                    ],
                    selected: {store.lang},
                    onSelectionChanged: (v) => store.setLang(v.first),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ------------------------------------------------- stats card
            AppCard(
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tint(AppColors.mental, 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text('${store.level}',
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.mental)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.t('level'),
                            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: store.levelProgress,
                            minHeight: 8,
                            color: AppColors.mental,
                            backgroundColor: tint(AppColors.mental, 0.12),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text('${store.xp} / ${store.nextLevelXp} XP',
                              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.local_fire_department_rounded, color: AppColors.daily),
                          const SizedBox(width: 2),
                          Text('${store.activeStreak}',
                              style: const TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.daily)),
                        ],
                      ),
                      Text(s.t('streak'),
                          style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ------------------------------------------- daily challenge
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFB923C), AppColors.daily],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 28),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(s.t('daily_challenge'),
                            style: const TextStyle(
                                color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(s.t('daily_sub'), style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(_fmt(_left),
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          store.dailyDoneToday
                              ? s.t('daily_done')
                              : s.t('daily_resets', {'t': ''}).trim(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.daily,
                    ),
                    onPressed: () => _push(const DailyChallengeScreen()),
                    child: Text(store.dailyDoneToday ? s.t('daily_replay') : s.t('daily_start')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ------------------------------------------------- game modes
            Text(s.t('game_mode'),
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final m in GameMode.values)
                  ChoiceChip(
                    avatar: Icon(
                      m == GameMode.arcade
                          ? Icons.bolt_rounded
                          : (m == GameMode.zen ? Icons.spa_rounded : Icons.calendar_today_rounded),
                      size: 18,
                      color: _mode == m ? AppColors.daily : AppColors.muted,
                    ),
                    label: Text(modeLabel(s, m)),
                    selected: _mode == m,
                    selectedColor: tint(AppColors.daily, 0.20),
                    onSelected: (_) => setState(() => _mode = m),
                  ),
              ],
            ),
            const SizedBox(height: 18),

            // -------------------------------------------- 2x2 category grid
            Text(s.t('categories'),
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.0,
              children: [
                CategoryCard(
                  color: AppColors.mental,
                  icon: Icons.calculate_rounded,
                  title: s.t('mental_math'),
                  subtitle: s.t('mental_sub'),
                  onTap: () => _push(MentalMathScreen(
                      mode: _mode, seed: _mode == GameMode.daily ? dailySeed() : null)),
                ),
                CategoryCard(
                  color: AppColors.puzzle,
                  icon: Icons.extension_rounded,
                  title: s.t('puzzles'),
                  subtitle: s.t('puzzles_sub'),
                  onTap: () => _push(PuzzlesScreen(
                      mode: _mode, seed: _mode == GameMode.daily ? dailySeed() : null)),
                ),
                CategoryCard(
                  color: AppColors.word,
                  icon: Icons.menu_book_rounded,
                  title: s.t('word_problems'),
                  subtitle: s.t('word_sub'),
                  onTap: () => _push(WordProblemsScreen(
                      mode: _mode, seed: _mode == GameMode.daily ? dailySeed() : null)),
                ),
                CategoryCard(
                  color: AppColors.danger,
                  icon: Icons.rate_review_rounded,
                  title: s.t('error_review'),
                  subtitle: s.t('error_sub', {'n': store.errors.length}),
                  badge: store.errors.length,
                  onTap: () => _push(const ErrorReviewScreen()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
