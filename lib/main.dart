import 'package:flutter/material.dart';

import 'data/habit_store.dart';
import 'ui/garden_screen.dart';
import 'ui/habit_editor.dart';
import 'ui/theme.dart';
import 'ui/today_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(GrowingHabitsApp(store: await HabitStore.open()));
}

class GrowingHabitsApp extends StatelessWidget {
  const GrowingHabitsApp({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Growing Habits',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: _Shell(store: store),
    );
  }
}

class _Shell extends StatefulWidget {
  const _Shell({required this.store});

  final HabitStore store;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> with WidgetsBindingObserver {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Coming back to the app on a later day should show that day, not the
  /// one it was left on.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: IndexedStack(
                index: _tab,
                children: [TodayScreen(store: store), GardenScreen(store: store)],
              ),
            ),
          ),
        ),
        floatingActionButton: _tab == 0
            ? FloatingActionButton.extended(
                onPressed: () => showHabitEditor(context, store),
                backgroundColor: ink,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.add_rounded),
                label: const Text('New habit', style: TextStyle(fontWeight: FontWeight.w800)),
              )
            : null,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.wb_sunny_outlined), selectedIcon: Icon(Icons.wb_sunny_rounded), label: 'Today'),
            NavigationDestination(icon: Icon(Icons.local_florist_outlined), selectedIcon: Icon(Icons.local_florist_rounded), label: 'Garden'),
          ],
        ),
      ),
    );
  }
}
