import 'package:macocalc/material.dart';

import 'brand.dart';
import 'store.dart';
import 'policy.dart';

class Settings extends StatelessWidget {
  const Settings(this.store, {super.key});
  final Store store;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          Widget choice<T>(
            String title,
            T value,
            Map<T, String> options,
            ValueChanged<T> select,
          ) => ListTile(
            title: Text(title),
            trailing: DropdownButton<T>(
              value: value,
              items: [
                for (final e in options.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => select(v as T),
            ),
          );
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (store.settingsError)
                const Text('Settings could not be saved or loaded.'),
              choice('Theme', store.theme, {
                ThemeMode.system: 'System',
                ThemeMode.light: 'Light',
                ThemeMode.dark: 'Dark',
              }, (v) => store.update(theme: v)),
              choice('Angles', store.degrees, {
                true: 'DEG',
                false: 'RAD',
              }, (v) => store.update(degrees: v)),
              choice('Significant digits', store.precision, {
                for (final n in [4, 6, 8, 10, 12, 14]) n: '$n',
              }, (v) => store.update(precision: v)),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text('History'),
                onTap: () async {
                  final entry = await Navigator.push<Entry>(
                    context,
                    MaterialPageRoute(builder: (_) => History(store)),
                  );
                  if (context.mounted && entry != null)
                    Navigator.pop(context, entry);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Clear history'),
                onTap: () => confirmClear(context, store),
              ),
              for (final privacy in [true, false])
                ListTile(
                  leading: Icon(
                    privacy ? Icons.lock_outline : Icons.info_outline,
                  ),
                  title: Text(privacy ? 'Privacy policy' : 'About MacoCalc'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(
                          title: Text(
                            privacy ? 'Privacy policy' : 'About MacoCalc',
                          ),
                        ),
                        body: SafeArea(
                          child: ListView(
                            padding: const EdgeInsets.all(22),
                            children: [
                              const Brand(),
                              const SizedBox(height: 28),
                              Text(
                                privacy ? policy : 'Version 1.0.0 (1)\n\nAn offline scientific calculator by MACO PRIME VENTURES LTD.\n\nPress = to save a calculation. Tap a history item to edit it. DEL undoes a key.\n\nUse × before constants and brackets. Close functions with ). EXP enters a power of ten after a number. 1/x inverts the full expression.\n\n10% means 0.1. Adding or subtracting a percentage uses the preceding amount, so 200 + 10% gives 220.\n\nResults use approximate floating-point arithmetic. Precision controls displayed significant digits.',
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.5,
                                ),
                              ),
                              if (!privacy)
                                TextButton(
                                  onPressed: () => showLicensePage(
                                    context: context,
                                    applicationName: 'MacoCalc',
                                  ),
                                  child: const Text('Licences'),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

Future<void> confirmClear(BuildContext context, Store store) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Clear all history?'),
      content: const Text('Deleted calculations cannot be recovered.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Clear'),
        ),
      ],
    ),
  );
  if (ok != true) return;
  var message = 'History cleared';
  try {
    await store.clear();
  } catch (_) {
    message = 'Could not clear history';
  }
  if (context.mounted)
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
}

class History extends StatefulWidget {
  const History(this.store, {super.key});
  final Store store;
  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  late Future<List<Entry>> rows = widget.store.history();
  void reload() {
    if (mounted) setState(() => rows = widget.store.history());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('History'),
      actions: [
        IconButton(
          tooltip: 'Clear history',
          icon: const Icon(Icons.delete_sweep_outlined),
          onPressed: () async {
            await confirmClear(context, widget.store);
            reload();
          },
        ),
      ],
    ),
    body: SafeArea(
      child: FutureBuilder<List<Entry>>(
        future: rows,
        builder: (context, s) {
          if (s.hasError)
            return Center(
              child: TextButton(
                onPressed: reload,
                child: const Text('Cannot load history. Retry'),
              ),
            );
          if (!s.hasData)
            return const Center(child: CircularProgressIndicator());
          if (s.data!.isEmpty)
            return const Center(
              child: Text('Press = to save your first calculation'),
            );
          return ListView.builder(
            itemCount: s.data!.length,
            itemBuilder: (context, i) {
              final row = s.data![i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                child: ListTile(
                  title: Text(
                    displayExpression(row.expression),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '= ${row.result}\n${row.time.toString().substring(0, 16)} · ${row.degrees ? "DEG" : "RAD"}',
                  ),
                  onTap: () {
                    widget.store.update(degrees: row.degrees);
                    Navigator.pop(context, row);
                  },
                  trailing: IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      try {
                        await widget.store.delete(row.id);
                        reload();
                      } catch (_) {
                        if (context.mounted)
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Could not delete calculation'),
                            ),
                          );
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    ),
  );
}
