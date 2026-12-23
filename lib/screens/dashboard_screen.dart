import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/transaction.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _hero(context, store),
            const SizedBox(height: 16),
            Text('Ringkasan', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.5,
              children: [
                _stat(context, 'Total Sapi', '${store.totalCows} ekor', Icons.pets, const Color(0xFF2E7D5B)),
                _stat(context, 'Sapi Sehat', '${store.healthyCows} ekor', Icons.favorite, const Color(0xFF3A8F6A)),
                _stat(context, 'Perlu Perhatian', '${store.sickCows} ekor', Icons.medical_services, const Color(0xFFD97706)),
                _stat(context, 'Saldo', formatRupiah(store.balance), Icons.account_balance_wallet, const Color(0xFF1F5C3A)),
              ],
            ),
            const SizedBox(height: 18),
            Text('Transaksi Terbaru', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...store.txs.take(4).map((t) => _txTile(context, t)),
          ],
        );
      },
    );
  }

  Widget _hero(BuildContext context, AppStore store) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0F2A1C), Color(0xFF1F5C3A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2E7D5B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 22, backgroundColor: Colors.white24, child: Icon(Icons.agriculture, color: Colors.white)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(store.farmName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                    Text('${store.location} • ${store.ownerName}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text('Saldo Usaha', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 4),
          Text(formatRupiah(store.balance), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Row(
            children: [
              _mini('Pemasukan', formatRupiah(store.totalIncome), Icons.arrow_downward),
              const SizedBox(width: 16),
              _mini('Pengeluaran', formatRupiah(store.totalExpense), Icons.arrow_upward),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mini(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF333333))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 22),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFFB0BDB6))),
          ]),
        ],
      ),
    );
  }

  Widget _txTile(BuildContext context, Tx t) {
    final isIncome = t.type == TxType.income;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: isIncome ? const Color(0xFF1F3A2E) : const Color(0xFF3A1F1F),
        child: Icon(isIncome ? Icons.south_west : Icons.north_east, color: isIncome ? const Color(0xFF5FCF9A) : const Color(0xFFE57373), size: 18),
      ),
      title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${t.category} • ${t.date.day}/${t.date.month}/${t.date.year}', style: const TextStyle(fontSize: 12, color: Color(0xFFB0BDB6))),
      trailing: Text(
        '${isIncome ? '+' : '-'}${formatRupiah(t.amount)}',
        style: TextStyle(fontWeight: FontWeight.w700, color: isIncome ? const Color(0xFF5FCF9A) : const Color(0xFFE57373)),
      ),
    );
  }
}
