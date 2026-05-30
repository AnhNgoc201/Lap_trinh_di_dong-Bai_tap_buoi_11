import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../model/transaction_model.dart';
import '../../services/wallet_service.dart';
import '../auth/login_screen.dart';
import '../wallet/topup_screen.dart';
import '../wallet/withdraw_screen.dart';
import '../wallet/transfer_screen.dart';
import '../../statistics/statistics_screen.dart';
import '../../profile/profile_screen.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  final _walletService = WalletService();
  static const primary = Color(0xFF6C5CE7);

  final _pages = <Widget>[];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FF),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHome(user),
          const StatisticsScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        selectedItemColor: primary,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined), label: 'Statistics'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Account'),
        ],
      ),
    );
  }

  Widget _buildHome(User? user) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6C5CE7), Color(0xFF4834D4)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('zhippay',
                    style: TextStyle(color: Colors.white,
                        fontSize: 22, fontWeight: FontWeight.bold)),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20)),
                    child: const Row(children: [
                      Icon(Icons.star, color: Colors.amber, size: 14),
                      SizedBox(width: 4),
                      Text('rewards',
                          style: TextStyle(color: Colors.white, fontSize: 12)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.notifications_outlined, color: Colors.white),
                ]),
              ]),
              const SizedBox(height: 20),
              const Text('Total balance',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 4),
              StreamBuilder<double>(
                stream: _walletService.balanceStream(),
                builder: (_, snap) {
                  final bal = snap.data ?? 0.0;
                  return Text(
                    '\$${NumberFormat('#,##0.00').format(bal)}',
                    style: const TextStyle(color: Colors.white,
                        fontSize: 32, fontWeight: FontWeight.bold),
                  );
                },
              ),
              const SizedBox(height: 20),
              // Action buttons
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _actionBtn(Icons.add, 'Top up', () => _goto(TopUpScreen())),
                    _actionBtn(Icons.swap_horiz, 'Transfer',
                            () => _goto(const TransferScreen())),
                    _actionBtn(Icons.arrow_upward, 'Withdraw',
                            () => _goto(const WithdrawScreen())),
                    _actionBtn(Icons.history, 'History', () {}),
                  ]),
            ]),
          ),

          const SizedBox(height: 16),

          // Latest transactions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Latest transaction',
                          style: TextStyle(fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      TextButton(onPressed: () {},
                          child: const Text('see all',
                              style: TextStyle(color: primary))),
                    ]),
                StreamBuilder<List<TransactionModel>>(
                  stream: _walletService.transactionStream(),
                  builder: (_, snap) {
                    if (!snap.hasData || snap.data!.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: Text('Chưa có giao dịch nào',
                            style: TextStyle(color: Colors.grey))),
                      );
                    }
                    final txs = snap.data!.take(5).toList();
                    return Column(
                      children: txs.map((t) => _txItem(t)).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  void _goto(Widget screen) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => screen));

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ]),
    );
  }

  Widget _txItem(TransactionModel t) {
    final isIncome = t.type == 'topup';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            color: isIncome
                ? Colors.green.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            isIncome ? Icons.arrow_downward : Icons.arrow_upward,
            color: isIncome ? Colors.green : Colors.red, size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.description,
                style: const TextStyle(fontWeight: FontWeight.w500)),
            Text(DateFormat('MMM dd, yyyy').format(t.date),
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        )),
        Text(
          '${isIncome ? '+' : '-'}\$${t.amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isIncome ? Colors.green : Colors.red,
          ),
        ),
      ]),
    );
  }
}