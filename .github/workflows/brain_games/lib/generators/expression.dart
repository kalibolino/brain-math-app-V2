/// Evaluates token lists such as ['(', '3', '+', '4', ')', '×', '5'].
/// Returns null when the expression is malformed.
class ExprEval {
  static double? evaluate(List<String> tokens) {
    if (tokens.isEmpty) return null;
    final p = _Parser(tokens);
    final v = p._expr();
    if (p.bad || p.i != tokens.length) return null;
    return v;
  }
}

class _Parser {
  final List<String> t;
  int i = 0;
  bool bad = false;
  _Parser(this.t);

  double _expr() {
    var v = _term();
    while (!bad && i < t.length && (t[i] == '+' || t[i] == '-')) {
      final op = t[i++];
      final r = _term();
      v = op == '+' ? v + r : v - r;
    }
    return v;
  }

  double _term() {
    var v = _factor();
    while (!bad && i < t.length && (t[i] == '×' || t[i] == '÷')) {
      final op = t[i++];
      final r = _factor();
      if (op == '×') {
        v *= r;
      } else {
        if (r == 0) {
          bad = true;
          return 0;
        }
        v /= r;
      }
    }
    return v;
  }

  double _factor() {
    if (i >= t.length) {
      bad = true;
      return 0;
    }
    final tok = t[i];
    if (tok == '(') {
      i++;
      final v = _expr();
      if (!bad && i < t.length && t[i] == ')') {
        i++;
        return v;
      }
      bad = true;
      return 0;
    }
    final n = double.tryParse(tok);
    if (n == null) {
      bad = true;
      return 0;
    }
    i++;
    return n;
  }
}
