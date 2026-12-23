import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cow.dart';
import '../models/transaction.dart';
import 'supabase_config.dart';

class AppStore extends ChangeNotifier {
  AppStore._();
  static final AppStore instance = AppStore._();

  SupabaseClient get _db => Supabase.instance.client;

  final List<Cow> cows = [];
  final List<Tx> txs = [];

  String farmName = 'Usaha Sapi Baru';
  String ownerName = 'Pak Peternak';
  String location = 'Desa Sukamaju';

  bool get useSupabase => SupabaseConfig.isConfigured;

  Future<void> init() async {
    if (useSupabase) {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        anonKey: SupabaseConfig.publishableKey,
      );
      await _loadFromSupabase();
    } else {
      _loadSeed();
      notifyListeners();
    }
  }

  void _loadSeed() {
    cows
      ..clear()
      ..addAll([
        Cow(id: 'S001', name: 'Sapi 01', breed: 'Limousin', gender: 'Jantan', ageMonths: 24, weightKg: 520, status: 'Sehat', note: 'Siap jual 2 bulan lagi'),
        Cow(id: 'S002', name: 'Sapi 02', breed: 'Simental', gender: 'Betina', ageMonths: 30, weightKg: 480, status: 'Sehat'),
        Cow(id: 'S003', name: 'Sapi 03', breed: 'PO', gender: 'Jantan', ageMonths: 18, weightKg: 390, status: 'Perawatan', note: 'Nafsu makan turun'),
        Cow(id: 'S004', name: 'Sapi 04', breed: 'Brangus', gender: 'Betina', ageMonths: 36, weightKg: 510, status: 'Bunting'),
      ]);
    txs
      ..clear()
      ..addAll([
        Tx(id: 'T1', title: 'Jual sapi S005', amount: 23500000, date: DateTime(2026, 5, 10), type: TxType.income, category: 'Penjualan'),
        Tx(id: 'T2', title: 'Pakan konsentrat', amount: 1500000, date: DateTime(2026, 5, 12), type: TxType.expense, category: 'Pakan'),
        Tx(id: 'T3', title: 'Obat cacing', amount: 250000, date: DateTime(2026, 5, 14), type: TxType.expense, category: 'Kesehatan'),
        Tx(id: 'T4', title: 'Jual sapi S006', amount: 21000000, date: DateTime(2026, 5, 18), type: TxType.income, category: 'Penjualan'),
      ]);
  }

  Future<void> _loadFromSupabase() async {
    try {
      final cowRows = await _db.from('cows').select().order('id');
      final txRows = await _db.from('transactions').select().order('date', ascending: false);
      final profileRows = await _db.from('profile').select().limit(1);

      cows
        ..clear()
        ..addAll((cowRows as List).map((e) => Cow.fromMap(Map<String, dynamic>.from(e))));
      txs
        ..clear()
        ..addAll((txRows as List).map((e) => Tx.fromMap(Map<String, dynamic>.from(e))));

      if ((profileRows as List).isNotEmpty) {
        final p = Map<String, dynamic>.from(profileRows.first);
        farmName = p['farm_name']?.toString() ?? farmName;
        ownerName = p['owner_name']?.toString() ?? ownerName;
        location = p['location']?.toString() ?? location;
      }

      if (cows.isEmpty && txs.isEmpty) {
        await _seedToSupabase();
      } else if ((profileRows as List).isEmpty) {
        await _db.from('profile').upsert({
          'id': 1,
          'farm_name': farmName,
          'owner_name': ownerName,
          'location': location,
        });
      }
    } catch (e) {
      debugPrint('Supabase load error: $e');
      if (cows.isEmpty && txs.isEmpty) _loadSeed();
    }
    notifyListeners();
  }

  Future<void> _seedToSupabase() async {
    _loadSeed();
    await _db.from('cows').upsert(cows.map((c) => c.toMap()).toList());
    await _db.from('transactions').upsert(txs.map((t) => t.toMap()).toList());
    await _db.from('profile').upsert({
      'id': 1,
      'farm_name': farmName,
      'owner_name': ownerName,
      'location': location,
    });
  }

  void updateProfile({String? farmName, String? ownerName, String? location}) {
    if (farmName != null) this.farmName = farmName;
    if (ownerName != null) this.ownerName = ownerName;
    if (location != null) this.location = location;
    notifyListeners();
    if (useSupabase) {
      _db.from('profile').upsert({
        'id': 1,
        'farm_name': this.farmName,
        'owner_name': this.ownerName,
        'location': this.location,
      });
    }
  }

  int get totalCows => cows.length;
  int get healthyCows => cows.where((c) => c.status == 'Sehat' || c.status == 'Bunting').length;
  int get sickCows => cows.where((c) => c.status == 'Sakit' || c.status == 'Perawatan').length;
  int get totalIncome => txs.where((t) => t.type == TxType.income).fold(0, (s, t) => s + t.amount);
  int get totalExpense => txs.where((t) => t.type == TxType.expense).fold(0, (s, t) => s + t.amount);
  int get balance => totalIncome - totalExpense;

  void addCow(Cow cow) {
    cows.insert(0, cow);
    notifyListeners();
    if (useSupabase) _db.from('cows').upsert(cow.toMap());
  }

  void updateCow(Cow cow) {
    final i = cows.indexWhere((c) => c.id == cow.id);
    if (i != -1) {
      cows[i] = cow;
      notifyListeners();
      if (useSupabase) _db.from('cows').upsert(cow.toMap());
    }
  }

  void deleteCow(String id) {
    cows.removeWhere((c) => c.id == id);
    notifyListeners();
    if (useSupabase) _db.from('cows').delete().eq('id', id);
  }

  void addTx(Tx tx) {
    txs.insert(0, tx);
    txs.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    if (useSupabase) _db.from('transactions').upsert(tx.toMap());
  }

  void deleteTx(String id) {
    txs.removeWhere((t) => t.id == id);
    notifyListeners();
    if (useSupabase) _db.from('transactions').delete().eq('id', id);
  }
}

String formatRupiah(int value) {
  final s = value.abs().toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final pos = s.length - i;
    buf.write(s[i]);
    if (pos > 1 && pos % 3 == 1) buf.write('.');
  }
  return '${value < 0 ? '-' : ''}Rp $buf';
}
