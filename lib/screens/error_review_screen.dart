import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/progress_store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class ErrorReviewScreen extends StatelessWidget {
  const ErrorReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProgressStore>();
    final s = store.s;
    final errors = store.errors;

    String catName(String id) =>
        id == 'puzzle' ? s.t('puzzles') : (id == 'word' ? s.t('word_problems') : s.t('mental_math'));

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('error_review')),
        actions: [
          if (errors.isNotEmpty)
            TextButton(onPressed: store.clearErrors, child: Text(s.t('clear_all'))),
        ],
      ),
      body: errors.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified_rounded, size: 64, color: AppColors.word),
                    const SizedBox(height: 12),
                    Text(s.t('no_errors'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: errors.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final e = errors[i];
                final c = categoryColor(e.category);
                return AppCard(
                  borderColor: tint(c, 0.4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: tint(c, 0.14), borderRadius: BorderRadius.circular(10)),
                        child: Text(catName(e.category),
                            style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 12)),
                      ),
                      const SizedBox(height: 10),
                      Text(e.question,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700, height: 1.4)),
                      const SizedBox(height: 10),
                      _line(s.t('your_answer'), e.userAnswer, AppColors.danger),
                      const SizedBox(height: 4),
                      _line(s.t('correct_answer'), e.correctAnswer, AppColors.word),
                      if (e.explanation.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(s.t('explanation'),
                            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(e.explanation, style: const TextStyle(height: 1.5)),
                          ),
                        ),
                      ],
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          onPressed: () => store.removeErrorAt(i),
                          icon: const Icon(Icons.check_rounded),
                          label: Text(s.t('mastered')),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _line(String label, String value, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ', style: const TextStyle(color: AppColors.muted)),
        Expanded(
          child: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}
