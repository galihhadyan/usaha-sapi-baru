import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cow.dart';
import '../models/transaction.dart';
import 'supabase_config.dart';

class AuthResult {
  const AuthResult._({
    required this.ok,
    this.message,
    this.requiresEmailConfirmation = false,
  });

  const AuthResult.success({
    String? message,
    bool requiresEmailConfirmation = false,
  }) : this._(
          ok: true,
          message: message,
          requiresEmailConfirmation: requiresEmailConfirmation,
        );

  const AuthResult.error(String message) : this._(ok: false, message: message);

  final bool ok;
  final String? message;
  final bool requiresEmailConfirmation;
}

class AppStore extends ChangeNotifier {
  AppStore._();
  static final AppStore instance = AppStore._();

  SupabaseClient get _db => Supabase.instance.client;

  final List<Cow> cows = [];
  final List<Tx> txs = [];

  static const String _defaultFarmName = 'Usaha Sapi Baru';
  static const String _defaultOwnerName = 'Pak Peternak';
  static const String _defaultLocation = 'Desa Sukamaju';

  String farmName = _defaultFarmName;
  String ownerName = _defaultOwnerName;
  String location = _defaultLocation;

  bool _supabaseReady = false;
  bool _isLoggedIn = false;
  String? _currentUser;
  String? _currentUserId;
  final Map<String, String> _accounts = {'admin': '123456'};

  bool get isLoggedIn => _isLoggedIn;
  String? get currentUser => _currentUser;
  String? get currentUserId => _currentUserId;
  bool get useSupabase => _supabaseReady;

  Future<AuthResult> login(String username, String password) async {
    final key = username.trim().toLowerCase();
    if (key.isEmpty || password.isEmpty) {
      return AuthResult.error(
        useSupabase
            ? 'Email dan password wajib diisi.'
            : 'Username/email dan password wajib diisi.',
      );
    }

    if (useSupabase) {
      try {
        final res = await _db.auth.signInWithPassword(
          email: key,
          password: password,
        );
        if (res.session == null) {
          return const AuthResult.error(
            'Gagal masuk. Pastikan email sudah dikonfirmasi.',
          );
        }
        _isLoggedIn = true;
        _currentUser = res.user?.email ?? key;
        _currentUserId = res.user?.id;
        _resetProfileDefaults();
        final metaName = res.user?.userMetadata?['full_name']?.toString().trim();
        if (metaName != null && metaName.isNotEmpty) {
          ownerName = metaName;
        }
        await _loadFromSupabase();
        return const AuthResult.success();
      } on AuthException catch (e) {
        return AuthResult.error(_mapAuthError(e));
      } catch (e) {
        debugPrint('Supabase login error: $e');
        return const AuthResult.error(
          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
        );
      }
    }

    final savedPass = _accounts[key];
    if (savedPass == null || savedPass != password) {
      return const AuthResult.error('Username/email atau password salah.');
    }
    _isLoggedIn = true;
    _currentUser = key;
    _currentUserId = key;
    _loadSeed();
    notifyListeners();
    return const AuthResult.success();
  }

  Future<AuthResult> register({
    required String fullName,
    required String username,
    required String password,
  }) async {
    final name = fullName.trim();
    final key = username.trim().toLowerCase();
    if (name.isEmpty) {
      return const AuthResult.error('Nama lengkap wajib diisi.');
    }
    if (key.isEmpty) {
      return AuthResult.error(
        useSupabase ? 'Email wajib diisi.' : 'Username/email wajib diisi.',
      );
    }
    if (password.length < 6) {
      return const AuthResult.error('Password minimal 6 karakter.');
    }

    if (useSupabase) {
      try {
        final res = await _db.auth.signUp(
          email: key,
          password: password,
          data: {'full_name': name},
        );
        if (res.session != null) {
          _isLoggedIn = true;
          _currentUser = res.user?.email ?? key;
          _currentUserId = res.user?.id;
          _resetProfileDefaults();
          ownerName = name;
          await _loadFromSupabase();
          return const AuthResult.success();
        }
        return const AuthResult.success(
          requiresEmailConfirmation: true,
          message:
              'Pendaftaran berhasil! Cek kotak masuk email Anda untuk konfirmasi sebelum masuk.',
        );
      } on AuthException catch (e) {
        return AuthResult.error(_mapAuthError(e));
      } catch (e) {
        debugPrint('Supabase register error: $e');
        return const AuthResult.error(
          'Gagal mendaftar. Periksa koneksi internet Anda.',
        );
      }
    }

    if (_accounts.containsKey(key)) {
      return const AuthResult.error('Username/email sudah terdaftar.');
    }
    _accounts[key] = password;
    _isLoggedIn = true;
    _currentUser = key;
    _currentUserId = key;
    _resetProfileDefaults();
    ownerName = name;
    _loadSeed();
    notifyListeners();
    return const AuthResult.success();
  }

  Future<void> logout() async {
    if (useSupabase) {
      try {
        await _db.auth.signOut();
      } catch (e) {
        debugPrint('Supabase signOut error: $e');
      }
    }
    _isLoggedIn = false;
    _currentUser = null;
    _currentUserId = null;
    cows.clear();
    txs.clear();
    _resetProfileDefaults();
    notifyListeners();
  }

  void _resetProfileDefaults() {
    farmName = _defaultFarmName;
    ownerName = _defaultOwnerName;
    location = _defaultLocation;
  }

  String _mapAuthError(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('invalid login credentials')) {
      return 'Email atau password salah.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Cek kotak masuk atau folder spam Anda.';
    }
    if (msg.contains('user already registered') ||
        msg.contains('already been registered')) {
      return 'Email sudah terdaftar. Silakan gunakan tab Masuk.';
    }
    if (msg.contains('invalid email') ||
        msg.contains('unable to validate email')) {
      return 'Format email tidak valid.';
    }
    if (msg.contains('password should be at least')) {
      return 'Password minimal 6 karakter.';
    }
    if (msg.contains('rate limit')) {
      return 'Terlalu banyak percobaan. Tunggu beberapa saat lalu coba lagi.';
    }
    if (msg.contains('signups not allowed')) {
      return 'Pendaftaran akun baru sedang dinonaktifkan.';
    }
    return e.message;
  }

  Future<void> init() async {
    if (SupabaseConfig.isConfigured) {
      try {
        await Supabase.initialize(
          url: SupabaseConfig.url,
          publishableKey: SupabaseConfig.publishableKey,
        );
        _supabaseReady = true;
        final session = _db.auth.currentSession;
        if (session != null) {
          _isLoggedIn = true;
          _currentUser = session.user.email;
          _currentUserId = session.user.id;
          final metaName =
              session.user.userMetadata?['full_name']?.toString().trim();
          if (metaName != null && metaName.isNotEmpty) {
            ownerName = metaName;
          }
          await _loadFromSupabase();
        } else {
          notifyListeners();
        }
      } catch (e) {
        debugPrint('Supabase init error: $e');
        _supabaseReady = false;
        _loadSeed();
        notifyListeners();
      }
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

  Map<String, dynamic> _withUser(Map<String, dynamic> row) {
    final uid = _currentUserId;
    if (uid == null) return row;
    return {'user_id': uid, ...row};
  }

  void _runSync(String label, Future<dynamic> future) {
    future.catchError((Object e) {
      debugPrint('Supabase $label error: $e');
    });
  }

  Future<void> _loadFromSupabase() async {
    final uid = _currentUserId;
    if (uid == null) return;
    try {
      final profileRows = await _db
          .from('profile')
          .select()
          .eq('user_id', uid)
          .limit(1);

      if ((profileRows as List).isEmpty) {
        // Pengguna baru pertama kali masuk: buat profil & isi data contoh awal sekali saja
        await _seedToSupabase(uid);
      } else {
        final p = Map<String, dynamic>.from(profileRows.first);
        farmName = p['farm_name']?.toString() ?? farmName;
        ownerName = p['owner_name']?.toString() ?? ownerName;
        location = p['location']?.toString() ?? location;

        final cowRows = await _db
            .from('cows')
            .select()
            .eq('user_id', uid)
            .order('id');
        final txRows = await _db
            .from('transactions')
            .select()
            .eq('user_id', uid)
            .order('date', ascending: false);

        cows
          ..clear()
          ..addAll((cowRows as List).map((e) => Cow.fromMap(Map<String, dynamic>.from(e))));
        txs
          ..clear()
          ..addAll((txRows as List).map((e) => Tx.fromMap(Map<String, dynamic>.from(e))));
      }
    } catch (e) {
      debugPrint('Supabase load error: $e');
      if (cows.isEmpty && txs.isEmpty) _loadSeed();
    }
    notifyListeners();
  }

  Future<void> _seedToSupabase(String uid) async {
    _loadSeed();
    await _db.from('profile').upsert(
      {
        'user_id': uid,
        'farm_name': farmName,
        'owner_name': ownerName,
        'location': location,
      },
      onConflict: 'user_id',
    );
    await _db.from('cows').upsert(
      cows.map((c) => {'user_id': uid, ...c.toMap()}).toList(),
      onConflict: 'user_id,id',
    );
    await _db.from('transactions').upsert(
      txs.map((t) => {'user_id': uid, ...t.toMap()}).toList(),
      onConflict: 'user_id,id',
    );
  }

  void updateProfile({String? farmName, String? ownerName, String? location}) {
    if (farmName != null) this.farmName = farmName;
    if (ownerName != null) this.ownerName = ownerName;
    if (location != null) this.location = location;
    notifyListeners();
    final uid = _currentUserId;
    if (useSupabase && uid != null) {
      _runSync(
        'updateProfile',
        _db.from('profile').upsert(
          {
            'user_id': uid,
            'farm_name': this.farmName,
            'owner_name': this.ownerName,
            'location': this.location,
          },
          onConflict: 'user_id',
        ),
      );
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
    if (useSupabase && _currentUserId != null) {
      _runSync(
        'addCow',
        _db.from('cows').upsert(_withUser(cow.toMap()), onConflict: 'user_id,id'),
      );
    }
  }

  void updateCow(Cow cow) {
    final i = cows.indexWhere((c) => c.id == cow.id);
    if (i != -1) {
      cows[i] = cow;
      notifyListeners();
      if (useSupabase && _currentUserId != null) {
        _runSync(
          'updateCow',
          _db.from('cows').upsert(_withUser(cow.toMap()), onConflict: 'user_id,id'),
        );
      }
    }
  }

  void deleteCow(String id) {
    cows.removeWhere((c) => c.id == id);
    notifyListeners();
    final uid = _currentUserId;
    if (useSupabase && uid != null) {
      _runSync(
        'deleteCow',
        _db.from('cows').delete().eq('user_id', uid).eq('id', id),
      );
    }
  }

  void addTx(Tx tx) {
    txs.insert(0, tx);
    txs.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    if (useSupabase && _currentUserId != null) {
      _runSync(
        'addTx',
        _db.from('transactions').upsert(_withUser(tx.toMap()), onConflict: 'user_id,id'),
      );
    }
  }

  void deleteTx(String id) {
    txs.removeWhere((t) => t.id == id);
    notifyListeners();
    final uid = _currentUserId;
    if (useSupabase && uid != null) {
      _runSync(
        'deleteTx',
        _db.from('transactions').delete().eq('user_id', uid).eq('id', id),
      );
    }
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
