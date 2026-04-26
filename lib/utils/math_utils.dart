class GcdResult {
  final int gcd;
  final int coeff;
  final List<Map<String, int>> steps;
  GcdResult(this.gcd, this.coeff, this.steps);
}

GcdResult extendedGCD(int a, int b) {
  final steps = <Map<String, int>>[];
  int oldR = a, r = b;
  int oldX = 1, x = 0;

  while (r != 0) {
    final q = oldR ~/ r;
    steps.add({'old_r': oldR, 'r': r, 'q': q, 'rem': oldR - q * r});
    final tmpR = r;
    r = oldR - q * r;
    oldR = tmpR;
    final tmpX = x;
    x = oldX - q * x;
    oldX = tmpX;
  }
  return GcdResult(oldR, oldX, steps);
}
