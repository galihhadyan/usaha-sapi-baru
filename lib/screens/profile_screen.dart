import 'package:flutter/material.dart';
import '../data/app_store.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(children: [
                const CircleAvatar(radius: 42, backgroundColor: Color(0xFF1F3A2E), child: Icon(Icons.agriculture, size: 42, color: Color(0xFF5FCF9A))),
                const SizedBox(height: 10),
                Text(store.farmName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                Text('${store.ownerName} • ${store.location}', style: const TextStyle(color: Color(0xFFB0BDB6))),
              ]),
            ),
            const SizedBox(height: 20),
            _card([
              _tile(Icons.store, 'Nama usaha', store.farmName, () => _edit('Nama usaha', store.farmName, (v) => store.updateProfile(farmName: v))),
              _tile(Icons.person, 'Pemilik', store.ownerName, () => _edit('Pemilik', store.ownerName, (v) => store.updateProfile(ownerName: v))),
              _tile(Icons.location_on, 'Lokasi', store.location, () => _edit('Lokasi', store.location, (v) => store.updateProfile(location: v))),
            ]),
            const SizedBox(height: 12),
            _card([
              const ListTile(leading: Icon(Icons.info_outline, color: Color(0xFF5FCF9A)), title: Text('Tentang Aplikasi', style: TextStyle(color: Colors.white)), subtitle: Text('Usaha Sapi Baru v1.0\nAplikasi pencatatan peternakan sapi sederhana.', style: TextStyle(color: Color(0xFFB0BDB6)))),
            ]),
            const SizedBox(height: 12),
            _card([
              const ListTile(
                leading: Icon(Icons.lightbulb_outline, color: Color(0xFFF2C94C)),
                title: Text('Tips Peternakan', style: TextStyle(color: Colors.white)),
                subtitle: Text('• Catat berat sapi secara berkala\n• Pisahkan sapi sakit dari kawanan\n• Pantau saldo pakan & pengeluaran', style: TextStyle(color: Color(0xFFB0BDB6))),
              ),
            ]),
            const SizedBox(height: 12),
            _card([
              ListTile(
                leading: const Icon(Icons.logout, color: Color(0xFFE57373)),
                title: const Text('Keluar Akun', style: TextStyle(color: Color(0xFFE57373), fontWeight: FontWeight.w600)),
                subtitle: Text(
                  store.currentUser != null
                      ? '${store.currentUser} • ${store.useSupabase ? 'Cloud (Supabase)' : 'Mode Lokal'}'
                      : 'Kembali ke halaman login',
                  style: const TextStyle(color: Color(0xFFB0BDB6)),
                ),
                trailing: const Icon(Icons.chevron_right, color: Color(0xFFE57373)),
                onTap: () => _confirmLogout(store),
              ),
            ]),
          ],
        );
      },
    );
  }

  Widget _card(List<Widget> children) => Container(
        decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF333333))),
        child: Column(children: children),
      );

  Widget _tile(IconData icon, String label, String value, VoidCallback onTap) => ListTile(
        leading: Icon(icon, color: const Color(0xFF5FCF9A)),
        title: Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFFB0BDB6))),
        subtitle: Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
        trailing: const Icon(Icons.edit, size: 18, color: Color(0xFFB0BDB6)),
        onTap: onTap,
      );

  Future<void> _confirmLogout(AppStore store) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari Aplikasi?'),
        content: const Text('Anda akan kembali ke halaman login.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD32F2F)),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await store.logout();
    }
  }

  Future<void> _edit(String label, String initial, ValueChanged<String> onSave) async {
    final c = TextEditingController(text: initial);
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ubah $label'),
        content: TextField(controller: c, decoration: InputDecoration(labelText: label)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(onPressed: () { if (c.text.trim().isNotEmpty) { onSave(c.text.trim()); setState(() {}); } Navigator.pop(context); }, child: const Text('Simpan')),
        ],
      ),
    );
  }
}
