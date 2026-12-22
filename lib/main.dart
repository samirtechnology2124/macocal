import 'package:macocalc/material.dart';

import 'brand.dart';
import 'calculator.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = Store();
  await store.load();
  runApp(MacoCalc(store));
}

class MacoCalc extends StatelessWidget {
  const MacoCalc(this.store, {super.key});
  final Store store;
  ThemeData theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: teal, brightness: brightness)
        .copyWith(
          primary: dark ? cyan : const Color(0xff00685f),
          onSurface: dark ? Colors.white : const Color(0xff172033),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark
          ? const Color(0xff0b1220)
          : const Color(0xfff7f9fc),
      appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (_, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MacoCalc',
      themeMode: store.theme,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      home: Calculator(store),
    ),
  );
}
