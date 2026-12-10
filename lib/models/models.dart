enum GameMode { arcade, zen, daily }

enum PuzzleType { sliding3, sliding4, sudoku, matchstick }

class MathQuestion {
  final String prompt;
  final int answer;
  final String explanation;
  const MathQuestion(this.prompt, this.answer, this.explanation);
}

class TargetPuzzle {
  final List<int> numbers;
  final int target;
  final String solution;
  const TargetPuzzle(this.numbers, this.target, this.solution);
}

class WordProblem {
  final String text;
  final int answer;
  final String unit;
  final String hint1;
  final String hint2;
  final String explanation;
  const WordProblem({
    required this.text,
    required this.answer,
    required this.unit,
    required this.hint1,
    required this.hint2,
    required this.explanation,
  });
}

class SlidingPuzzle {
  final int size;
  final List<int> tiles; // 0 = blank
  const SlidingPuzzle(this.size, this.tiles);
}

class SudokuPuzzle {
  final List<List<int>> grid; // 0 = empty
  final List<List<int>> solution;
  const SudokuPuzzle(this.grid, this.solution);
}

/// Masks: [digit1, operator, digit2, digit3] for "d1 op d2 = d3".
/// Digit bits: a=1 b=2 c=4 d=8 e=16 f=32 g=64. Operator bits: horizontal=1, vertical=2.
class MatchstickPuzzle {
  final List<int> masks;
  final List<int> solution;
  const MatchstickPuzzle(this.masks, this.solution);
}

class ErrorEntry {
  final String category; // mental | puzzle | word
  final String question;
  final String userAnswer;
  final String correctAnswer;
  final String explanation;
  final int time;

  const ErrorEntry({
    required this.category,
    required this.question,
    required this.userAnswer,
    required this.correctAnswer,
    required this.explanation,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
        'c': category,
        'q': question,
        'u': userAnswer,
        'a': correctAnswer,
        'e': explanation,
        't': time,
      };

  factory ErrorEntry.fromJson(Map<String, dynamic> j) => ErrorEntry(
        category: (j['c'] ?? 'mental') as String,
        question: (j['q'] ?? '') as String,
        userAnswer: (j['u'] ?? '') as String,
        correctAnswer: (j['a'] ?? '') as String,
        explanation: (j['e'] ?? '') as String,
        time: (j['t'] ?? 0) as int,
      );
}
