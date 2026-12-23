import 'package:flutter/material.dart';
import '../models/cow.dart';

class CattleFormScreen extends StatefulWidget {
  const CattleFormScreen({super.key, this.existing});
  final Cow? existing;

  @override
  State<CattleFormScreen> createState() => _CattleFormScreenState();
}

class _CattleFormScreenState extends State<CattleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _id;
  late final TextEditingController _name;
  late final TextEditingController _breed;
  late final TextEditingController _age;
  late final TextEditingController _weight;
  late final TextEditingController _note;
  String _gender = 'Jantan';
  String _status = 'Sehat';

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _id = TextEditingController(text: c?.id ?? 'S${DateTime.now().millisecondsSinceEpoch % 100000}');
    _name = TextEditingController(text: c?.name ?? '');
    _breed = TextEditingController(text: c?.breed ?? '');
    _age = TextEditingController(text: c?.ageMonths.toString() ?? '');
    _weight = TextEditingController(text: c?.weightKg.toStringAsFixed(0) ?? '');
    _note = TextEditingController(text: c?.note ?? '');
    _gender = c?.gender ?? 'Jantan';
    _status = c?.status ?? 'Sehat';
  }

  @override
  void dispose() {
    _id.dispose(); _name.dispose(); _breed.dispose(); _age.dispose(); _weight.dispose(); _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Cow(
        id: _id.text.trim(),
        name: _name.text.trim(),
        breed: _breed.text.trim(),
        gender: _gender,
        ageMonths: int.parse(_age.text.trim()),
        weightKg: double.parse(_weight.text.trim()),
        status: _status,
        note: _note.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Sapi' : 'Tambah Sapi')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(_id, 'Kode sapi', icon: Icons.tag, enabled: !isEdit),
            _field(_name, 'Nama sapi', icon: Icons.pets),
            _field(_breed, 'Ras (mis. Limousin)', icon: Icons.category),
            _dropdown('Jenis kelamin', _gender, ['Jantan', 'Betina'], (v) => setState(() => _gender = v!)),
            _field(_age, 'Umur (bulan)', icon: Icons.cake, keyboard: TextInputType.number),
            _field(_weight, 'Berat (kg)', icon: Icons.monitor_weight, keyboard: TextInputType.number),
            _dropdown('Status', _status, ['Sehat', 'Bunting', 'Sakit', 'Perawatan', 'Dijual'], (v) => setState(() => _status = v!)),
            _field(_note, 'Catatan (opsional)', icon: Icons.notes, maxLines: 3, required: false),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('Simpan')),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, {IconData? icon, TextInputType? keyboard, int maxLines = 1, bool required = true, bool enabled = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: keyboard,
        maxLines: maxLines,
        enabled: enabled,
        decoration: InputDecoration(labelText: label, prefixIcon: icon == null ? null : Icon(icon), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
        validator: required ? (v) => (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null : null,
      ),
    );
  }

  Widget _dropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}
