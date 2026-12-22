import 'package:macocalc/material.dart';

import 'brand.dart';
import 'engine.dart';
import 'store.dart';
import 'pages.dart';

class Calculator extends StatefulWidget {
  const Calculator(this.store, {super.key});
  final Store store;
  @override
  State<Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> {
  Store get store => widget.store;
  String expression = '', answer = '0';
  double? last;
  bool scientific = false, failed = false;
  final undo = <String>[];
  late bool currentDegrees = store.degrees;
  late int currentPrecision = store.precision;
  @override
  void didUpdateWidget(Calculator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (currentDegrees == store.degrees && currentPrecision == store.precision)
      return;
    currentDegrees = store.degrees;
    currentPrecision = store.precision;
    if (expression.isEmpty) return;
    try {
      final value = calculate(expression, degrees: currentDegrees);
      answer = format(value, currentPrecision);
      if (last != null) last = value;
      failed = false;
    } on FormatException catch (e) {
      last = null;
      failed = true;
      answer = e.message;
    }
  }

  static const standard = [
    'AC',
    'DEL',
    '%',
    '÷',
    '7',
    '8',
    '9',
    '×',
    '4',
    '5',
    '6',
    '−',
    '1',
    '2',
    '3',
    '+',
    '+/−',
    '0',
    '.',
    '=',
  ];
  static const science = [
    'sin',
    'cos',
    'tan',
    'sin⁻¹',
    'cos⁻¹',
    'tan⁻¹',
    'log',
    'ln',
    '√',
    'x²',
    'xʸ',
    '1/x',
    'π',
    'e',
    '!',
    'EXP',
    '(',
    ')',
  ];
  Future<void> open(Widget page) async {
    currentDegrees = store.degrees;
    currentPrecision = store.precision;
    final item = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    if (!mounted || item == null) return;
    setState(() {
      expression = item.expression;
      undo.clear();
      last = null;
      failed = false;
      answer = item.result;
    });
  }

  void press(String key) {
    if (key == '=') {
      try {
        final value = calculate(expression, degrees: store.degrees);
        answer = format(value, store.precision);
        last = value;
        failed = false;
        store.save(expression, answer).catchError((Object error) {
          if (mounted)
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not save history.')),
            );
        });
      } on FormatException catch (e) {
        failed = true;
        last = null;
        answer = e.message;
      }
      return;
    }
    if (key == 'AC') {
      expression = '';
      undo.clear();
    } else if (key == 'DEL') {
      expression = undo.isNotEmpty
          ? undo.removeLast()
          : expression.isEmpty
          ? ''
          : expression.substring(0, expression.length - 1);
    } else {
      if (last != null) {
        undo.clear();
        expression =
            [
              '+',
              '−',
              '×',
              '÷',
              '%',
              'x²',
              'xʸ',
              '!',
              '1/x',
              '+/−',
            ].contains(key)
            ? '($last)'
            : '';
      }
      if (expression.length > 480) return;
      undo.add(expression);
      if (key == '+/−') {
        final m = RegExp(r'(?:\d+\.?\d*|\.\d+)(?:E[+−-]?\d+)?$|[πe]$')
            .firstMatch(expression);
        if (m != null) {
          expression = expression.replaceRange(m.start, m.end, '(−${m[0]})');
        } else if (expression.endsWith(')')) {
          int i = expression.length, depth = 0;
          do {
            i--;
            if (expression[i] == ')') depth++;
            if (expression[i] == '(') depth--;
          } while (i > 0 && depth > 0);
          while (i > 0 && RegExp('[a-z⁻¹√]').hasMatch(expression[i - 1])) {
            i--;
          }
          expression =
              expression.substring(0, i) + '(−' + expression.substring(i) + ')';
        } else {
          expression += '−';
        }
      } else if (key == '1/x') {
        expression = '1÷($expression)';
      } else {
        expression += switch (key) {
          'x²' => '²',
          'xʸ' => '^',
          'EXP' => 'E',
          'sin' ||
          'cos' ||
          'tan' ||
          'sin⁻¹' ||
          'cos⁻¹' ||
          'tan⁻¹' ||
          'log' ||
          'ln' ||
          '√' => '$key(',
          _ => key,
        };
      }
    }
    last = null;
    failed = false;
    answer = '0';
    if (expression.isNotEmpty) {
      try {
        answer = format(
          calculate(expression, degrees: store.degrees),
          store.precision,
        );
      } on FormatException {
        answer = '…';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? cyan : const Color(0xff00685f);
    Widget pad(List<String> keys, int cols, double height) => Column(
      children: [
        for (int i = 0; i < keys.length; i += cols)
          SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final k in keys.skip(i).take(cols))
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Builder(
                        builder: (context) {
                          final operator = '÷×−+'.contains(k);
                          final special =
                              operator ||
                              ['AC', 'DEL', '%'].contains(k) ||
                              keys == science;
                          return FilledButton(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.all(4),
                              minimumSize: Size.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              backgroundColor: k == '='
                                  ? cyan
                                  : special
                                  ? (dark
                                        ? const Color(0xff172b4d)
                                        : const Color(0xffdcefee))
                                  : dark
                                  ? const Color(0xff192537)
                                  : Colors.white,
                              foregroundColor: k == '='
                                  ? ink
                                  : special
                                  ? accent
                                  : Theme.of(context).colorScheme.onSurface,
                              elevation: dark ? 0 : 1,
                              shadowColor: Colors.black26,
                            ),
                            onPressed: () => setState(() => press(k)),
                            child: FittedBox(
                              child: k.endsWith('⁻¹') || k == 'xʸ'
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          k == 'xʸ' ? 'x' : k.substring(0, 3),
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          k == 'xʸ' ? 'y' : '−1',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Text(
                                      k,
                                      style: TextStyle(
                                        fontSize: keys == science
                                            ? 17
                                            : k.length > 1
                                            ? 19
                                            : 27,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: LayoutBuilder(
                builder: (context, b) {
                  final wide = b.maxWidth >= 600 && b.maxWidth > b.maxHeight;
                  final h =
                      ((b.maxHeight -
                                  (scientific && !wide ? 210 : 0) -
                                  (wide ? 0 : 254)) /
                              5)
                          .clamp(54.0, 96.0);
                  final display = Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Expanded(child: Brand()),
                          IconButton(
                            tooltip: 'History',
                            onPressed: () => open(History(store)),
                            icon: const Icon(Icons.history),
                          ),
                          IconButton(
                            tooltip: 'Settings',
                            onPressed: () => open(Settings(store)),
                            icon: const Icon(Icons.settings_outlined),
                          ),
                        ],
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 3,
                        ),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            colors: [Color(0xff172b4d), ink],
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              reverse: true,
                              child: Text(
                                expression.isEmpty
                                    ? 'Enter a calculation'
                                    : displayExpression(expression),
                                style: const TextStyle(
                                  color: Color(0xffcbd5e1),
                                  fontSize: 19,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 72,
                              width: double.infinity,
                              child: FittedBox(
                                alignment: Alignment.centerRight,
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  answer,
                                  semanticsLabel: 'Result $answer',
                                  style: TextStyle(
                                    color: failed ? Colors.orangeAccent : cyan,
                                    fontSize: failed ? 22 : 54,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () =>
                                setState(() => scientific = !scientific),
                            icon: Icon(
                              scientific ? Icons.expand_less : Icons.functions,
                            ),
                            label: Text(scientific ? 'Standard' : 'Scientific'),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => setState(() {
                              currentDegrees = store.degrees;
                              store.update(degrees: !store.degrees);
                            }),
                            child: Text(store.degrees ? 'DEG' : 'RAD'),
                          ),
                        ],
                      ),
                      if (scientific)
                        pad(science, wide || b.maxWidth < 350 ? 3 : 6, 54),
                    ],
                  );
                  if (wide)
                    return Row(
                      children: [
                        Expanded(child: SingleChildScrollView(child: display)),
                        Expanded(
                          child: SingleChildScrollView(
                            child: pad(standard, 4, h),
                          ),
                        ),
                      ],
                    );
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: SingleChildScrollView(
                        child: Column(children: [display, pad(standard, 4, h)]),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
