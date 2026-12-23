import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/transaction.dart';

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(children: [
                Expanded(child: _summary('Pemasukan', store.totalIncome, const Color(0xFF2E7D5B), Icons.south_west)),
                const SizedBox(width: 10),
                Expanded(child: _summary('Pengeluaran', store.totalExpense, const Color(0xFFD14343), Icons.north_east)),
              ]),
              const SizedBox(height: 10),
              _summary('Saldo Bersih', store.balance, const Color(0xFF1F5C3A), Icons.account_balance_wallet, full: true),
              const SizedBox(height: 18),
              Text('Riwayat Transaksi', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (store.txs.isEmpty)
                const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Belum ada transaksi.')))
              else
                ...store.txs.map((t) => _tile(context, store, t)),
              const SizedBox(height: 70),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAdd(context, store),
            icon: const Icon(Icons.add),
            label: const Text('Catat Transaksi'),
          ),
        );
      },
    );
  }

  Widget _summary(String label, int value, Color color, IconData icon, {bool full = false}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF333333))),
      child: Row(children: [
        CircleAvatar(backgroundColor: color.withValues(alpha: 0.18), child: Icon(icon, color: color, size: 20)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Color(0xFFB0BDB6), fontSize: 12)),
          Text(formatRupiah(value), style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: full ? 20 : 16)),
        ])),
      ]),
    );
  }

  Widget _tile(BuildContext context, AppStore store, Tx t) {
    final isIncome = t.type == TxType.income;
    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), color: const Color(0xFF3A1F1F), child: const Icon(Icons.delete, color: Color(0xFFE57373))),
      onDismissed: (_) => store.deleteTx(t.id),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: isIncome ? const Color(0xFF1F3A2E) : const Color(0xFF3A1F1F),
          child: Icon(isIncome ? Icons.south_west : Icons.north_east, color: isIncome ? const Color(0xFF5FCF9A) : const Color(0xFFE57373), size: 18),
        ),
        title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
        subtitle: Text('${t.category} • ${t.date.day}/${t.date.month}/${t.date.year}  (geser kiri untuk hapus)', style: const TextStyle(fontSize: 12, color: Color(0xFFB0BDB6))),
        trailing: Text('${isIncome ? '+' : '-'}${formatRupiah(t.amount)}',
            style: TextStyle(fontWeight: FontWeight.w700, color: isIncome ? const Color(0xFF5FCF9A) : const Color(0xFFE57373))),
      ),
    );
  }

  void _showAdd(BuildContext context, AppStore store) {
    final titleC = TextEditingController();
    final amountC = TextEditingController();
    final categoryC = TextEditingController();
    TxType type = TxType.expense;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(builder: (context, setModal) {
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Catat Transaksi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            SegmentedButton<TxType>(
              segments: const [
                ButtonSegment(value: TxType.income, label: Text('Pemasukan'), icon: Icon(Icons.south_west)),
                ButtonSegment(value: TxType.expense, label: Text('Pengeluaran'), icon: Icon(Icons.north_east)),
              ],
              selected: {type},
              onSelectionChanged: (s) => setModal(() => type = s.first),
            ),
            const SizedBox(height: 12),
            TextField(controller: titleC, decoration: const InputDecoration(labelText: 'Keterangan', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: amountC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nominal (Rp)', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: categoryC, decoration: const InputDecoration(labelText: 'Kategori (mis. Pakan/Penjualan)', border: OutlineInputBorder())),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final amount = int.tryParse(amountC.text.trim());
                  if (titleC.text.trim().isEmpty || amount == null || amount <= 0) return;
                  store.addTx(Tx(
                    id: 'T${DateTime.now().millisecondsSinceEpoch}',
                    title: titleC.text.trim(),
                    amount: amount,
                    date: DateTime.now(),
                    type: type,
                    category: categoryC.text.trim().isEmpty ? (type == TxType.income ? 'Pemasukan' : 'Pengeluaran') : categoryC.text.trim(),
                  ));
                  Navigator.pop(context);
                },
                child: const Text('Simpan'),
              ),
            ),
          ]),
        );
      }),
    );
  }
}
