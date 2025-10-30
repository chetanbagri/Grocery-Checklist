import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'item.dart';
import 'item_repository.dart';
import 'today_notifier.dart';
import 'today_screen.dart';
import 'catalog_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(ItemAdapter());
  await Hive.openBox<Item>('itemsBox');
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ItemRepository repo;
  late final TodayNotifier today;
  final PageController _pc = PageController();
  int _idx = 0;

  @override
  void initState() {
    super.initState();
    repo = ItemRepository();
    today = TodayNotifier(repo: repo);
  }

  @override
  void dispose() {
    today.dispose();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      TodayScreen(notifier: today),
      CatalogScreen(repo: repo, today: today),
    ];

    return MaterialApp(
      title: 'Scheduled Grocery Pal',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
      ),
      home: Scaffold(
        body: PageView(
          controller: _pc,
          onPageChanged: (i) => setState(() => _idx = i),
          children: pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _idx,
          onTap: (i) {
            setState(() => _idx = i);
            _pc.animateToPage(i,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut);
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.today),   label: 'Today'),
            BottomNavigationBarItem(icon: Icon(Icons.list),    label: 'Catalog'),
          ],
        ),
      ),
    );
  }
}
