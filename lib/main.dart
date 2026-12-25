import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/dinati_database.dart';

int? parseMinorAmount(String input) {
  final normalized = input.trim().replaceAll(',', '.');
  final match = RegExp(r'^([0-9]+)(?:\.([0-9]{1,2}))?$').firstMatch(normalized);
  if (match == null) return null;
  final whole = int.tryParse(match.group(1)!);
  if (whole == null || whole > 90000000000000) return null;
  final fraction = (match.group(2) ?? '').padRight(2, '0');
  final minor = whole * 100 + (fraction.isEmpty ? 0 : int.parse(fraction));
  return minor > 0 ? minor : null;
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DinatiApp());
}
class DinatiApp extends StatelessWidget {
  const DinatiApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF176B5B);
    return MaterialApp(
      title: 'دِيناتي',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF7F9F8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F9F8),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE8EEEB)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF3F6F4),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: AppShell(),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selectedIndex = 0;
  int refreshKey = 0;

  void refreshAll() => setState(() => refreshKey++);

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(key: ValueKey('home-$refreshKey')),
      CustomersPage(onChanged: refreshAll, key: ValueKey('customers-$refreshKey')),
      TransactionsPage(onChanged: refreshAll, key: ValueKey('ledger-$refreshKey')),
      const MorePage(),
    ];
    const destinations = [
      NavigationDestination(
        icon: Icon(Icons.space_dashboard_outlined),
        selectedIcon: Icon(Icons.space_dashboard_rounded),
        label: 'الرئيسية',
      ),
      NavigationDestination(
        icon: Icon(Icons.people_outline_rounded),
        selectedIcon: Icon(Icons.people_rounded),
        label: 'العملاء',
      ),
      NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long_rounded),
        label: 'الحركات',
      ),
      NavigationDestination(
        icon: Icon(Icons.grid_view_rounded),
        selectedIcon: Icon(Icons.grid_view_rounded),
        label: 'المزيد',
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        destinations: destinations,
        onDestinationSelected: (value) =>
            setState(() => selectedIndex = value),
        height: 72,
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<Map<String, Object>> summary;

  @override
  void initState() {
    super.initState();
    summary = _load();
  }

  Future<Map<String, Object>> _load() async {
    final db = DinatiDatabase.instance;
    return {
      'currencyTotals': await db.totalsByCurrency(),
      'customers': await db.customerCount(),
      'recent': await db.transactions(limit: 5),
    };
  }

  void reload() => setState(() => summary = _load());

  String money(Object? minor) =>
      (((minor as int?) ?? 0) / 100).toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, Object>>(
      future: summary,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final currencyTotals =
            data?['currencyTotals'] as List<Map<String, Object?>>? ?? [];
        final recent = data?['recent'] as List<Map<String, Object?>>? ?? [];
        return RefreshIndicator(
          onRefresh: () async => reload(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F1EC),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(Icons.account_balance_wallet_rounded,
                        color: Color(0xFF176B5B)),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('دِيناتي',
                            style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800)),
                        Text('دفتر حساباتك، بصورة أوضح',
                            style: TextStyle(
                                color: Color(0xFF718078), fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'تحديث',
                    onPressed: reload,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text('لوحة التحكم',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              const Text('نظرة سريعة على حساباتك',
                  style: TextStyle(color: Color(0xFF718078))),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xFF21816D), Color(0xFF105347)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('الرصيد الإجمالي المستحق',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 15),
                    Text(
                      snapshot.hasError
                          ? 'تعذر تحميل البيانات'
                          : snapshot.connectionState == ConnectionState.waiting
                              ? '...'
                              : currencyTotals.isEmpty
                                  ? '0.00'
                                  : currencyTotals
                                      .map((row) =>
                                          '${money((row['debts'] as int? ?? 0) - (row['payments'] as int? ?? 0))} ${row['currency']}')
                                      .join('  •  '),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800)),
                    const SizedBox(height: 7),
                    const Text('الرصيد مفصول حسب العملة',
                        style: TextStyle(color: Colors.white70, fontSize: 11)),
                    const SizedBox(height: 18),
                    const Divider(color: Colors.white24),
                    const Row(
                      children: [
                        Icon(Icons.shield_outlined,
                            color: Colors.white70, size: 16),
                        SizedBox(width: 7),
                        Text('تخزين محلي على جهازك',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (currencyTotals.isNotEmpty)
                ...currencyTotals.map((row) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: _MetricCard(
                              title: 'الديون — ${row['currency']}',
                              value: money(row['debts']),
                              icon: Icons.trending_up_rounded,
                              color: const Color(0xFFB66A25),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _MetricCard(
                              title: 'الدفعات — ${row['currency']}',
                              value: money(row['payments']),
                              icon: Icons.south_west_rounded,
                              color: const Color(0xFF287C69),
                            ),
                          ),
                        ],
                      ),
                    )),
              const SizedBox(height: 14),
              _MetricCard(
                title: 'عدد العملاء',
                value: '${data?['customers'] ?? '—'}',
                icon: Icons.people_alt_outlined,
                color: const Color(0xFF526DAA),
              ),
              const SizedBox(height: 25),
              const Text('أحدث الحركات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator())
              else if (snapshot.hasError)
                const _EmptyCard(message: 'حدث خطأ أثناء قراءة البيانات')
              else if (recent.isEmpty)
                const _EmptyCard(message: 'لا توجد حركات مسجلة حتى الآن')
              else
                ...recent.map((row) => _TransactionTile(row: row)),
              const SizedBox(height: 20),
              const Text(
                'كل عملة تظهر بحساب مستقل لمنع خلط أرصدة العملات المختلفة.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF8A9690), fontSize: 11),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  Text(title,
                      style: const TextStyle(
                          color: Color(0xFF78857E), fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Text(message,
                style: const TextStyle(color: Color(0xFF78857E))),
          ),
        ),
      );
}

class CustomersPage extends StatefulWidget {
  const CustomersPage({required this.onChanged, super.key});
  final VoidCallback onChanged;

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final search = TextEditingController();
  late Future<List<Map<String, Object?>>> rows;

  @override
  void initState() {
    super.initState();
    rows = DinatiDatabase.instance.customers();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void reload() {
    setState(() => rows =
        DinatiDatabase.instance.customers(search: search.text));
    widget.onChanged();
  }

  Future<void> addCustomer() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final notes = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة عميل جديد'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: name,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'اسم العميل'),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'اكتب اسم العميل'
                      : null,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notes,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'ملاحظات'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('حفظ العميل'),
          ),
        ],
      ),
    );
    if (saved == true) {
      await DinatiDatabase.instance.addCustomer(
        name: name.text,
        phone: phone.text,
        notes: notes.text,
      );
      reload();
    }
    name.dispose();
    phone.dispose();
    notes.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addCustomer,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('عميل جديد'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
        children: [
          const Text('العملاء',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('أضف عملاءك وتابع أرصدتهم',
              style: TextStyle(color: Color(0xFF718078))),
          const SizedBox(height: 18),
          TextField(
            controller: search,
            onChanged: (_) => reload(),
            decoration: const InputDecoration(
              hintText: 'ابحث بالاسم أو رقم الهاتف',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<Map<String, Object?>>>(
            future: rows,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const _EmptyCard(message: 'تعذر تحميل قائمة العملاء');
              }
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const _EmptyCard(
                    message: 'لا يوجد عملاء بعد. أضف أول عميل للبدء.');
              }
              return Column(
                children: items.map((customer) {
                  final name = customer['name'] as String;
                  final phone = customer['phone'] as String? ?? '';
                  final balanceSummary =
                      customer['balance_summary'] as String? ?? '';
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFE3F1EC),
                        child: Text(name.isEmpty ? '؟' : name.characters.first,
                            style: const TextStyle(
                                color: Color(0xFF176B5B),
                                fontWeight: FontWeight.bold)),
                      ),
                      title: Text(name,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(phone.isEmpty ? 'بدون رقم هاتف' : phone),
                      trailing: SizedBox(
                        width: 112,
                        child: Text(
                          balanceSummary.isEmpty
                              ? '0.00'
                              : balanceSummary.split('|').map((part) {
                                  final pieces = part.split(':');
                                  if (pieces.length != 2) return part;
                                  final value = int.tryParse(pieces[1]) ?? 0;
                                  return '${(value / 100).toStringAsFixed(2)} ${pieces[0]}';
                                }).join('\n'),
                          textAlign: TextAlign.end,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w800),
                        ),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CustomerDetailsPage(
                            customer: customer,
                            onChanged: reload,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class CustomerDetailsPage extends StatefulWidget {
  const CustomerDetailsPage({
    required this.customer,
    required this.onChanged,
    super.key,
  });

  final Map<String, Object?> customer;
  final VoidCallback onChanged;

  @override
  State<CustomerDetailsPage> createState() => _CustomerDetailsPageState();
}

class _CustomerDetailsPageState extends State<CustomerDetailsPage> {
  late Future<List<Map<String, Object?>>> rows;
  late Map<String, Object?> customer;

  @override
  void initState() {
    super.initState();
    customer = Map<String, Object?>.from(widget.customer);
    rows = DinatiDatabase.instance
        .transactions(customerId: customer['id'] as int);
  }

  Future<void> editCustomer() async {
    final name = TextEditingController(text: customer['name'] as String? ?? '');
    final phone = TextEditingController(text: customer['phone'] as String? ?? '');
    final notes = TextEditingController(text: customer['notes'] as String? ?? '');
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تعديل بيانات العميل'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'اسم العميل'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'اسم العميل مطلوب'
                    : null,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'رقم الهاتف'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notes,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'ملاحظات'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('حفظ التعديلات'),
          ),
        ],
      ),
    );
    if (saved == true) {
      await DinatiDatabase.instance.updateCustomer(
        id: customer['id'] as int,
        name: name.text,
        phone: phone.text,
        notes: notes.text,
      );
      if (mounted) {
        setState(() {
          customer = {
            ...customer,
            'name': name.text.trim(),
            'phone': phone.text.trim(),
            'notes': notes.text.trim(),
          };
        });
        widget.onChanged();
      }
    }
    name.dispose();
    phone.dispose();
    notes.dispose();
  }

  Future<void> addEntry(String kind) async {
    final amount = TextEditingController();
    final description = TextEditingController();
    String currency = 'SYP';
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(kind == 'debt' ? 'تسجيل دين' : 'تسجيل دفعة'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: amount,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'المبلغ', hintText: 'مثال: 125.50'),
                validator: (value) {
                  if (parseMinorAmount(value ?? '') == null) {
                    return 'أدخل مبلغاً صحيحاً حتى منزلتين عشريتين';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: currency,
                decoration: const InputDecoration(labelText: 'العملة'),
                items: const [
                  DropdownMenuItem(value: 'SYP', child: Text('ليرة سورية (SYP)')),
                  DropdownMenuItem(value: 'USD', child: Text('دولار أمريكي (USD)')),
                  DropdownMenuItem(value: 'TRY', child: Text('ليرة تركية (TRY)')),
                  DropdownMenuItem(value: 'EUR', child: Text('يورو (EUR)')),
                ],
                onChanged: (value) {
                  if (value != null) currency = value;
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: description,
                decoration: const InputDecoration(labelText: 'البيان / ملاحظة'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء')),
          FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('حفظ')),
        ],
      ),
    );
    if (saved == true) {
      final minor = parseMinorAmount(amount.text)!;
      await DinatiDatabase.instance.addTransaction(
        customerId: customer['id'] as int,
        kind: kind,
        amountMinor: minor,
        currency: currency,
        description: description.text,
      );
      if (!mounted) return;
      final refreshedCustomers = await DinatiDatabase.instance.customers();
      final updatedCustomer = refreshedCustomers.firstWhere(
        (row) => row['id'] == customer['id'],
        orElse: () => customer,
      );
      setState(() {
        customer = updatedCustomer;
        rows = DinatiDatabase.instance
            .transactions(customerId: customer['id'] as int);
      });
      widget.onChanged();
    }
    amount.dispose();
    description.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = customer['name'] as String? ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          IconButton(
            tooltip: 'تعديل بيانات العميل',
            onPressed: editCustomer,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      floatingActionButton: PopupMenuButton<String>(
        tooltip: 'إضافة حركة',
        icon: const Icon(Icons.add_circle, size: 56, color: Color(0xFF176B5B)),
        onSelected: addEntry,
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'debt', child: Text('تسجيل دين جديد')),
          PopupMenuItem(value: 'payment', child: Text('تسجيل دفعة')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          fontSize: 21, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  Text(customer['phone'] as String? ?? '',
                      style: const TextStyle(color: Color(0xFF718078))),
                  const SizedBox(height: 14),
                  Text(
                    'الأرصدة حسب العملة: ${(customer['balance_summary'] as String? ?? 'لا توجد حركات').replaceAll('|', '  •  ').replaceAllMapped(RegExp(r':(-?\d+)'), (m) => ':${(int.parse(m[1]!) / 100).toStringAsFixed(2)}')}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('سجل الحساب',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          FutureBuilder<List<Map<String, Object?>>>(
            future: rows,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const _EmptyCard(message: 'لا توجد حركات لهذا العميل');
              }
              return Column(
                children: items.map((row) => _TransactionTile(row: row)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({required this.onChanged, super.key});
  final VoidCallback onChanged;

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  late Future<List<Map<String, Object?>>> rows;

  @override
  void initState() {
    super.initState();
    rows = DinatiDatabase.instance.transactions();
  }

  void reload() {
    setState(() => rows = DinatiDatabase.instance.transactions());
    widget.onChanged();
  }

  Future<void> addNew() async {
    final customers = await DinatiDatabase.instance.customers();
    if (!mounted) return;
    if (customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف عميلاً أولاً قبل تسجيل حركة')),
      );
      return;
    }
    final chosen = await showModalBottomSheet<Map<String, Object?>>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
                title: Text('اختر العميل',
                    style: TextStyle(fontWeight: FontWeight.bold))),
            ...customers.map((customer) => ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(customer['name'] as String),
                  onTap: () => Navigator.pop(context, customer),
                )),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerDetailsPage(
          customer: chosen,
          onChanged: reload,
        ),
      ),
    );
    reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addNew,
        icon: const Icon(Icons.add_rounded),
        label: const Text('حركة جديدة'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
        children: [
          const Text('الحركات',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('كل الديون والدفعات المسجلة',
              style: TextStyle(color: Color(0xFF718078))),
          const SizedBox(height: 18),
          FutureBuilder<List<Map<String, Object?>>>(
            future: rows,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const _EmptyCard(message: 'تعذر تحميل الحركات');
              }
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const _EmptyCard(message: 'لم تسجل أي دين أو دفعة بعد');
              }
              return Column(
                children: items.map((row) => _TransactionTile(row: row)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.row});
  final Map<String, Object?> row;

  @override
  Widget build(BuildContext context) {
    final debt = row['kind'] == 'debt';
    final amount = (row['amount_minor'] as int? ?? 0) / 100;
    final customer = row['customer_name'] as String? ?? '';
    final description = row['description'] as String? ?? '';
    final date = DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal();
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              debt ? const Color(0xFFFFF0DF) : const Color(0xFFE3F1EC),
          child: Icon(
            debt ? Icons.add_rounded : Icons.south_west_rounded,
            color: debt ? const Color(0xFFB66A25) : const Color(0xFF287C69),
          ),
        ),
        title: Text(
          debt ? 'دين • $customer' : 'دفعة • $customer',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(
          [
            if (description.isNotEmpty) description,
            if (date != null)
              '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}',
          ].join(' — '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          '${debt ? '+' : '−'}${amount.toStringAsFixed(2)} ${row['currency'] ?? ''}',
          style: TextStyle(
            color: debt ? const Color(0xFFB66A25) : const Color(0xFF287C69),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Text('المزيد',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
        SizedBox(height: 5),
        Text('إعدادات التطبيق وأدوات الحساب',
            style: TextStyle(color: Color(0xFF718078))),
        SizedBox(height: 20),
        _MoreTile(
          icon: Icons.backup_outlined,
          title: 'النسخ الاحتياطي',
          subtitle: 'قيد التطوير — سنضيف التصدير والاستعادة الآمنة',
        ),
        _MoreTile(
          icon: Icons.support_agent_rounded,
          title: 'التواصل مع الإدارة',
          subtitle: 'سيظهر رقم التواصل بعد ضبط إعدادات الإدارة',
        ),
        _MoreTile(
          icon: Icons.verified_user_outlined,
          title: 'الاشتراك',
          subtitle: 'تفعيل يدوي من الإدارة، دون دفع إلكتروني',
        ),
        _MoreTile(
          icon: Icons.currency_exchange_rounded,
          title: 'العملة',
          subtitle: 'سيتم إضافة اختيار العملة في الإعدادات',
        ),
        SizedBox(height: 16),
        Text(
          'نسخة الموبايل مستقلة ولا تغيّر قاعدة بيانات نسخة Windows.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF849089), fontSize: 11),
        ),
      ],
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: Icon(icon, color: const Color(0xFF176B5B)),
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle),
        ),
      );
}
).firstMatch(normalized);
  if (match == null) return null;
  final whole = int.tryParse(match.group(1)!);
  if (whole == null || whole > 90000000000000) return null;
  final fraction = (match.group(2) ?? '').padRight(2, '0');
  final minor = whole * 100 + (fraction.isEmpty ? 0 : int.parse(fraction));
  return minor > 0 ? minor : null;
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DinatiApp());
}

class DinatiApp extends StatelessWidget {
  const DinatiApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF176B5B);
    return MaterialApp(
      title: 'دِيناتي',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF7F9F8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F9F8),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE8EEEB)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF3F6F4),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: AppShell(),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selectedIndex = 0;
  int refreshKey = 0;

  void refreshAll() => setState(() => refreshKey++);

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(key: ValueKey('home-$refreshKey')),
      CustomersPage(onChanged: refreshAll, key: ValueKey('customers-$refreshKey')),
      TransactionsPage(onChanged: refreshAll, key: ValueKey('ledger-$refreshKey')),
      const MorePage(),
    ];
    const destinations = [
      NavigationDestination(
        icon: Icon(Icons.space_dashboard_outlined),
        selectedIcon: Icon(Icons.space_dashboard_rounded),
        label: 'الرئيسية',
      ),
      NavigationDestination(
        icon: Icon(Icons.people_outline_rounded),
        selectedIcon: Icon(Icons.people_rounded),
        label: 'العملاء',
      ),
      NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long_rounded),
        label: 'الحركات',
      ),
      NavigationDestination(
        icon: Icon(Icons.grid_view_rounded),
        selectedIcon: Icon(Icons.grid_view_rounded),
        label: 'المزيد',
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        destinations: destinations,
        onDestinationSelected: (value) =>
            setState(() => selectedIndex = value),
        height: 72,
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<Map<String, Object>> summary;

  @override
  void initState() {
    super.initState();
    summary = _load();
  }

  Future<Map<String, Object>> _load() async {
    final db = DinatiDatabase.instance;
    return {
      'currencyTotals': await db.totalsByCurrency(),
      'customers': await db.customerCount(),
      'recent': await db.transactions(limit: 5),
    };
  }

  void reload() => setState(() => summary = _load());

  String money(Object? minor) =>
      (((minor as int?) ?? 0) / 100).toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, Object>>(
      future: summary,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final currencyTotals =
            data?['currencyTotals'] as List<Map<String, Object?>>? ?? [];
        final recent = data?['recent'] as List<Map<String, Object?>>? ?? [];
        return RefreshIndicator(
          onRefresh: () async => reload(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F1EC),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(Icons.account_balance_wallet_rounded,
                        color: Color(0xFF176B5B)),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('دِيناتي',
                            style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800)),
                        Text('دفتر حساباتك، بصورة أوضح',
                            style: TextStyle(
                                color: Color(0xFF718078), fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'تحديث',
                    onPressed: reload,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text('لوحة التحكم',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              const Text('نظرة سريعة على حساباتك',
                  style: TextStyle(color: Color(0xFF718078))),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xFF21816D), Color(0xFF105347)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('الرصيد الإجمالي المستحق',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 15),
                    Text(
                      snapshot.hasError
                          ? 'تعذر تحميل البيانات'
                          : snapshot.connectionState == ConnectionState.waiting
                              ? '...'
                              : currencyTotals.isEmpty
                                  ? '0.00'
                                  : currencyTotals
                                      .map((row) =>
                                          '${money((row['debts'] as int? ?? 0) - (row['payments'] as int? ?? 0))} ${row['currency']}')
                                      .join('  •  '),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800)),
                    const SizedBox(height: 7),
                    const Text('الرصيد مفصول حسب العملة',
                        style: TextStyle(color: Colors.white70, fontSize: 11)),
                    const SizedBox(height: 18),
                    const Divider(color: Colors.white24),
                    const Row(
                      children: [
                        Icon(Icons.shield_outlined,
                            color: Colors.white70, size: 16),
                        SizedBox(width: 7),
                        Text('تخزين محلي على جهازك',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (currencyTotals.isNotEmpty)
                ...currencyTotals.map((row) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: _MetricCard(
                              title: 'الديون — ${row['currency']}',
                              value: money(row['debts']),
                              icon: Icons.trending_up_rounded,
                              color: const Color(0xFFB66A25),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _MetricCard(
                              title: 'الدفعات — ${row['currency']}',
                              value: money(row['payments']),
                              icon: Icons.south_west_rounded,
                              color: const Color(0xFF287C69),
                            ),
                          ),
                        ],
                      ),
                    )),
              const SizedBox(height: 14),
              _MetricCard(
                title: 'عدد العملاء',
                value: '${data?['customers'] ?? '—'}',
                icon: Icons.people_alt_outlined,
                color: const Color(0xFF526DAA),
              ),
              const SizedBox(height: 25),
              const Text('أحدث الحركات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator())
              else if (snapshot.hasError)
                const _EmptyCard(message: 'حدث خطأ أثناء قراءة البيانات')
              else if (recent.isEmpty)
                const _EmptyCard(message: 'لا توجد حركات مسجلة حتى الآن')
              else
                ...recent.map((row) => _TransactionTile(row: row)),
              const SizedBox(height: 20),
              const Text(
                'كل عملة تظهر بحساب مستقل لمنع خلط أرصدة العملات المختلفة.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF8A9690), fontSize: 11),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  Text(title,
                      style: const TextStyle(
                          color: Color(0xFF78857E), fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Text(message,
                style: const TextStyle(color: Color(0xFF78857E))),
          ),
        ),
      );
}

class CustomersPage extends StatefulWidget {
  const CustomersPage({required this.onChanged, super.key});
  final VoidCallback onChanged;

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final search = TextEditingController();
  late Future<List<Map<String, Object?>>> rows;

  @override
  void initState() {
    super.initState();
    rows = DinatiDatabase.instance.customers();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void reload() {
    setState(() => rows =
        DinatiDatabase.instance.customers(search: search.text));
    widget.onChanged();
  }

  Future<void> addCustomer() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final notes = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة عميل جديد'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: name,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'اسم العميل'),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'اكتب اسم العميل'
                      : null,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notes,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'ملاحظات'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('حفظ العميل'),
          ),
        ],
      ),
    );
    if (saved == true) {
      await DinatiDatabase.instance.addCustomer(
        name: name.text,
        phone: phone.text,
        notes: notes.text,
      );
      reload();
    }
    name.dispose();
    phone.dispose();
    notes.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addCustomer,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('عميل جديد'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
        children: [
          const Text('العملاء',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('أضف عملاءك وتابع أرصدتهم',
              style: TextStyle(color: Color(0xFF718078))),
          const SizedBox(height: 18),
          TextField(
            controller: search,
            onChanged: (_) => reload(),
            decoration: const InputDecoration(
              hintText: 'ابحث بالاسم أو رقم الهاتف',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<Map<String, Object?>>>(
            future: rows,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const _EmptyCard(message: 'تعذر تحميل قائمة العملاء');
              }
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const _EmptyCard(
                    message: 'لا يوجد عملاء بعد. أضف أول عميل للبدء.');
              }
              return Column(
                children: items.map((customer) {
                  final name = customer['name'] as String;
                  final phone = customer['phone'] as String? ?? '';
                  final balanceSummary =
                      customer['balance_summary'] as String? ?? '';
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFE3F1EC),
                        child: Text(name.isEmpty ? '؟' : name.characters.first,
                            style: const TextStyle(
                                color: Color(0xFF176B5B),
                                fontWeight: FontWeight.bold)),
                      ),
                      title: Text(name,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(phone.isEmpty ? 'بدون رقم هاتف' : phone),
                      trailing: SizedBox(
                        width: 112,
                        child: Text(
                          balanceSummary.isEmpty
                              ? '0.00'
                              : balanceSummary.split('|').map((part) {
                                  final pieces = part.split(':');
                                  if (pieces.length != 2) return part;
                                  final value = int.tryParse(pieces[1]) ?? 0;
                                  return '${(value / 100).toStringAsFixed(2)} ${pieces[0]}';
                                }).join('\n'),
                          textAlign: TextAlign.end,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w800),
                        ),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CustomerDetailsPage(
                            customer: customer,
                            onChanged: reload,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class CustomerDetailsPage extends StatefulWidget {
  const CustomerDetailsPage({
    required this.customer,
    required this.onChanged,
    super.key,
  });

  final Map<String, Object?> customer;
  final VoidCallback onChanged;

  @override
  State<CustomerDetailsPage> createState() => _CustomerDetailsPageState();
}

class _CustomerDetailsPageState extends State<CustomerDetailsPage> {
  late Future<List<Map<String, Object?>>> rows;
  late Map<String, Object?> customer;

  @override
  void initState() {
    super.initState();
    customer = Map<String, Object?>.from(widget.customer);
    rows = DinatiDatabase.instance
        .transactions(customerId: customer['id'] as int);
  }

  Future<void> editCustomer() async {
    final name = TextEditingController(text: customer['name'] as String? ?? '');
    final phone = TextEditingController(text: customer['phone'] as String? ?? '');
    final notes = TextEditingController(text: customer['notes'] as String? ?? '');
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تعديل بيانات العميل'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'اسم العميل'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'اسم العميل مطلوب'
                    : null,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'رقم الهاتف'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notes,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'ملاحظات'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('حفظ التعديلات'),
          ),
        ],
      ),
    );
    if (saved == true) {
      await DinatiDatabase.instance.updateCustomer(
        id: customer['id'] as int,
        name: name.text,
        phone: phone.text,
        notes: notes.text,
      );
      if (mounted) {
        setState(() {
          customer = {
            ...customer,
            'name': name.text.trim(),
            'phone': phone.text.trim(),
            'notes': notes.text.trim(),
          };
        });
        widget.onChanged();
      }
    }
    name.dispose();
    phone.dispose();
    notes.dispose();
  }

  Future<void> addEntry(String kind) async {
    final amount = TextEditingController();
    final description = TextEditingController();
    String currency = 'SYP';
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(kind == 'debt' ? 'تسجيل دين' : 'تسجيل دفعة'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: amount,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'المبلغ', hintText: 'مثال: 125.50'),
                validator: (value) {
                  final parsed = double.tryParse((value ?? '').trim());
                  if (parsed == null || parsed <= 0 || !parsed.isFinite) {
                    return 'أدخل مبلغاً صحيحاً أكبر من صفر';
                  }
                  if (parsed > 90000000000000) return 'المبلغ كبير جداً';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: currency,
                decoration: const InputDecoration(labelText: 'العملة'),
                items: const [
                  DropdownMenuItem(value: 'SYP', child: Text('ليرة سورية (SYP)')),
                  DropdownMenuItem(value: 'USD', child: Text('دولار أمريكي (USD)')),
                  DropdownMenuItem(value: 'TRY', child: Text('ليرة تركية (TRY)')),
                  DropdownMenuItem(value: 'EUR', child: Text('يورو (EUR)')),
                ],
                onChanged: (value) {
                  if (value != null) currency = value;
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: description,
                decoration: const InputDecoration(labelText: 'البيان / ملاحظة'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء')),
          FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('حفظ')),
        ],
      ),
    );
    if (saved == true) {
      final value = double.parse(amount.text.trim());
      final minor = (value * 100).round();
      await DinatiDatabase.instance.addTransaction(
        customerId: customer['id'] as int,
        kind: kind,
        amountMinor: minor,
        currency: currency,
        description: description.text,
      );
      if (!mounted) return;
      setState(() => rows = DinatiDatabase.instance
          .transactions(customerId: customer['id'] as int));
      widget.onChanged();
    }
    amount.dispose();
    description.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = customer['name'] as String? ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          IconButton(
            tooltip: 'تعديل بيانات العميل',
            onPressed: editCustomer,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      floatingActionButton: PopupMenuButton<String>(
        tooltip: 'إضافة حركة',
        icon: const Icon(Icons.add_circle, size: 56, color: Color(0xFF176B5B)),
        onSelected: addEntry,
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'debt', child: Text('تسجيل دين جديد')),
          PopupMenuItem(value: 'payment', child: Text('تسجيل دفعة')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          fontSize: 21, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  Text(customer['phone'] as String? ?? '',
                      style: const TextStyle(color: Color(0xFF718078))),
                  const SizedBox(height: 14),
                  Text(
                    'الأرصدة حسب العملة: ${(customer['balance_summary'] as String? ?? 'لا توجد حركات').replaceAll('|', '  •  ').replaceAllMapped(RegExp(r':(-?\d+)'), (m) => ':${(int.parse(m[1]!) / 100).toStringAsFixed(2)}')}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('سجل الحساب',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          FutureBuilder<List<Map<String, Object?>>>(
            future: rows,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const _EmptyCard(message: 'لا توجد حركات لهذا العميل');
              }
              return Column(
                children: items.map((row) => _TransactionTile(row: row)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({required this.onChanged, super.key});
  final VoidCallback onChanged;

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  late Future<List<Map<String, Object?>>> rows;

  @override
  void initState() {
    super.initState();
    rows = DinatiDatabase.instance.transactions();
  }

  void reload() {
    setState(() => rows = DinatiDatabase.instance.transactions());
    widget.onChanged();
  }

  Future<void> addNew() async {
    final customers = await DinatiDatabase.instance.customers();
    if (!mounted) return;
    if (customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف عميلاً أولاً قبل تسجيل حركة')),
      );
      return;
    }
    final chosen = await showModalBottomSheet<Map<String, Object?>>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
                title: Text('اختر العميل',
                    style: TextStyle(fontWeight: FontWeight.bold))),
            ...customers.map((customer) => ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(customer['name'] as String),
                  onTap: () => Navigator.pop(context, customer),
                )),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerDetailsPage(
          customer: chosen,
          onChanged: reload,
        ),
      ),
    );
    reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addNew,
        icon: const Icon(Icons.add_rounded),
        label: const Text('حركة جديدة'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
        children: [
          const Text('الحركات',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('كل الديون والدفعات المسجلة',
              style: TextStyle(color: Color(0xFF718078))),
          const SizedBox(height: 18),
          FutureBuilder<List<Map<String, Object?>>>(
            future: rows,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const _EmptyCard(message: 'تعذر تحميل الحركات');
              }
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const _EmptyCard(message: 'لم تسجل أي دين أو دفعة بعد');
              }
              return Column(
                children: items.map((row) => _TransactionTile(row: row)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.row});
  final Map<String, Object?> row;

  @override
  Widget build(BuildContext context) {
    final debt = row['kind'] == 'debt';
    final amount = (row['amount_minor'] as int? ?? 0) / 100;
    final customer = row['customer_name'] as String? ?? '';
    final description = row['description'] as String? ?? '';
    final date = DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal();
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              debt ? const Color(0xFFFFF0DF) : const Color(0xFFE3F1EC),
          child: Icon(
            debt ? Icons.add_rounded : Icons.south_west_rounded,
            color: debt ? const Color(0xFFB66A25) : const Color(0xFF287C69),
          ),
        ),
        title: Text(
          debt ? 'دين • $customer' : 'دفعة • $customer',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(
          [
            if (description.isNotEmpty) description,
            if (date != null)
              '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}',
          ].join(' — '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          '${debt ? '+' : '−'}${amount.toStringAsFixed(2)}',
          style: TextStyle(
            color: debt ? const Color(0xFFB66A25) : const Color(0xFF287C69),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Text('المزيد',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
        SizedBox(height: 5),
        Text('إعدادات التطبيق وأدوات الحساب',
            style: TextStyle(color: Color(0xFF718078))),
        SizedBox(height: 20),
        _MoreTile(
          icon: Icons.backup_outlined,
          title: 'النسخ الاحتياطي',
          subtitle: 'قيد التطوير — سنضيف التصدير والاستعادة الآمنة',
        ),
        _MoreTile(
          icon: Icons.support_agent_rounded,
          title: 'التواصل مع الإدارة',
          subtitle: 'سيظهر رقم التواصل بعد ضبط إعدادات الإدارة',
        ),
        _MoreTile(
          icon: Icons.verified_user_outlined,
          title: 'الاشتراك',
          subtitle: 'تفعيل يدوي من الإدارة، دون دفع إلكتروني',
        ),
        _MoreTile(
          icon: Icons.currency_exchange_rounded,
          title: 'العملة',
          subtitle: 'سيتم إضافة اختيار العملة في الإعدادات',
        ),
        SizedBox(height: 16),
        Text(
          'نسخة الموبايل مستقلة ولا تغيّر قاعدة بيانات نسخة Windows.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF849089), fontSize: 11),
        ),
      ],
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: Icon(icon, color: const Color(0xFF176B5B)),
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle),
        ),
      );
}
