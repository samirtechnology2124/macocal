import 'dart:math' as math;

String format(double value, int digits) {
  if (value == 0) return '0';
  final parts = value.toStringAsPrecision(digits).split('e');
  var number = parts.first;
  if (number.contains('.')) number = number.replaceFirst(RegExp(r'\.?0+$'), '');
  return parts.length == 1 ? number : '${number}E${parts.last}';
}

double calculate(String input, {bool degrees = true}) {
  if (input.length > 512) throw const FormatException('Expression too long');
  final parser = _Parser(
    input.replaceAll('−', '-').replaceAll('×', '*').replaceAll('÷', '/'),
    degrees,
  );
  final value = parser.read(0).value;
  if (parser.token != '')
    throw const FormatException('Check operators and brackets');
  return value;
}

typedef _Term = ({double value, bool percent});

class _Parser {
  _Parser(this.source, this.degrees) {
    advance();
  }
  final String source;
  final bool degrees;
  static final lexer = RegExp(
    r'(?:\d+\.?\d*|\.\d+)(?:[Ee][+-]?\d+)?|(?:sin|cos|tan)(?:⁻¹)?|log|ln|.',
  );
  int position = 0;
  String token = '';
  void advance() {
    if (position == source.length) {
      token = '';
      return;
    }
    final match = lexer.matchAsPrefix(source, position);
    if (match == null) throw const FormatException('Invalid input');
    token = match[0]!;
    position = match.end;
  }

  bool take(String s) {
    if (token != s) return false;
    advance();
    return true;
  }

  double check(double x, {bool nonzero = false}) {
    if (!x.isFinite) throw const FormatException('Outside numeric range');
    if (nonzero && x == 0) throw const FormatException('Result too small');
    return x;
  }

  // Postfix percent is relative only when the direct right operand of + or -.
  _Term read(int minimum) {
    var relative = false;
    double x;
    final name = token;
    if (take('-') || take('+')) {
      final arg = read(25);
      x = name == '-' ? -arg.value : arg.value;
      relative = arg.percent;
    } else if (take('π')) {
      x = math.pi;
    } else if (take('e')) {
      x = math.e;
    } else if (name == '(' ||
        [
          'sin',
          'cos',
          'tan',
          'sin⁻¹',
          'cos⁻¹',
          'tan⁻¹',
          '√',
          'log',
          'ln',
        ].contains(name)) {
      if (name != '(') advance();
      if (!take('(')) throw const FormatException('Expected (');
      final inner = read(0);
      if (!take(')')) throw const FormatException('Missing )');
      x = name == '(' ? inner.value : apply(name, inner.value);
      relative = name == '(' && inner.percent;
    } else {
      final n = double.tryParse(token);
      if (n == null) throw const FormatException('Enter a number');
      x = check(
        n,
        nonzero: token.split(RegExp('[Ee]')).first.contains(RegExp('[1-9]')),
      );
      advance();
    }
    while (true) {
      final op = token;
      final priority = switch (op) {
        '+' || '-' => 10,
        '*' || '/' => 20,
        '^' => 30,
        '!' || '%' || '²' => 40,
        _ => -1,
      };
      if (priority < minimum) break;
      advance();
      if (priority == 40) {
        relative = op == '%';
        if (op == '%') {
          x = check(x / 100, nonzero: x != 0);
        }
        if (op == '²') {
          x = check(x * x, nonzero: x != 0);
        }
        if (op == '!') {
          if (x < 0 || x > 170 || x != x.truncateToDouble())
            throw const FormatException('Use integers from 0 to 170');
          final n = x;
          x = 1;
          for (int i = 2; i <= n; i++) {
            x *= i;
          }
        }
        continue;
      }
      final right = read(priority + (op == '^' ? 0 : 1));
      final y = right.percent && priority == 10
          ? check(x * right.value, nonzero: x != 0 && right.value != 0)
          : right.value;
      relative = false;
      if (op == '/' && y == 0 || op == '^' && x == 0 && y < 0)
        throw const FormatException('Cannot divide by zero');
      if (op == '^' && x == 0 && y == 0)
        throw const FormatException('Undefined power');
      x = switch (op) {
        '+' => check(x + y),
        '-' => check(x - y),
        '*' => check(x * y, nonzero: x != 0 && y != 0),
        '/' => check(x / y, nonzero: x != 0),
        _ => check(math.pow(x, y).toDouble(), nonzero: x != 0),
      };
    }
    return (value: x, percent: relative);
  }

  double apply(String fn, double x) {
    if (fn == '√' && x < 0)
      throw const FormatException('Square root needs a nonnegative number');
    if ((fn == 'ln' || fn == 'log') && x <= 0)
      throw const FormatException('Log needs a positive number');
    if (fn.contains('⁻') && fn != 'tan⁻¹' && x.abs() > 1)
      throw const FormatException('Use a value from −1 to 1');
    final factor = degrees ? math.pi / 180 : 1.0;
    final a = degrees ? x.remainder(360) * factor : x;
    final half = degrees ? 90.0 : math.pi / 2;
    final quadrant = x.remainder(half * 4) / half;
    final exact = quadrant.abs() == 1 || quadrant.abs() == 3;
    if (fn == 'tan' && exact)
      throw const FormatException('Tangent is undefined');
    return check(switch (fn) {
      '√' => math.sqrt(x),
      'ln' => math.log(x),
      'log' => math.log(x) / math.ln10,
      'sin' => quadrant.abs() == 2 || quadrant == 0 ? 0.0 : math.sin(a),
      'cos' => exact ? 0.0 : math.cos(a),
      'tan' => quadrant.abs() == 2 || quadrant == 0 ? 0.0 : math.tan(a),
      'sin⁻¹' => math.asin(x) / factor,
      'cos⁻¹' => math.acos(x) / factor,
      _ => math.atan(x) / factor,
    });
  }
}
