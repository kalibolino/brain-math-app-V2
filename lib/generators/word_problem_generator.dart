import 'dart:math';

import '../models/models.dart';
import 'dedup.dart';

/// Parameterized multi-step word problems (EN / FR / AR) with 2-step hints
/// and a full post-solve explanation. Numbers are re-rolled for every item.
class WordProblemGenerator {
  final Random rng;
  final Dedup dedup;
  int _last = -1;

  WordProblemGenerator({Random? rng, Dedup? dedup})
      : rng = rng ?? Random(),
        dedup = dedup ?? _shared;

  static final Dedup _shared = Dedup();

  static const _enNames = ['Sam', 'Lina', 'Omar', 'Mia', 'Adam', 'Nora'];
  static const _frNames = ['Amine', 'Sofia', 'Lucas', 'Inès', 'Karim', 'Chloé'];
  static const _arNames = ['أحمد', 'يوسف', 'كريم', 'عمر', 'مهدي', 'إلياس'];

  int _r(int a, int b) => a + rng.nextInt(b - a + 1);

  String _t(String l, String en, String fr, String ar) => l == 'fr' ? fr : (l == 'ar' ? ar : en);

  String _name(String l) {
    final list = l == 'fr' ? _frNames : (l == 'ar' ? _arNames : _enNames);
    return list[rng.nextInt(list.length)];
  }

  String _dh(String l) => l == 'ar' ? 'د.م' : 'DH';

  WordProblem next(String lang, int level) {
    final lv = level.clamp(1, 12).toInt();
    final makers = [_shopping, _travel, _age, _discount, _fence, _tank, _marbles];
    WordProblem? last;
    for (var i = 0; i < 100; i++) {
      var idx = rng.nextInt(makers.length);
      if (idx == _last) idx = (idx + 1) % makers.length;
      final p = makers[idx](lang, lv);
      last = p;
      if (dedup.claim('w|${p.text}')) {
        _last = idx;
        return p;
      }
    }
    return last!;
  }

  // 1. Shopping and change (3 steps)
  WordProblem _shopping(String l, int lv) {
    final n = _name(l);
    final x = _r(2, 4 + lv), p = _r(3, 8 + lv * 2), y = _r(2, 3 + lv), q = _r(2, 6 + lv * 2);
    final total = x * p + y * q;
    final bill = (total ~/ 50 + 1) * 50;
    final ans = bill - total;
    final dh = _dh(l);
    return WordProblem(
      text: _t(
        l,
        '$n buys $x notebooks at $p DH each and $y pens at $q DH each, then pays with a $bill DH note. How much change should $n get back?',
        "$n achète $x cahiers à $p DH l'unité et $y stylos à $q DH l'unité, puis paie avec un billet de $bill DH. Combien d'argent doit-on rendre à $n ?",
        'اشترى $n دفاتر عددها $x بسعر $p د.م للدفتر الواحد، وأقلامًا عددها $y بسعر $q د.م للقلم الواحد، ثم دفع ورقة نقدية من فئة $bill د.م. كم يجب أن يُرجَع إليه؟',
      ),
      answer: ans,
      unit: dh,
      hint1: _t(
        l,
        'First find the total cost of everything, then subtract it from the note.',
        "Calcule d'abord le coût total des achats, puis soustrais-le du billet.",
        'احسب أولًا ثمن المشتريات كلها، ثم اطرح الناتج من قيمة الورقة النقدية.',
      ),
      hint2: '$x × $p + $y × $q = ${x * p} + ${y * q} = $total $dh',
      explanation: '1) $x × $p = ${x * p}   and   $y × $q = ${y * q}\n'
          '2) ${x * p} + ${y * q} = $total $dh\n'
          '3) $bill - $total = $ans $dh',
    );
  }

  // 2. Distance in two legs (3 steps)
  WordProblem _travel(String l, int lv) {
    final v1 = _r(4, 9) * 10, t1 = _r(1, 3), v2 = _r(4, 10) * 10, t2 = _r(1, 2 + lv ~/ 3);
    final ans = v1 * t1 + v2 * t2;
    final unit = l == 'ar' ? 'كم' : 'km';
    return WordProblem(
      text: _t(
        l,
        'A bus travels at $v1 km/h for $t1 h, then at $v2 km/h for $t2 h. What total distance does it cover?',
        'Un bus roule à $v1 km/h pendant $t1 h, puis à $v2 km/h pendant $t2 h. Quelle distance totale parcourt-il ?',
        'تسير حافلة بسرعة $v1 كم/س لمدة $t1 س، ثم بسرعة $v2 كم/س لمدة $t2 س. ما المسافة الكلية التي تقطعها؟',
      ),
      answer: ans,
      unit: unit,
      hint1: _t(
        l,
        'Distance = speed × time. Compute each leg separately, then add.',
        'Distance = vitesse × temps. Calcule chaque étape, puis additionne.',
        'المسافة = السرعة × الزمن. احسب كل مرحلة على حدة ثم اجمع.',
      ),
      hint2: '$v1 × $t1 = ${v1 * t1} $unit',
      explanation: '1) $v1 × $t1 = ${v1 * t1} $unit\n'
          '2) $v2 × $t2 = ${v2 * t2} $unit\n'
          '3) ${v1 * t1} + ${v2 * t2} = $ans $unit',
    );
  }

  // 3. Ages with a ratio (algebra-light)
  WordProblem _age(String l, int lv) {
    final s = _r(4, 10 + lv ~/ 2), k = _r(3, 4);
    final sum = (k + 1) * s;
    final unit = _t(l, 'years', 'ans', 'سنة');
    return WordProblem(
      text: _t(
        l,
        'A father is $k times as old as his son. Together, their ages add up to $sum years. How old is the son?',
        "Un père a $k fois l'âge de son fils. La somme de leurs âges est $sum ans. Quel âge a le fils ?",
        'عمر الأب يساوي $k أمثال عمر ابنه، ومجموع عمريهما $sum سنة. كم عمر الابن؟',
      ),
      answer: s,
      unit: unit,
      hint1: _t(
        l,
        "Treat the son's age as 1 part: the father's age is $k parts. How many parts in total?",
        "Si l'âge du fils vaut 1 part, celui du père vaut $k parts. Combien de parts en tout ?",
        'اعتبر عمر الابن جزءًا واحدًا، فعمر الأب $k أجزاء. كم جزءًا في المجموع؟',
      ),
      hint2: '1 + $k = ${k + 1}',
      explanation: '1) 1 + $k = ${k + 1}\n'
          '2) $sum ÷ ${k + 1} = $s\n'
          '3) $s × $k = ${s * k}   →   $s + ${s * k} = $sum ✔',
    );
  }

  // 4. Percentage discount times quantity
  WordProblem _discount(String l, int lv) {
    final price = _r(3, 12 + lv) * 20;
    final ds = [10, 20, 25, 50];
    final d = ds[rng.nextInt(ds.length)];
    final m = _r(2, 5);
    final off = price * d ~/ 100;
    final now = price - off;
    final ans = m * now;
    final dh = _dh(l);
    return WordProblem(
      text: _t(
        l,
        'A jacket costs $price DH. During the sale, every item is $d% off. How much do you pay for $m jackets at the sale price?',
        'Une veste coûte $price DH. Pendant les soldes, chaque article est réduit de $d %. Combien paie-t-on pour $m vestes au prix soldé ?',
        'سعر السترة الواحدة $price د.م. أعلن المتجر عن تخفيض قدره $d% على كل المنتجات. كم ندفع ثمنًا لسترات عددها $m بعد التخفيض؟',
      ),
      answer: ans,
      unit: dh,
      hint1: _t(
        l,
        'Find the price of ONE jacket after the discount first, then multiply.',
        "Trouve d'abord le prix d'UNE veste après réduction, puis multiplie.",
        'أوجد ثمن سترة واحدة بعد التخفيض أولًا ثم اضرب.',
      ),
      hint2: '$d% × $price = $off  →  $price - $off = $now $dh',
      explanation: '1) $price × $d ÷ 100 = $off $dh\n'
          '2) $price - $off = $now $dh\n'
          '3) $m × $now = $ans $dh',
    );
  }

  // 5. Perimeter then cost
  WordProblem _fence(String l, int lv) {
    final w = _r(3, 12), len = w + _r(1, 8 + lv), c = _r(3, 8 + lv);
    final per = 2 * (len + w);
    final ans = per * c;
    final dh = _dh(l);
    return WordProblem(
      text: _t(
        l,
        'A rectangular garden is $len m long and $w m wide. A fence costs $c DH per metre. What is the total cost of fencing all four sides?',
        'Un jardin rectangulaire mesure $len m de long et $w m de large. La clôture coûte $c DH le mètre. Quel est le coût total pour clôturer les quatre côtés ?',
        'حديقة مستطيلة طولها $len م وعرضها $w م. يكلّف المتر الواحد من السياج $c د.م. ما التكلفة الكلية لتسييج الجهات الأربع؟',
      ),
      answer: ans,
      unit: dh,
      hint1: _t(
        l,
        'Find the perimeter first, then multiply by the price per metre.',
        "Calcule d'abord le périmètre, puis multiplie par le prix du mètre.",
        'احسب المحيط أولًا ثم اضربه في ثمن المتر الواحد.',
      ),
      hint2: '2 × ($len + $w) = $per m',
      explanation: '1) 2 × ($len + $w) = $per m\n'
          '2) $per × $c = $ans $dh',
    );
  }

  // 6. Tank filling
  WordProblem _tank(String l, int lv) {
    final t = _r(3, 10 + lv), r = _r(4, 12 + lv), f = _r(10, 60);
    final cap = f + r * t;
    final unit = _t(l, 'min', 'min', 'دقيقة');
    return WordProblem(
      text: _t(
        l,
        'A tank with a capacity of $cap litres already holds $f litres. A pump adds $r litres every minute. After how many minutes will the tank be full?',
        'Un réservoir de $cap litres contient déjà $f litres. Une pompe ajoute $r litres chaque minute. Au bout de combien de minutes le réservoir sera-t-il plein ?',
        'خزان سعته $cap لترًا يحتوي حاليًا على $f لترًا. تضيف مضخة $r لترًا كل دقيقة. بعد كم دقيقة يمتلئ الخزان؟',
      ),
      answer: t,
      unit: unit,
      hint1: _t(
        l,
        'How many litres are still missing? Divide that by the pump rate.',
        'Combien de litres manquent encore ? Divise par le débit de la pompe.',
        'كم لترًا ينقص الخزان؟ اقسم الناتج على معدل المضخة.',
      ),
      hint2: '$cap - $f = ${cap - f}',
      explanation: '1) $cap - $f = ${cap - f}\n'
          '2) ${cap - f} ÷ $r = $t',
    );
  }

  // 7. Marbles (3 steps)
  WordProblem _marbles(String l, int lv) {
    final n = _name(l);
    final k = _r(3, 6), g = _r(3, 9), m = _r(3, 9);
    final a = k * g + _r(10, 30 + lv * 3);
    final ans = a - k * g + m;
    final unit = _t(l, 'marbles', 'billes', 'كرة');
    return WordProblem(
      text: _t(
        l,
        '$n has $a marbles, gives $g marbles to each of $k friends, then wins $m more. How many marbles does $n have now?',
        "$n a $a billes, en donne $g à chacun de ses $k amis, puis en gagne $m de plus. Combien de billes possède alors $n ?",
        'لدى $n $a كرة زجاجية، أعطى $g كرات لكل صديق من أصدقائه الذين عددهم $k، ثم ربح $m كرات أخرى. كم كرة زجاجية أصبحت لديه الآن؟',
      ),
      answer: ans,
      unit: unit,
      hint1: _t(
        l,
        'First find how many marbles were given away in total.',
        "Trouve d'abord combien de billes ont été données en tout.",
        'احسب أولًا عدد الكرات التي أعطاها في المجموع.',
      ),
      hint2: '$k × $g = ${k * g}',
      explanation: '1) $k × $g = ${k * g}\n'
          '2) $a - ${k * g} = ${a - k * g}\n'
          '3) ${a - k * g} + $m = $ans',
    );
  }
}
