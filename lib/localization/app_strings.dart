import 'package:flutter/material.dart';

/// Full AR / FR / EN translations. Each row is [English, French, Arabic].
class AppStrings {
  final String code;
  const AppStrings(this.code);

  static const List<Locale> supported = [Locale('ar'), Locale('fr'), Locale('en')];
  static const List<String> codes = ['ar', 'fr', 'en'];
  bool get isRtl => code == 'ar';

  String t(String key, [Map<String, Object>? args]) {
    final row = _d[key];
    if (row == null) return key;
    final i = code == 'fr' ? 1 : (code == 'ar' ? 2 : 0);
    var out = row[i];
    if (args != null) {
      for (final e in args.entries) {
        out = out.replaceAll('{${e.key}}', '${e.value}');
      }
    }
    return out;
  }

  static const Map<String, List<String>> _d = {
    'app_title': ['Brain Games', 'Jeux de Cerveau', 'ألعاب الذكاء'],
    'level': ['Level', 'Niveau', 'المستوى'],
    'streak': ['day streak', 'jours de suite', 'أيام متتالية'],
    'daily_challenge': ['Daily Challenge', 'Défi du jour', 'تحدي اليوم'],
    'daily_sub': [
      '3 stages: math, word problem and puzzle',
      '3 étapes : calcul, problème et casse-tête',
      '3 مراحل: حساب ذهني ومسألة ولغز'
    ],
    'daily_resets': ['New challenge in {t}', 'Nouveau défi dans {t}', 'التحدي القادم خلال {t}'],
    'daily_done': ['Completed today!', "Terminé aujourd'hui !", 'أُنجز اليوم!'],
    'daily_start': ['Start', 'Commencer', 'ابدأ'],
    'daily_replay': ['Play again', 'Rejouer', 'أعد اللعب'],
    'daily_bonus': ['Daily bonus +{n} XP', 'Bonus du jour +{n} XP', 'مكافأة اليوم +{n} نقطة'],
    'daily_complete': ['Daily challenge complete!', 'Défi du jour terminé !', 'اكتمل تحدي اليوم!'],
    'daily_set_done': [
      'Set complete: {n} correct.',
      'Série terminée : {n} correct(s).',
      'اكتملت المجموعة: {n} إجابة صحيحة.'
    ],
    'stage': ['Stage {i}/{n}', 'Étape {i}/{n}', 'المرحلة {i}/{n}'],
    'game_mode': ['Game mode', 'Mode de jeu', 'نمط اللعب'],
    'mode_arcade': ['Arcade Rush 60s', 'Arcade Rush 60 s', 'سباق 60 ثانية'],
    'mode_zen': ['Zen Practice', 'Entraînement Zen', 'تدريب هادئ'],
    'mode_daily': ['Daily', 'Quotidien', 'يومي'],
    'categories': ['Categories', 'Catégories', 'الأقسام'],
    'mental_math': ['Mental Math', 'Calcul mental', 'الحساب الذهني'],
    'mental_sub': ['Rapid & target number', 'Rapide & compte est bon', 'سريع وبلوغ العدد'],
    'puzzles': ['Puzzles', 'Casse-têtes', 'الألغاز'],
    'puzzles_sub': ['Tiles, sudoku, matchsticks', 'Taquin, sudoku, allumettes', 'منزلقات وسودوكو وأعواد ثقاب'],
    'word_problems': ['Word Problems', 'Problèmes', 'مسائل كلامية'],
    'word_sub': ['Multi-step with hints', 'En plusieurs étapes, avec indices', 'متعددة الخطوات مع تلميحات'],
    'error_review': ['Error Review', 'Revue des erreurs', 'مراجعة الأخطاء'],
    'error_sub': ['{n} to review', '{n} à revoir', '{n} للمراجعة'],
    'no_errors': ['No mistakes logged. Great!', 'Aucune erreur enregistrée. Bravo !', 'لا توجد أخطاء مسجّلة. أحسنت!'],
    'clear_all': ['Clear all', 'Tout effacer', 'مسح الكل'],
    'mastered': ['Mastered', 'Maîtrisé', 'تم إتقانه'],
    'your_answer': ['Your answer', 'Ta réponse', 'إجابتك'],
    'correct_answer': ['Correct answer', 'Bonne réponse', 'الإجابة الصحيحة'],
    'explanation': ['Explanation', 'Explication', 'الشرح'],
    'rapid': ['Rapid', 'Rapide', 'سريع'],
    'target': ['Target number', 'Compte est bon', 'بلوغ الهدف'],
    'sliding3': ['Slide 3×3', 'Taquin 3×3', 'منزلق 3×3'],
    'sliding4': ['Slide 4×4', 'Taquin 4×4', 'منزلق 4×4'],
    'sudoku': ['Mini-Sudoku', 'Mini-Sudoku', 'سودوكو مصغّر'],
    'matchstick': ['Matchsticks', 'Allumettes', 'أعواد الثقاب'],
    'score': ['Score', 'Score', 'النتيجة'],
    'correct': ['Correct', 'Correct', 'صحيح'],
    'time_up': ["Time's up!", 'Temps écoulé !', 'انتهى الوقت!'],
    'round_over': ['Round over', 'Fin de la manche', 'انتهت الجولة'],
    'final_score': ['Final score: {n}', 'Score final : {n}', 'النتيجة النهائية: {n}'],
    'solved_count': ['Solved: {n}', 'Résolus : {n}', 'المحلولة: {n}'],
    'moves': ['Moves: {n}', 'Coups : {n}', 'الحركات: {n}'],
    'next': ['Next', 'Suivant', 'التالي'],
    'check': ['Check', 'Vérifier', 'تحقّق'],
    'hint': ['Hint ({n}/2)', 'Indice ({n}/2)', 'تلميح ({n}/2)'],
    'show_answer': ['Show answer', 'Voir la réponse', 'أظهر الإجابة'],
    'new_puzzle': ['New puzzle', 'Nouveau casse-tête', 'لغز جديد'],
    'reset': ['Reset', 'Réinitialiser', 'إعادة'],
    'erase': ['Erase', 'Effacer', 'مسح'],
    'correct_msg': ['Correct!', 'Correct !', 'صحيح!'],
    'try_again': [
      'Not quite. Try again, a hint can help!',
      'Pas tout à fait. Réessaie, un indice peut aider !',
      'ليست صحيحة. حاول مجددًا، فالتلميح قد يساعد!'
    ],
    'answer_is': ['The answer is {a}', 'La réponse est {a}', 'الإجابة هي {a}'],
    'xp_gain': ['+{n} XP', '+{n} XP', '+{n} نقطة'],
    'level_up': [
      'Level up! You reached level {n}',
      'Niveau supérieur ! Tu atteins le niveau {n}',
      'ارتقيت! وصلت إلى المستوى {n}'
    ],
    'target_label': ['Target', 'Cible', 'الهدف'],
    'target_instr': [
      'Use each number at most once to reach the target.',
      'Utilise chaque nombre au plus une fois pour atteindre la cible.',
      'استعمل كل عدد مرة واحدة على الأكثر لبلوغ الهدف.'
    ],
    'invalid_expr': ['Invalid expression', 'Expression invalide', 'عبارة غير صحيحة'],
    'word_instr': ['Solve it, then type the answer.', 'Résous puis saisis la réponse.', 'احسب ثم اكتب الإجابة.'],
    'sudoku_instr': [
      'Fill the grid: 1 to 4 once per row, column and 2×2 box.',
      'Remplis la grille : 1 à 4 une fois par ligne, colonne et bloc 2×2.',
      'املأ الشبكة: الأعداد 1 إلى 4 مرة واحدة في كل صف وعمود ومربع 2×2.'
    ],
    'match_instr': [
      'Move exactly ONE stick to make the equation true.',
      "Déplace exactement UNE allumette pour rendre l'égalité vraie.",
      'انقل عودًا واحدًا فقط لتصبح المعادلة صحيحة.'
    ],
    'stick_held': [
      'Stick in hand: tap an empty slot to place it.',
      'Allumette en main : touche un emplacement vide pour la poser.',
      'العود في يدك: اضغط على موضع فارغ لوضعه.'
    ],
    'match_wrong': [
      '{eq} is not true. Reset and try another move.',
      '{eq} est faux. Réinitialise et essaie un autre coup.',
      '{eq} غير صحيحة. أعد الضبط وجرّب حركة أخرى.'
    ],
    'slide_instr': [
      'Slide the tiles into order (1, 2, 3...).',
      "Fais glisser les tuiles dans l'ordre (1, 2, 3...).",
      'حرّك القطع لترتيبها (1، 2، 3...).'
    ],
    'puzzle_solved': ['Puzzle solved!', 'Casse-tête résolu !', 'تم حلّ اللغز!'],
    'play_again': ['Play again', 'Rejouer', 'العب مجددًا'],
    'home': ['Home', 'Accueil', 'الرئيسية'],
    'continue': ['Continue', 'Continuer', 'متابعة'],
  };
}
