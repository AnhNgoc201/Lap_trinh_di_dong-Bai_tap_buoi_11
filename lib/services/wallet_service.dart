import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../model/transaction_model.dart';

class WalletService {
  final _db = FirebaseDatabase.instance.ref();
  final _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  // Khởi tạo ví
  Future<void> initWallet() async {
    final snap = await _db.child('wallets/$uid/balance').get();
    if (!snap.exists) {
      await _db.child('wallets/$uid/balance').set(0.0);
    }
  }

  // Lắng nghe số dư realtime
  Stream<double> balanceStream() {
    return _db.child('wallets/$uid/balance').onValue.map((event) {
      return (event.snapshot.value as num?)?.toDouble() ?? 0.0;
    });
  }

  // Nạp tiền
  Future<void> topUp(double amount, String note) async {
    final snap = await _db.child('wallets/$uid/balance').get();
    final current = (snap.value as num?)?.toDouble() ?? 0.0;
    await _db.child('wallets/$uid/balance').set(current + amount);
    await _db.child('wallets/$uid/transactions').push().set({
      'type': 'topup',
      'amount': amount,
      'description': note.isEmpty ? 'Nạp tiền' : note,
      'date': DateTime.now().toIso8601String(),
    });
  }

  // Rút tiền
  Future<void> withdraw(double amount, String note) async {
    final snap = await _db.child('wallets/$uid/balance').get();
    final current = (snap.value as num?)?.toDouble() ?? 0.0;
    if (current < amount) throw 'Số dư không đủ';
    await _db.child('wallets/$uid/balance').set(current - amount);
    await _db.child('wallets/$uid/transactions').push().set({
      'type': 'withdraw',
      'amount': amount,
      'description': note.isEmpty ? 'Rút tiền' : note,
      'date': DateTime.now().toIso8601String(),
    });
  }

  // Chuyển khoản
  Future<void> transfer(double amount, String toEmail, String note) async {
    // Tìm uid người nhận qua email
    final usersSnap = await _db.child('users').get();
    String? toUid;
    if (usersSnap.exists) {
      final users = Map<String, dynamic>.from(usersSnap.value as Map);
      users.forEach((key, value) {
        final u = Map<String, dynamic>.from(value as Map);
        if (u['email'] == toEmail) toUid = key;
      });
    }
    if (toUid == null) throw 'Không tìm thấy người dùng';

    // Trừ tiền người gửi
    final fromSnap = await _db.child('wallets/$uid/balance').get();
    final fromBalance = (fromSnap.value as num?)?.toDouble() ?? 0.0;
    if (fromBalance < amount) throw 'Số dư không đủ';

    // Cộng tiền người nhận
    final toSnap = await _db.child('wallets/$toUid/balance').get();
    final toBalance = (toSnap.value as num?)?.toDouble() ?? 0.0;

    await _db.child('wallets/$uid/balance').set(fromBalance - amount);
    await _db.child('wallets/$toUid/balance').set(toBalance + amount);

    final desc = note.isEmpty ? 'Chuyển khoản tới $toEmail' : note;
    await _db.child('wallets/$uid/transactions').push().set({
      'type': 'transfer',
      'amount': amount,
      'description': desc,
      'date': DateTime.now().toIso8601String(),
    });
    await _db.child('wallets/$toUid/transactions').push().set({
      'type': 'topup',
      'amount': amount,
      'description': 'Nhận tiền từ ${_auth.currentUser?.email}',
      'date': DateTime.now().toIso8601String(),
    });
  }

  // Lịch sử giao dịch realtime
  Stream<List<TransactionModel>> transactionStream() {
    return _db.child('wallets/$uid/transactions')
        .orderByChild('date')
        .onValue
        .map((event) {
      if (!event.snapshot.exists) return [];
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      final list = data.entries.map((e) {
        final val = Map<String, dynamic>.from(e.value as Map);
        return TransactionModel(
          id: e.key,
          type: val['type'] ?? '',
          amount: (val['amount'] as num).toDouble(),
          description: val['description'] ?? '',
          date: DateTime.parse(val['date']),
        );
      }).toList();
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  // Thống kê theo khoảng thời gian
  Future<List<TransactionModel>> getTransactionsByRange(
      DateTime from, DateTime to) async {
    final snap = await _db.child('wallets/$uid/transactions').get();
    if (!snap.exists) return [];
    final data = Map<String, dynamic>.from(snap.value as Map);
    return data.entries.map((e) {
      final val = Map<String, dynamic>.from(e.value as Map);
      return TransactionModel(
        id: e.key,
        type: val['type'] ?? '',
        amount: (val['amount'] as num).toDouble(),
        description: val['description'] ?? '',
        date: DateTime.parse(val['date']),
      );
    }).where((t) =>
    t.date.isAfter(from) && t.date.isBefore(to)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}