import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const navy = Color(0xFF06121F);
const navy2 = Color(0xFF0B1E31);
const panel = Color(0xFF10263A);
const panel2 = Color(0xFF152F47);
const gold = Color(0xFFD8A23A);
const gold2 = Color(0xFFFFC857);
const green = Color(0xFF37B65C);
const red = Color(0xFFD64545);
const textSoft = Color(0xFFE8EEF4);
const muted = Color(0xFF9AA7B4);

void main() {
  runApp(const NatesProductionProApp());
}

class NatesProductionProApp extends StatelessWidget {
  const NatesProductionProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Nate's Production Pro",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const MainShell(),
    );
  }
}

class Product {
  String id;
  String name;
  double dryWeightPerFeed;
  double secondsPerFeed;
  double growthRate;
  double finishedCasesNeeded;
  double caseWeight;
  double cookMinutes;
  bool favorite;

  Product({
    required this.id,
    required this.name,
    required this.dryWeightPerFeed,
    required this.secondsPerFeed,
    required this.growthRate,
    required this.finishedCasesNeeded,
    required this.caseWeight,
    required this.cookMinutes,
    this.favorite = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dryWeightPerFeed': dryWeightPerFeed,
        'secondsPerFeed': secondsPerFeed,
        'growthRate': growthRate,
        'finishedCasesNeeded': finishedCasesNeeded,
        'caseWeight': caseWeight,
        'cookMinutes': cookMinutes,
        'favorite': favorite,
      };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'],
        name: j['name'] ?? 'Unnamed Product',
        dryWeightPerFeed: (j['dryWeightPerFeed'] ?? 20).toDouble(),
        secondsPerFeed: (j['secondsPerFeed'] ?? 33).toDouble(),
        growthRate: (j['growthRate'] ?? 2.05).toDouble(),
        finishedCasesNeeded: (j['finishedCasesNeeded'] ?? 1000).toDouble(),
        caseWeight: (j['caseWeight'] ?? 20).toDouble(),
        cookMinutes: (j['cookMinutes'] ?? 13).toDouble(),
        favorite: j['favorite'] ?? false,
      );
}

class RunRecord {
  String id;
  String productName;
  DateTime dateTime;
  double stopAtCases;
  double finishedCasesNeeded;
  double dryPoundsFed;
  double cookedPounds;
  double growthRate;
  String notes;

  RunRecord({
    required this.id,
    required this.productName,
    required this.dateTime,
    required this.stopAtCases,
    required this.finishedCasesNeeded,
    required this.dryPoundsFed,
    required this.cookedPounds,
    required this.growthRate,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'productName': productName,
        'dateTime': dateTime.toIso8601String(),
        'stopAtCases': stopAtCases,
        'finishedCasesNeeded': finishedCasesNeeded,
        'dryPoundsFed': dryPoundsFed,
        'cookedPounds': cookedPounds,
        'growthRate': growthRate,
        'notes': notes,
      };

  factory RunRecord.fromJson(Map<String, dynamic> j) => RunRecord(
        id: j['id'],
        productName: j['productName'] ?? 'Unknown',
        dateTime: DateTime.tryParse(j['dateTime'] ?? '') ?? DateTime.now(),
        stopAtCases: (j['stopAtCases'] ?? 0).toDouble(),
        finishedCasesNeeded: (j['finishedCasesNeeded'] ?? 0).toDouble(),
        dryPoundsFed: (j['dryPoundsFed'] ?? 0).toDouble(),
        cookedPounds: (j['cookedPounds'] ?? 0).toDouble(),
        growthRate: (j['growthRate'] ?? 0).toDouble(),
        notes: j['notes'] ?? '',
      );
}

class CalcResult {
  final double dryLbPerMin;
  final double cookedLbPerMin;
  final double flushCookedLb;
  final double flushCases;
  final double stopAtPackedCases;
  final double minutesFromStartToStop;
  final double tubsFed;
  final double dryLbFed;
  final double cookedLbTotal;

  CalcResult({
    required this.dryLbPerMin,
    required this.cookedLbPerMin,
    required this.flushCookedLb,
    required this.flushCases,
    required this.stopAtPackedCases,
    required this.minutesFromStartToStop,
    required this.tubsFed,
    required this.dryLbFed,
    required this.cookedLbTotal,
  });
}

CalcResult calculateBlancher({
  required double dryWeightPerFeed,
  required double secondsPerFeed,
  required double growthRate,
  required double finishedCasesNeeded,
  required double caseWeight,
  required double cookMinutes,
}) {
  if (secondsPerFeed <= 0) throw Exception('Seconds per feed must be greater than zero.');
  if (caseWeight <= 0) throw Exception('Case weight must be greater than zero.');

  final feedsPerMin = 60.0 / secondsPerFeed;
  final dryLbPerMin = feedsPerMin * dryWeightPerFeed;
  final cookedLbPerMin = dryLbPerMin * growthRate;
  final flushCookedLb = cookedLbPerMin * cookMinutes;
  final flushCases = flushCookedLb / caseWeight;
  final stopAtPackedCases = (finishedCasesNeeded - flushCases).clamp(0, double.infinity).toDouble();
  final minutesAfterLag = cookedLbPerMin <= 0 ? 0.0 : (stopAtPackedCases * caseWeight) / cookedLbPerMin;
  final minutesFromStartToStop = cookMinutes + minutesAfterLag;
  final tubsFed = minutesFromStartToStop * feedsPerMin;
  final dryLbFed = tubsFed * dryWeightPerFeed;
  final cookedLbTotal = finishedCasesNeeded * caseWeight;

  return CalcResult(
    dryLbPerMin: dryLbPerMin,
    cookedLbPerMin: cookedLbPerMin,
    flushCookedLb: flushCookedLb,
    flushCases: flushCases,
    stopAtPackedCases: stopAtPackedCases,
    minutesFromStartToStop: minutesFromStartToStop,
    tubsFed: tubsFed,
    dryLbFed: dryLbFed,
    cookedLbTotal: cookedLbTotal,
  );
}

String n(double v, [int digits = 2]) => v.toStringAsFixed(digits);
String n0(double v) => v.toStringAsFixed(0);

String mmssFromMinutes(double minutes) {
  final totalSeconds = (minutes * 60).round().clamp(0, 9999999);
  final h = totalSeconds ~/ 3600;
  final m = (totalSeconds % 3600) ~/ 60;
  final s = totalSeconds % 60;
  if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  return '$m:${s.toString().padLeft(2, '0')}';
}

class AppStore extends ChangeNotifier {
  List<Product> products = [];
  List<RunRecord> history = [];
  Product? activeProduct;
  CalcResult? lastResult;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final pRaw = prefs.getString('products');
    final hRaw = prefs.getString('history');

    if (pRaw != null) {
      products = (jsonDecode(pRaw) as List).map((e) => Product.fromJson(e)).toList();
    } else {
      products = [
        Product(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: 'Penne Rigate',
          dryWeightPerFeed: 20,
          secondsPerFeed: 33,
          growthRate: 2.05,
          finishedCasesNeeded: 1000,
          caseWeight: 20,
          cookMinutes: 13,
          favorite: true,
        ),
      ];
    }

    if (hRaw != null) {
      history = (jsonDecode(hRaw) as List).map((e) => RunRecord.fromJson(e)).toList();
    }

    if (products.isNotEmpty) activeProduct = products.first;
    notifyListeners();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('products', jsonEncode(products.map((e) => e.toJson()).toList()));
    await prefs.setString('history', jsonEncode(history.map((e) => e.toJson()).toList()));
  }

  Future<void> upsertProduct(Product p) async {
    final idx = products.indexWhere((x) => x.id == p.id);
    if (idx >= 0) {
      products[idx] = p;
    } else {
      products.add(p);
    }
    activeProduct = p;
    await save();
    notifyListeners();
  }

  Future<void> deleteProduct(Product p) async {
    products.removeWhere((x) => x.id == p.id);
    if (activeProduct?.id == p.id) activeProduct = products.isEmpty ? null : products.first;
    await save();
    notifyListeners();
  }

  Future<void> addRun(RunRecord run) async {
    history.insert(0, run);
    await save();
    notifyListeners();
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final store = AppStore();
  int tab = 0;
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    store.load().then((_) => setState(() => loaded = true));
  }

  @override
  Widget build(BuildContext context) {
    if (!loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: gold)));
    }

    final pages = [
      DashboardPage(store: store, goTo: (i) => setState(() => tab = i)),
      CalculatorPage(store: store),
      ProductsPage(store: store),
      HistoryPage(store: store),
      MorePage(store: store),
    ];

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(child: pages[tab]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            backgroundColor: const Color(0xFF050D16),
            indicatorColor: gold.withOpacity(.18),
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: gold), label: 'Dashboard'),
              NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate, color: gold), label: 'Calculator'),
              NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2, color: gold), label: 'Products'),
              NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history, color: gold), label: 'History'),
              NavigationDestination(icon: Icon(Icons.more_horiz), selectedIcon: Icon(Icons.more_horiz, color: gold), label: 'More'),
            ],
          ),
        );
      },
    );
  }
}

Widget logo({double height = 82}) => Image.asset('assets/nates_logo.png', height: height, fit: BoxFit.contain);

class AppHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final bool showLogo;
  const AppHeader({super.key, required this.title, this.trailing, this.showLogo = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
          if (showLogo) logo(height: 48) else const Icon(Icons.menu, color: gold),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textSoft),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class FancyCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const FancyCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      padding: padding,
      decoration: BoxDecoration(
        color: panel.withOpacity(.88),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(.07)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(.25), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: child,
    );
  }
}

class GoldButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData? icon;
  const GoldButton({super.key, required this.text, required this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon ?? Icons.play_arrow, color: navy),
      label: Text(text, style: const TextStyle(color: navy, fontWeight: FontWeight.w900)),
      style: ElevatedButton.styleFrom(
        backgroundColor: gold,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final AppStore store;
  final ValueChanged<int> goTo;
  const DashboardPage({super.key, required this.store, required this.goTo});

  @override
  Widget build(BuildContext context) {
    final p = store.activeProduct;
    final today = DateTime.now();
    final todayRuns = store.history.where((r) => r.dateTime.year == today.year && r.dateTime.month == today.month && r.dateTime.day == today.day).toList();
    final cases = todayRuns.fold<double>(0, (a, b) => a + b.finishedCasesNeeded);
    final dry = todayRuns.fold<double>(0, (a, b) => a + b.dryPoundsFed);
    final cooked = todayRuns.fold<double>(0, (a, b) => a + b.cookedPounds);

    return ListView(
      children: [
        const SizedBox(height: 10),
        Center(child: logo(height: 86)),
        const Center(
          child: Text("NATE'S PRODUCTION PRO", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textSoft)),
        ),
        const Center(
          child: Text("Blancher & Production Management", style: TextStyle(color: gold, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 10),
        FancyCard(
          child: Row(
            children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('CURRENT PRODUCTION', style: TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.bold)),
                  Text(p?.name ?? 'No product selected', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  Text(p == null ? 'Create a product to begin' : 'Yield ${n(p.growthRate)}  •  Cook ${n(p.cookMinutes)} min', style: const TextStyle(color: muted)),
                ]),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(10)),
                child: const Text('READY', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        FancyCard(
          child: Column(
            children: [
              const Text('QUICK START', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GoldButton(text: 'OPEN CALCULATOR', icon: Icons.calculate, onPressed: () => goTo(1)),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => goTo(2),
                icon: const Icon(Icons.inventory_2, color: gold),
                label: const Text('PRODUCT LIBRARY', style: TextStyle(color: gold)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: gold),
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
        ),
        FancyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("TODAY'S PRODUCTION", style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(children: [
                statBox('CASES', n0(cases)),
                statBox('DRY POUNDS', n0(dry)),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                statBox('COOKED POUNDS', n0(cooked)),
                statBox('RUNS TODAY', todayRuns.length.toString()),
              ]),
            ],
          ),
        ),
      ],
    );
  }

  Widget statBox(String label, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: navy2, borderRadius: BorderRadius.circular(14)),
        child: Column(children: [
          Text(label, style: const TextStyle(color: gold, fontSize: 11)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        ]),
      ),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  final AppStore store;
  const CalculatorPage({super.key, required this.store});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  late final TextEditingController productName;
  late final TextEditingController dryWeight;
  late final TextEditingController secondsPerFeed;
  late final TextEditingController growthRate;
  late final TextEditingController casesNeeded;
  late final TextEditingController caseWeight;
  late final TextEditingController cookDuration;
  CalcResult? result;

  @override
  void initState() {
    super.initState();
    final p = widget.store.activeProduct ?? Product(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Penne Rigate',
      dryWeightPerFeed: 20,
      secondsPerFeed: 33,
      growthRate: 2.05,
      finishedCasesNeeded: 1000,
      caseWeight: 20,
      cookMinutes: 13,
    );
    productName = TextEditingController(text: p.name);
    dryWeight = TextEditingController(text: n(p.dryWeightPerFeed));
    secondsPerFeed = TextEditingController(text: n(p.secondsPerFeed, 0));
    growthRate = TextEditingController(text: n(p.growthRate));
    casesNeeded = TextEditingController(text: n(p.finishedCasesNeeded, 0));
    caseWeight = TextEditingController(text: n(p.caseWeight));
    cookDuration = TextEditingController(text: n(p.cookMinutes));
  }

  double value(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '')) ?? 0;

  void doCalc() {
    try {
      final r = calculateBlancher(
        dryWeightPerFeed: value(dryWeight),
        secondsPerFeed: value(secondsPerFeed),
        growthRate: value(growthRate),
        finishedCasesNeeded: value(casesNeeded),
        caseWeight: value(caseWeight),
        cookMinutes: value(cookDuration),
      );
      setState(() => result = r);
      widget.store.lastResult = r;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> saveProduct() async {
    final existing = widget.store.activeProduct;
    final p = Product(
      id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: productName.text.trim().isEmpty ? 'Unnamed Product' : productName.text.trim(),
      dryWeightPerFeed: value(dryWeight),
      secondsPerFeed: value(secondsPerFeed),
      growthRate: value(growthRate),
      finishedCasesNeeded: value(casesNeeded),
      caseWeight: value(caseWeight),
      cookMinutes: value(cookDuration),
      favorite: existing?.favorite ?? false,
    );
    await widget.store.upsertProduct(p);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product saved')));
  }

  Future<void> startProduction() async {
    doCalc();
    final r = result ?? widget.store.lastResult;
    if (r == null) return;
    final pName = productName.text.trim().isEmpty ? 'Unnamed Product' : productName.text.trim();
    await widget.store.addRun(RunRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      productName: pName,
      dateTime: DateTime.now(),
      stopAtCases: r.stopAtPackedCases,
      finishedCasesNeeded: value(casesNeeded),
      dryPoundsFed: r.dryLbFed,
      cookedPounds: r.cookedLbTotal,
      growthRate: value(growthRate),
    ));
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => TimerPage(
      productName: pName,
      stopMinutes: r.minutesFromStartToStop,
      cookMinutes: value(cookDuration),
    )));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        AppHeader(title: 'Calculator', trailing: IconButton(icon: const Icon(Icons.save, color: gold), onPressed: saveProduct)),
        FancyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('PRODUCT', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              input('Product name', productName, suffix: ''),
              const SizedBox(height: 14),
              const Text('INPUTS', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              input('Dry weight per feed', dryWeight, suffix: 'lb'),
              input('Seconds per feed', secondsPerFeed, suffix: 'sec'),
              input('Growth rate / yield', growthRate, suffix: 'x'),
              input('Finished cases needed', casesNeeded, suffix: 'cases'),
              input('Case weight', caseWeight, suffix: 'lb'),
              input('Blancher cook duration', cookDuration, suffix: 'min'),
              const SizedBox(height: 12),
              GoldButton(text: 'CALCULATE', icon: Icons.calculate, onPressed: doCalc),
            ],
          ),
        ),
        if (result != null) resultsCard(result!),
      ],
    );
  }

  Widget input(String label, TextEditingController controller, {String suffix = ''}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          filled: true,
          fillColor: navy2,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: gold)),
        ),
      ),
    );
  }

  Widget resultsCard(CalcResult r) {
    return FancyCard(
      child: Column(
        children: [
          const Text('STOP FEEDING WHEN PACKED CASES REACH', style: TextStyle(color: textSoft, fontSize: 12)),
          const SizedBox(height: 6),
          Text(n(r.stopAtPackedCases), style: const TextStyle(fontSize: 48, color: gold2, fontWeight: FontWeight.w900)),
          const Text('cases', style: TextStyle(color: textSoft)),
          const Divider(color: Colors.white12, height: 26),
          resultRow('Remaining cases in blancher', '${n(r.flushCases)} cases'),
          resultRow('Cooked pounds per minute', '${n(r.cookedLbPerMin)} lb/min'),
          resultRow('Dry pounds per minute', '${n(r.dryLbPerMin)} lb/min'),
          resultRow('Time from start to stop', mmssFromMinutes(r.minutesFromStartToStop)),
          resultRow('Total dry pounds fed', '${n(r.dryLbFed)} lb'),
          resultRow('Total cooked pounds', '${n(r.cookedLbTotal)} lb'),
          const SizedBox(height: 14),
          GoldButton(text: 'START PRODUCTION TIMER', icon: Icons.play_arrow, onPressed: startProduction),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: saveProduct,
            icon: const Icon(Icons.save, color: gold),
            label: const Text('SAVE / UPDATE PRODUCT', style: TextStyle(color: gold)),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: gold), minimumSize: const Size(double.infinity, 50)),
          ),
        ],
      ),
    );
  }

  Widget resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: muted))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class ProductsPage extends StatefulWidget {
  final AppStore store;
  const ProductsPage({super.key, required this.store});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  String q = '';

  @override
  Widget build(BuildContext context) {
    final items = widget.store.products.where((p) => p.name.toLowerCase().contains(q.toLowerCase())).toList()
      ..sort((a, b) => (b.favorite ? 1 : 0).compareTo(a.favorite ? 1 : 0));

    return ListView(
      children: [
        AppHeader(
          title: 'Products',
          trailing: IconButton(
            icon: const Icon(Icons.add, color: gold),
            onPressed: () => openEditor(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextField(
            onChanged: (v) => setState(() => q = v),
            decoration: InputDecoration(
              hintText: 'Search products...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
        ),
        if (items.isEmpty)
          const FancyCard(child: Center(child: Text('No products yet. Tap + to add one.'))),
        ...items.map((p) => productTile(p)),
      ],
    );
  }

  Widget productTile(Product p) {
    return FancyCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(p.favorite ? Icons.star : Icons.star_border, color: gold),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: () {
                widget.store.activeProduct = p;
                widget.store.notifyListeners();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${p.name} selected')));
              },
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                Text('Yield: ${n(p.growthRate)}  |  Cook: ${n(p.cookMinutes)} min', style: const TextStyle(color: muted)),
                Text('Feed: ${n(p.secondsPerFeed, 0)} sec  |  Case: ${n(p.caseWeight, 0)} lb', style: const TextStyle(color: muted)),
              ]),
            ),
          ),
          IconButton(icon: const Icon(Icons.edit, color: gold), onPressed: () => openEditor(product: p)),
          IconButton(icon: const Icon(Icons.delete_outline, color: red), onPressed: () => widget.store.deleteProduct(p)),
        ],
      ),
    );
  }

  void openEditor({Product? product}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: navy,
      isScrollControlled: true,
      builder: (_) => ProductEditor(store: widget.store, product: product),
    );
  }
}

class ProductEditor extends StatefulWidget {
  final AppStore store;
  final Product? product;
  const ProductEditor({super.key, required this.store, this.product});

  @override
  State<ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends State<ProductEditor> {
  late TextEditingController name;
  late TextEditingController dry;
  late TextEditingController sec;
  late TextEditingController yieldRate;
  late TextEditingController cases;
  late TextEditingController caseW;
  late TextEditingController cook;
  bool favorite = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    name = TextEditingController(text: p?.name ?? '');
    dry = TextEditingController(text: n(p?.dryWeightPerFeed ?? 20));
    sec = TextEditingController(text: n(p?.secondsPerFeed ?? 33, 0));
    yieldRate = TextEditingController(text: n(p?.growthRate ?? 2.05));
    cases = TextEditingController(text: n(p?.finishedCasesNeeded ?? 1000, 0));
    caseW = TextEditingController(text: n(p?.caseWeight ?? 20));
    cook = TextEditingController(text: n(p?.cookMinutes ?? 13));
    favorite = p?.favorite ?? false;
  }

  double val(TextEditingController c) => double.tryParse(c.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 18, right: 18, top: 18, bottom: MediaQuery.of(context).viewInsets.bottom + 18),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Text(widget.product == null ? 'New Product' : 'Edit Product', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            editInput('Product name', name),
            editInput('Dry weight per feed', dry),
            editInput('Seconds per feed', sec),
            editInput('Growth rate / yield', yieldRate),
            editInput('Finished cases needed', cases),
            editInput('Case weight', caseW),
            editInput('Cook duration minutes', cook),
            SwitchListTile(
              value: favorite,
              onChanged: (v) => setState(() => favorite = v),
              title: const Text('Favorite'),
              activeColor: gold,
            ),
            GoldButton(
              text: 'SAVE PRODUCT',
              icon: Icons.save,
              onPressed: () async {
                final p = Product(
                  id: widget.product?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  name: name.text.trim().isEmpty ? 'Unnamed Product' : name.text.trim(),
                  dryWeightPerFeed: val(dry),
                  secondsPerFeed: val(sec),
                  growthRate: val(yieldRate),
                  finishedCasesNeeded: val(cases),
                  caseWeight: val(caseW),
                  cookMinutes: val(cook),
                  favorite: favorite,
                );
                await widget.store.upsertProduct(p);
                if (mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget editInput(String label, TextEditingController c) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: c,
        keyboardType: label == 'Product name' ? TextInputType.text : const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: panel,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}

class TimerPage extends StatefulWidget {
  final String productName;
  final double stopMinutes;
  final double cookMinutes;
  const TimerPage({super.key, required this.productName, required this.stopMinutes, required this.cookMinutes});

  @override
  State<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends State<TimerPage> {
  Timer? timer;
  late int remaining;
  int elapsed = 0;
  bool running = true;

  @override
  void initState() {
    super.initState();
    remaining = (widget.stopMinutes * 60).round();
    start();
  }

  void start() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!running) return;
      setState(() {
        elapsed++;
        if (remaining > 0) remaining--;
      });
      if (remaining == 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('STOP FEEDING NOW'),
          backgroundColor: red,
          duration: Duration(seconds: 8),
        ));
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String clock(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    final h = m ~/ 60;
    final mm = m % 60;
    if (h > 0) return '$h:${mm.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    return '${mm.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final done = remaining == 0;
    return Scaffold(
      backgroundColor: done ? red.withOpacity(.25) : navy,
      body: SafeArea(
        child: ListView(
          children: [
            AppHeader(title: 'Production Timer', trailing: IconButton(icon: const Icon(Icons.close, color: gold), onPressed: () => Navigator.pop(context))),
            Center(child: logo(height: 78)),
            const SizedBox(height: 12),
            Center(child: Text(widget.productName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900))),
            const SizedBox(height: 18),
            FancyCard(
              child: Column(
                children: [
                  Text(done ? 'STOP FEEDING NOW' : 'STOP FEEDING IN', style: TextStyle(color: done ? red : gold, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  Text(clock(remaining), style: TextStyle(fontSize: 70, fontWeight: FontWeight.w900, color: done ? red : green)),
                  LinearProgressIndicator(
                    value: widget.stopMinutes <= 0 ? 0 : 1 - (remaining / (widget.stopMinutes * 60)),
                    color: done ? red : green,
                    backgroundColor: navy2,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 18),
                  Row(children: [
                    Expanded(child: timerBox('ELAPSED', clock(elapsed))),
                    const SizedBox(width: 10),
                    Expanded(child: timerBox('COOK TIME', '${n(widget.cookMinutes)} min')),
                  ]),
                  const SizedBox(height: 18),
                  Row(children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => running = !running),
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: gold), minimumSize: const Size(0, 52)),
                        child: Text(running ? 'PAUSE' : 'RESUME', style: const TextStyle(color: gold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(backgroundColor: red, minimumSize: const Size(0, 52)),
                        child: const Text('STOP RUN', style: TextStyle(fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ])
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget timerBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: navy2, borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Text(label, style: const TextStyle(color: gold, fontSize: 11)),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
      ]),
    );
  }
}

class HistoryPage extends StatelessWidget {
  final AppStore store;
  const HistoryPage({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const AppHeader(title: 'Production History'),
        if (store.history.isEmpty)
          const FancyCard(child: Center(child: Text('No runs recorded yet. Start a production timer to save a run.'))),
        ...store.history.map((r) => FancyCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(width: 4, height: 72, decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${r.dateTime.month}/${r.dateTime.day}/${r.dateTime.year}  ${r.dateTime.hour.toString().padLeft(2, '0')}:${r.dateTime.minute.toString().padLeft(2, '0')}', style: const TextStyle(color: muted)),
                Text(r.productName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                Text('Yield ${n(r.growthRate)}  •  Stop at ${n(r.stopAtCases)} cases', style: const TextStyle(color: muted)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('${n0(r.finishedCasesNeeded)} Cases', style: const TextStyle(fontWeight: FontWeight.w900)),
                Text('${n0(r.cookedPounds)} lb cooked', style: const TextStyle(color: muted)),
              ]),
            ],
          ),
        )),
      ],
    );
  }
}

class MorePage extends StatelessWidget {
  final AppStore store;
  const MorePage({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final totalRuns = store.history.length;
    final totalCases = store.history.fold<double>(0, (a, b) => a + b.finishedCasesNeeded);
    return ListView(
      children: [
        const AppHeader(title: 'Reports & Settings'),
        FancyCard(
          child: Column(
            children: [
              tile(Icons.today, 'Daily Report', 'Summary of today’s production'),
              tile(Icons.calendar_month, 'Weekly Report', 'Summary of this week’s production'),
              tile(Icons.file_upload_outlined, 'Export All Data', 'Export feature placeholder for next version'),
              const Divider(color: Colors.white12),
              resultLine('Total saved products', store.products.length.toString()),
              resultLine('Total production runs', totalRuns.toString()),
              resultLine('Total cases recorded', n0(totalCases)),
            ],
          ),
        ),
        FancyCard(
          child: Column(
            children: [
              Center(child: logo(height: 72)),
              const SizedBox(height: 8),
              const Text("Nate's Fine Foods", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
              const Text('Roseville, California', style: TextStyle(color: gold)),
              const SizedBox(height: 16),
              resultLine('Theme', 'Navy & Gold'),
              resultLine('Default case weight', '20 lb'),
              resultLine('Alarm style', 'Visual + notification bar'),
              resultLine('App version', '1.0.0'),
            ],
          ),
        ),
      ],
    );
  }

  Widget tile(IconData icon, String title, String sub) {
    return ListTile(
      leading: Icon(icon, color: gold),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(sub),
      trailing: const Icon(Icons.chevron_right, color: gold),
    );
  }

  Widget resultLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Expanded(child: Text(label, style: const TextStyle(color: muted))),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
      ]),
    );
  }
}
