import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/cow.dart';
import 'cattle_form_screen.dart';

class CattleScreen extends StatefulWidget {
  const CattleScreen({super.key});

  @override
  State<CattleScreen> createState() => _CattleScreenState();
}

class _CattleScreenState extends State<CattleScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final list = store.cows.where((c) {
          final q = _query.toLowerCase();
          return c.name.toLowerCase().contains(q) || c.breed.toLowerCase().contains(q) || c.id.toLowerCase().contains(q);
        }).toList();
        return Scaffold(
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari sapi (nama, ras, kode)...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: const Color(0xFF1E1E1E),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF3A3A3A))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF3A3A3A))),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? const Center(child: Text('Belum ada data sapi.'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) => _cowCard(context, list[i]),
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final cow = await Navigator.push<Cow>(context, MaterialPageRoute(builder: (_) => const CattleFormScreen()));
              if (cow != null) store.addCow(cow);
            },
            icon: const Icon(Icons.add),
            label: const Text('Tambah Sapi'),
          ),
        );
      },
    );
  }

  Widget _cowCard(BuildContext context, Cow cow) {
    final color = _statusColor(cow.status);
    return InkWell(
      onTap: () => _showDetail(context, cow),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF333333))),
        child: Row(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(color: const Color(0xFF1F3A2E), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.pets, color: Color(0xFF5FCF9A), size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text('${cow.name} (${cow.id})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white))),
                  _badge(cow.status, color),
                ]),
                const SizedBox(height: 4),
                Text('${cow.breed} • ${cow.gender} • ${cow.ageMonths} bln • ${cow.weightKg.toStringAsFixed(0)} kg',
                    style: const TextStyle(color: Color(0xFFB0BDB6), fontSize: 12)),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Sehat': return const Color(0xFF2E7D5B);
      case 'Bunting': return const Color(0xFF3B82C4);
      case 'Sakit': return const Color(0xFFD14343);
      case 'Perawatan': return const Color(0xFFD97706);
      default: return const Color(0xFF6B7A72);
    }
  }

  void _showDetail(BuildContext context, Cow cow) {
    final store = AppStore.instance;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${cow.name} (${cow.id})', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            _row('Ras', cow.breed),
            _row('Jenis kelamin', cow.gender),
            _row('Umur', '${cow.ageMonths} bulan'),
            _row('Berat', '${cow.weightKg.toStringAsFixed(0)} kg'),
            _row('Status', cow.status),
            if (cow.note.isNotEmpty) _row('Catatan', cow.note),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    final updated = await Navigator.push<Cow>(context, MaterialPageRoute(builder: (_) => CattleFormScreen(existing: cow)));
                    if (updated != null) store.updateCow(updated);
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD14343)),
                  onPressed: () { store.deleteCow(cow.id); Navigator.pop(context); },
                  icon: const Icon(Icons.delete),
                  label: const Text('Hapus'),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [SizedBox(width: 110, child: Text(label, style: const TextStyle(color: Color(0xFFB0BDB6)))), Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white)))]),
      );
}
