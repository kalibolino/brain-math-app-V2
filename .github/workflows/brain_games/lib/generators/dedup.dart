/// Remembers what was already generated so the player never sees a repeat.
class Dedup {
  final Set<String> _seen = <String>{};
  final int cap;
  Dedup({this.cap = 5000});

  /// Returns true the first time [key] is claimed, false for repeats.
  bool claim(String key) {
    if (_seen.contains(key)) return false;
    if (_seen.length >= cap) _seen.clear();
    _seen.add(key);
    return true;
  }
}
