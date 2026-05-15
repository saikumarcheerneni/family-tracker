import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/earning_model.dart';
import '../models/investment_model.dart';
import '../models/plan_model.dart';

// ─── EARNINGS SCREEN ────────────────────────────────────────────────────────

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService();
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Earnings',
            style: TextStyle(
                color: Color(0xFF1E3A5F), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: StreamBuilder<List<EarningModel>>(
        stream: db.getEarnings(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final earnings = snap.data ?? [];
          if (earnings.isEmpty) {
            return const Center(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.trending_up, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text('No earnings yet',
                    style: TextStyle(color: Colors.grey, fontSize: 16)),
                Text('Tap + to add your first earning',
                    style: TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: earnings.length,
            itemBuilder: (_, i) => _EarningCard(earning: earnings[i]),
          );
        },
      ),
    );
  }
}

class _EarningCard extends StatelessWidget {
  final EarningModel earning;
  const _EarningCard({required this.earning});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.trending_up, color: Colors.green),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(earning.source,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(earning.memberName,
                    style: const TextStyle(
                        color: Colors.grey, fontSize: 12)),
                Text(
                    '${earning.date.day}/${earning.date.month}/${earning.date.year}',
                    style:
                        const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('+\$${earning.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
              if (earning.attachmentUrl.isNotEmpty)
                const Icon(Icons.attach_file, size: 14, color: Colors.grey),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── INVESTMENTS SCREEN ─────────────────────────────────────────────────────

class InvestmentsScreen extends StatelessWidget {
  const InvestmentsScreen({super.key});

  static const Map<String, IconData> _typeIcons = {
    'cash': Icons.attach_money,
    'property': Icons.home,
    'business': Icons.business,
    'stocks': Icons.show_chart,
  };

  static const Map<String, Color> _typeColors = {
    'cash': Colors.green,
    'property': Colors.blue,
    'business': Colors.orange,
    'stocks': Colors.purple,
  };

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService();
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Investments',
            style: TextStyle(
                color: Color(0xFF1E3A5F), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: StreamBuilder<List<InvestmentModel>>(
        stream: db.getInvestments(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return const Center(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.account_balance, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text('No investments yet',
                    style: TextStyle(color: Colors.grey, fontSize: 16)),
                Text('Tap + to add your first investment',
                    style: TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final inv = items[i];
              final color = _typeColors[inv.type] ?? Colors.grey;
              final icon = _typeIcons[inv.type] ?? Icons.attach_money;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: color),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(inv.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14)),
                          Text(inv.memberName,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12)),
                          Text(inv.type.toUpperCase(),
                              style: TextStyle(
                                  color: color,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('\$${inv.amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF1E3A5F))),
                        if (inv.attachmentUrl.isNotEmpty)
                          const Icon(Icons.attach_file,
                              size: 14, color: Colors.grey),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ─── PLANS SCREEN ───────────────────────────────────────────────────────────

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService();
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Future Plans',
            style: TextStyle(
                color: Color(0xFF1E3A5F), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFF1E3A5F)),
            onPressed: () => _showAddPlanDialog(context, db),
          ),
        ],
      ),
      body: StreamBuilder<List<PlanModel>>(
        stream: db.getPlans(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final plans = snap.data ?? [];
          if (plans.isEmpty) {
            return const Center(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.flag, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text('No plans yet',
                    style: TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: plans.length,
            itemBuilder: (_, i) => _PlanCard(plan: plans[i], db: db),
          );
        },
      ),
    );
  }

  void _showAddPlanDialog(BuildContext context, DatabaseService db) {
    final titleC = TextEditingController();
    final descC = TextEditingController();
    final amountC = TextEditingController();
    DateTime targetDate = DateTime.now().add(const Duration(days: 30));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add Future Plan',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                  controller: titleC,
                  decoration: const InputDecoration(
                      labelText: 'Plan title',
                      border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(
                  controller: descC,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(
                  controller: amountC,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Target amount (\$)',
                      border: OutlineInputBorder())),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A5F)),
                  onPressed: () async {
                    if (titleC.text.isEmpty || amountC.text.isEmpty) return;
                    await db.addPlan(PlanModel(
                      id: '',
                      createdByName: 'Family',
                      title: titleC.text.trim(),
                      description: descC.text.trim(),
                      targetAmount: double.parse(amountC.text),
                      targetDate: targetDate,
                    ));
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save Plan',
                      style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final PlanModel plan;
  final DatabaseService db;
  const _PlanCard({required this.plan, required this.db});

  Color get _statusColor {
    switch (plan.status) {
      case 'completed': return Colors.green;
      case 'in-progress': return Colors.orange;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(plan.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(plan.status,
                    style: TextStyle(
                        color: _statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          if (plan.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(plan.description,
                  style:
                      const TextStyle(color: Colors.grey, fontSize: 12)),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Target: \$${plan.targetAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                      color: Color(0xFF1E3A5F),
                      fontWeight: FontWeight.w600)),
              Text(
                  'By ${plan.targetDate.day}/${plan.targetDate.month}/${plan.targetDate.year}',
                  style:
                      const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: ['pending', 'in-progress', 'completed'].map((s) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => db.updatePlanStatus(plan.id, s),
                  child: Text(s,
                      style: TextStyle(
                          fontSize: 11,
                          color: plan.status == s
                              ? _statusColor
                              : Colors.grey,
                          fontWeight: plan.status == s
                              ? FontWeight.bold
                              : FontWeight.normal)),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ─── MEMBERS SCREEN ─────────────────────────────────────────────────────────

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = DatabaseService();
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Family Members',
            style: TextStyle(
                color: Color(0xFF1E3A5F), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: db.getMembers(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final members = snap.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: members.length,
            itemBuilder: (_, i) {
              final m = members[i];
              final name = m['name'] ?? 'Unknown';
              final initials = name.isNotEmpty
                  ? name.split(' ').map((w) => w[0]).take(2).join()
                  : '?';
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor:
                          const Color(0xFF1E3A5F).withOpacity(0.1),
                      child: Text(initials.toUpperCase(),
                          style: const TextStyle(
                              color: Color(0xFF1E3A5F),
                              fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15)),
                          Text(m['email'] ?? '',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color:
                            const Color(0xFF1E3A5F).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(m['role'] ?? 'Member',
                          style: const TextStyle(
                              color: Color(0xFF1E3A5F),
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
