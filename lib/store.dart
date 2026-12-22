import 'package:macocalc/material.dart';
import 'package:flutter/services.dart';

class Entry {
  Entry(List row)
    : id = row[0],
      expression = row[1],
      result = row[2],
      time = DateTime.fromMillisecondsSinceEpoch(row[3]),
      degrees = row[4];
  final int id;
  final String expression, result;
  final DateTime time;
  final bool degrees;
}

class Store extends ChangeNotifier {
  static const channel = MethodChannel('com.macoprimeventures.macocalc/local');
  ThemeMode theme = ThemeMode.system;
  bool degrees = true;
  int precision = 12;
  bool settingsError = false;
  Future<void> load() async {
    try {
      final m = await channel.invokeMapMethod('settings') ?? {};
      theme = ThemeMode.values[m['theme'] ?? 0];
      degrees = m['degrees'] ?? true;
      precision = m['precision'] ?? 12;
    } on PlatformException {
      settingsError = true;
    }
  }

  Future<void> update({ThemeMode? theme, bool? degrees, int? precision}) async {
    this.theme = theme ?? this.theme;
    this.degrees = degrees ?? this.degrees;
    this.precision = precision ?? this.precision;
    notifyListeners();
    try {
      settingsError =
          await channel.invokeMethod<bool>('update', {
            'theme': this.theme.index,
            'degrees': this.degrees,
            'precision': this.precision,
          }) !=
          true;
    } on PlatformException {
      settingsError = true;
    }
    notifyListeners();
  }

  Future<void> save(String expression, String result) => channel.invokeMethod(
    'save',
    {'expression': expression, 'result': result, 'degrees': degrees},
  );
  Future<List<Entry>> history() async => [
    for (final row
        in await channel.invokeListMethod<List>('history') ?? <List>[])
      Entry(row),
  ];
  Future<void> delete(int id) async {
    await channel.invokeMethod<int>('delete', id);
  }

  Future<void> clear() async {
    await channel.invokeMethod<int>('clear');
  }
}

String displayExpression(String source) => source
    .replaceAll('sin⁻¹', 'asin')
    .replaceAll('cos⁻¹', 'acos')
    .replaceAll('tan⁻¹', 'atan');
