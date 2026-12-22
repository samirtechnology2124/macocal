import 'package:flutter_test/flutter_test.dart';
import 'package:macocalc/engine.dart';

void main() {
  for (final e in <String, num>{
    '2+2': 4,
    '10−3': 7,
    '5×5': 25,
    '20÷4': 5,
    '200+10%': 220,
    '200−10%': 180,
    '200×10%': 20,
    '10%': .1,
    '2²': 4,
    '√(25)': 5,
    'log(100)': 2,
    'ln(e)': 1,
    'sin(30)': .5,
    'cos(60)': .5,
    'tan(45)': 1,
    '5!': 120,
    '0!': 1,
    'sin⁻¹(.5)': 30,
    'cos⁻¹(1)': 0,
    'tan⁻¹(1)': 45,
    '2^3^2': 512,
    '-2^2': -4,
    '2^-3': .125,
    '2+3×4': 14,
    '(2+3)×4': 20,
    '1÷(4)': .25,
    '5E−3': .005,
  }.entries) {
    test(e.key, () => expect(calculate(e.key), closeTo(e.value, 1e-12)));
  }
  for (final s in [
    '',
    '1÷0',
    'ln(0)',
    'log(-1)',
    '√(-1)',
    'tan(90)',
    'sin⁻¹(2)',
    '(-1)!',
    '1.5!',
    '171!',
    '(2',
    '2)',
    '2+',
    '2..3',
    '0^0',
    '1E999',
    '1E-999',
    '1E-200×1E-200',
    '(-2)^0.5',
  ]) {
    test('reject $s', () => expect(() => calculate(s), throwsFormatException));
  }
  test('radians and formatting', () {
    expect(calculate('sin(π÷2)', degrees: false), 1);
    expect(format(calculate('0.1+0.2'), 12), '0.3');
    expect(format(100, 12), '100');
  });
}
