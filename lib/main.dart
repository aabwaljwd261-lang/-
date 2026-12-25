import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
          surface: const Color(0xFFF7F9F8),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F9F8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F9F8),
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFE8EEEB)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF3F6F4),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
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

  static const pages = [
    DashboardPage(),
    SimplePage(
      title: 'العملاء',
      subtitle: 'إدارة العملاء والبحث في الحسابات',
      icon: Icons.people_alt_outlined,
    ),
    SimplePage(
      title: 'الحركات',
      subtitle: 'الديون والدفعات وسجل العمليات',
      icon: Icons.swap_horiz_rounded,
    ),
    SimplePage(
      title: 'التقارير',
      subtitle: 'كشوف الحساب وملخصات النشاط',
      icon: Icons.insert_chart_outlined_rounded,
    ),
    SimplePage(
      title: 'المزيد',
      subtitle: 'الإعدادات والنسخ الاحتياطي والتواصل',
      icon: Icons.grid_view_rounded,
    ),
  ];

  static const destinations = [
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
      icon: Icon(Icons.query_stats_outlined),
      selectedIcon: Icon(Icons.query_stats_rounded),
      label: 'التقارير',
    ),
    NavigationDestination(
      icon: Icon(Icons.menu_rounded),
      selectedIcon: Icon(Icons.menu_open_rounded),
      label: 'المزيد',
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F1EC),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Color(0xFF176B5B),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'دِيناتي',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.5,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'دفتر حساباتك، بصورة أوضح',
                          style: TextStyle(
                            color: Color(0xFF718078),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_none_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text(
                'لوحة التحكم',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              const Text(
                'نظرة سريعة على حساباتك',
                style: TextStyle(color: Color(0xFF718078)),
              ),
              const SizedBox(height: 20),
              const _BalanceCard(),
              const SizedBox(height: 14),
              const Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      title: 'إجمالي الديون',
                      value: '—',
                      icon: Icons.trending_up_rounded,
                      color: Color(0xFFB66A25),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      title: 'إجمالي الدفعات',
                      value: '—',
                      icon: Icons.south_west_rounded,
                      color: Color(0xFF287C69),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'إجراءات سريعة',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('عرض الكل'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Expanded(
                    child: _ActionTile(
                      icon: Icons.person_add_alt_1_rounded,
                      title: 'عميل جديد',
                      tint: Color(0xFFE6F1ED),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _ActionTile(
                      icon: Icons.add_card_rounded,
                      title: 'تسجيل دين',
                      tint: Color(0xFFFFF0DF),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _ActionTile(
                      icon: Icons.payments_outlined,
                      title: 'تسجيل دفعة',
                      tint: Color(0xFFE8EDFA),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              const Row(
                children: [
                  Expanded(
                    child: Text(
                      'أحدث الحركات',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    'آخر العمليات',
                    style: TextStyle(color: Color(0xFF849089), fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const _EmptyActivity(),
              const SizedBox(height: 16),
              const Text(
                'هذه واجهة تأسيسية. ستظهر الأرقام والحركات بعد ربط قاعدة البيانات المحلية.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF8A9690), fontSize: 11),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF21816D), Color(0xFF105347)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined,
                  color: Colors.white70, size: 19),
              SizedBox(width: 8),
              Text(
                'الرصيد الإجمالي المستحق',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Spacer(),
              Icon(Icons.more_horiz, color: Colors.white70),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            '— — —',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'سيتم احتساب الرصيد من سجل الديون والدفعات',
            style: TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 20),
          Container(height: 1, color: Colors.white24),
          const SizedBox(height: 14),
          const Row(
            children: [
              Icon(Icons.shield_outlined, color: Colors.white70, size: 15),
              SizedBox(width: 6),
              Text(
                'بياناتك محفوظة محلياً',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
              Spacer(),
              Icon(Icons.arrow_back_rounded, color: Colors.white),
            ],
          ),
        ],
      ),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 13),
            Text(
              value,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: const TextStyle(color: Color(0xFF78857E), fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.tint,
  });

  final IconData icon;
  final String title;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
        child: Column(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: const Color(0xFF315E52), size: 21),
            ),
            const SizedBox(height: 9),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyActivity extends StatelessWidget {
  const _EmptyActivity();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: Color(0xFFF0F4F2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                color: Color(0xFF829189),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'لا توجد حركات بعد',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'ستظهر هنا أحدث الديون والدفعات',
              style: TextStyle(color: Color(0xFF849089), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class SimplePage extends StatelessWidget {
  const SimplePage({
    required this.title,
    required this.subtitle,
    required this.icon,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFFE3F1EC),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, size: 34, color: const Color(0xFF176B5B)),
            ),
            const SizedBox(height: 20),
            Text(title,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF718078)),
            ),
            const SizedBox(height: 18),
            const Chip(
              avatar: Icon(Icons.construction_outlined, size: 16),
              label: Text('قيد التطوير'),
            ),
          ],
        ),
      ),
    );
  }
}
