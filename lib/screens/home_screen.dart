import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import 'earnings_screen.dart';
import 'login_screen.dart';
import 'add_earning_screen.dart';
import 'add_investment_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _db = DatabaseService();

  final List<Widget> _screens = [
    const _DashboardTab(),
    const EarningsScreen(),
    const InvestmentsScreen(),
    const PlansScreen(),
    const MembersScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFF1E3A5F).withOpacity(0.1),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: Color(0xFF1E3A5F)),
              label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.trending_up_outlined),
              selectedIcon:
                  Icon(Icons.trending_up, color: Color(0xFF1E3A5F)),
              label: 'Earnings'),
          NavigationDestination(
              icon: Icon(Icons.account_balance_outlined),
              selectedIcon:
                  Icon(Icons.account_balance, color: Color(0xFF1E3A5F)),
              label: 'Invest'),
          NavigationDestination(
              icon: Icon(Icons.flag_outlined),
              selectedIcon: Icon(Icons.flag, color: Color(0xFF1E3A5F)),
              label: 'Plans'),
          NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people, color: Color(0xFF1E3A5F)),
              label: 'Members'),
        ],
      ),
      floatingActionButton: _currentIndex == 1
          ? FloatingActionButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(
                      builder: (_) => const AddEarningScreen())),
              backgroundColor: const Color(0xFF1E3A5F),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : _currentIndex == 2
              ? FloatingActionButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const AddInvestmentScreen())),
                  backgroundColor: const Color(0xFF1E3A5F),
                  child: const Icon(Icons.add, color: Colors.white),
                )
              : null,
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    final db = DatabaseService();
    final name = auth.currentUser?.displayName ?? 'Family';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Good day,',
                          style: TextStyle(
                              color: Colors.grey, fontSize: 14)),
                      Text(name,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3A5F))),
                    ],
                  ),
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            const Color(0xFF1E3A5F).withOpacity(0.1),
                        child: const Icon(Icons.notifications_outlined,
                            color: Color(0xFF1E3A5F)),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () async {
                          await auth.logout();
                          if (context.mounted) {
                            Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const LoginScreen()));
                          }
                        },
                        child: CircleAvatar(
                          backgroundColor:
                              const Color(0xFF1E3A5F).withOpacity(0.1),
                          child: const Icon(Icons.logout,
                              color: Color(0xFF1E3A5F), size: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Summary cards
              FutureBuilder<Map<String, double>>(
                future: db.getDashboardTotals(),
                builder: (context, snap) {
                  final earnings = snap.data?['earnings'] ?? 0;
                  final investments = snap.data?['investments'] ?? 0;
                  final balance = snap.data?['balance'] ?? 0;
                  return Column(
                    children: [
                      // Main balance card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3A5F),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Family Balance',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 14)),
                            const SizedBox(height: 8),
                            Text(
                              '\$${balance.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            const Text('Total family net',
                                style: TextStyle(
                                    color: Colors.white38, fontSize: 12)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                              child: _SummaryCard(
                            label: 'Total Earnings',
                            value: '\$${earnings.toStringAsFixed(2)}',
                            icon: Icons.trending_up,
                            color: Colors.green,
                          )),
                          const SizedBox(width: 12),
                          Expanded(
                              child: _SummaryCard(
                            label: 'Total Invested',
                            value: '\$${investments.toStringAsFixed(2)}',
                            icon: Icons.account_balance,
                            color: Colors.blue,
                          )),
                        ],
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              const Text('Quick actions',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F))),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.add_circle_outline,
                      label: 'Add Earning',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AddEarningScreen())),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.savings_outlined,
                      label: 'Add Investment',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AddInvestmentScreen())),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A5F))),
          Text(label,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF1E3A5F), size: 28),
            const SizedBox(height: 6),
            Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1E3A5F))),
          ],
        ),
      ),
    );
  }
}
