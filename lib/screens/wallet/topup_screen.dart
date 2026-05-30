import 'package:flutter/material.dart';
import '../../services/wallet_service.dart';

class TopUpScreen extends StatefulWidget {
  const TopUpScreen({super.key});
  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  bool _loading = false;
  static const primary = Color(0xFF6C5CE7);

  final _quickAmounts = [50.0, 100.0, 200.0, 500.0];

  Future<void> _topUp() async {
    final amount = double.tryParse(_amount.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nhập số tiền hợp lệ')));
      return;
    }
    setState(() => _loading = true);
    try {
      await WalletService().topUp(amount, _note.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Nạp tiền thành công!'),
                backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: primary,
          title: const Text('Nạp tiền', style: TextStyle(color: Colors.white)),
          iconTheme: const IconThemeData(color: Colors.white)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Số tiền', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              prefixText: '\$ ',
              hintText: '0.00',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(spacing: 8, children: _quickAmounts.map((a) =>
              ActionChip(
                label: Text('\$$a'),
                onPressed: () => _amount.text = a.toString(),
                backgroundColor: primary.withOpacity(0.1),
                labelStyle: const TextStyle(color: primary),
              )).toList()),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            decoration: InputDecoration(
              hintText: 'Ghi chú (tùy chọn)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _topUp,
                style: ElevatedButton.styleFrom(backgroundColor: primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14))),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Nạp tiền',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              )),
        ]),
      ),
    );
  }
}