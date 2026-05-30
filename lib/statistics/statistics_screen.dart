import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../model/transaction_model.dart';
import '../../services/wallet_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});
  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  String _range = '1 tháng';
  List<TransactionModel> _txs = [];
  bool _loading = false;
  static const primary = Color(0xFF6C5CE7);

  final _ranges = ['1 tháng', '1 quý', '1 năm'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final now = DateTime.now();
    DateTime from;
    if (_range == '1 tháng') {
      from = DateTime(now.year, now.month - 1, now.day);
    } else if (_range == '1 quý') {
      from = DateTime(now.year, now.month - 3, now.day);
    } else {
      from = DateTime(now.year - 1, now.month, now.day);
    }
    final txs = await WalletService().getTransactionsByRange(from, now);
    setState(() { _txs = txs; _loading = false; });
  }

  double get _totalIn => _txs
      .where((t) => t.type == 'topup')
      .fold(0, (s, t) => s + t.amount);

  double get _totalOut => _txs
      .where((t) => t.type != 'topup')
      .fold(0, (s, t) => s + t.amount);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Thống kê',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          // Range selector
          Row(children: _ranges.map((r) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(r),
              selected: _range == r,
              onSelected: (_) {
                setState(() => _range = r);
                _load();
              },
              selectedColor: primary,
              labelStyle: TextStyle(
                  color: _range == r ? Colors.white : Colors.black),
            ),
          )).toList()),
          const SizedBox(height: 20),

          if (_loading)
            const Center(child: CircularProgressIndicator())
          else ...[
            // Summary cards
            Row(children: [
              _summaryCard('Thu', _totalIn, Colors.green),
              const SizedBox(width: 12),
              _summaryCard('Chi', _totalOut, Colors.red),
            ]),
            const SizedBox(height: 20),

            // Bar chart
            if (_txs.isNotEmpty) ...[
              const Text('Biểu đồ dòng tiền',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: BarChart(BarChartData(
                  barGroups: _buildBarGroups(),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) => Text(
                          _getLabel(v.toInt()),
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                  ),
                )),
              ),
            ] else
              const Center(child: Text('Không có dữ liệu',
                  style: TextStyle(color: Colors.grey))),
          ],
        ]),
      ),
    );
  }

  List<BarChartGroupData> _buildBarGroups() {
    final Map<int, double> inMap = {}, outMap = {};
    for (final t in _txs) {
      final key = t.date.month;
      if (t.type == 'topup') {
        inMap[key] = (inMap[key] ?? 0) + t.amount;
      } else {
        outMap[key] = (outMap[key] ?? 0) + t.amount;
      }
    }
    final keys = {...inMap.keys, ...outMap.keys}.toList()..sort();
    return keys.asMap().entries.map((e) => BarChartGroupData(
      x: e.key,
      barRods: [
        BarChartRodData(
            toY: inMap[e.value] ?? 0, color: Colors.green, width: 10),
        BarChartRodData(
            toY: outMap[e.value] ?? 0, color: Colors.red, width: 10),
      ],
    )).toList();
  }

  String _getLabel(int index) {
    final Map<int, double> inMap = {};
    for (final t in _txs) {
      inMap[t.date.month] = (inMap[t.date.month] ?? 0) + t.amount;
    }
    final keys = inMap.keys.toList()..sort();
    if (index < keys.length) return 'T${keys[index]}';
    return '';
  }

  Widget _summaryCard(String label, double amount, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('\$${NumberFormat('#,##0.00').format(amount)}',
              style: TextStyle(color: color, fontSize: 18,
                  fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}