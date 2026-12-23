import 'package:flutter/material.dart';
import '../data/app_store.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.bgImageUrl});

  final String bgImageUrl;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final _loginUserCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();

  final _regNameCtrl = TextEditingController();
  final _regUserCtrl = TextEditingController();
  final _regPassCtrl = TextEditingController();
  final _regConfirmCtrl = TextEditingController();

  bool _hideLoginPass = true;
  bool _hideRegPass = true;
  bool _hideRegConfirm = true;
  bool _isLoading = false;
  String? _error;
  String? _success;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginUserCtrl.dispose();
    _loginPassCtrl.dispose();
    _regNameCtrl.dispose();
    _regUserCtrl.dispose();
    _regPassCtrl.dispose();
    _regConfirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _error = null;
      _success = null;
    });
    final res = await AppStore.instance.login(_loginUserCtrl.text, _loginPassCtrl.text);
    if (!mounted) return;
    if (!res.ok) {
      setState(() {
        _error = res.message;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _fillDemo() {
    setState(() {
      _loginUserCtrl.text = 'admin';
      _loginPassCtrl.text = '123456';
      _error = null;
      _success = null;
    });
  }

  Future<void> _handleRegister() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    if (_regPassCtrl.text != _regConfirmCtrl.text) {
      setState(() {
        _error = 'Konfirmasi password tidak cocok.';
        _success = null;
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
      _success = null;
    });
    final email = _regUserCtrl.text.trim();
    final res = await AppStore.instance.register(
      fullName: _regNameCtrl.text,
      username: email,
      password: _regPassCtrl.text,
    );
    if (!mounted) return;
    if (!res.ok) {
      setState(() {
        _error = res.message;
        _isLoading = false;
      });
    } else if (res.requiresEmailConfirmation) {
      _loginUserCtrl.text = email;
      _regPassCtrl.clear();
      _regConfirmCtrl.clear();
      _tabController.animateTo(0);
      setState(() {
        _success = res.message;
        _error = null;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.instance;
    final isLoginTab = _tabController.index == 0;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            widget.bgImageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(color: const Color(0xFF121212)),
          ),
          Container(color: Colors.black.withValues(alpha: 0.78)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: Color(0xFF1F3A2E),
                        child: Icon(Icons.agriculture, size: 40, color: Color(0xFF5FCF9A)),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        store.farmName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Masuk untuk mengelola data sapi & keuangan usaha',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFFB0BDB6), fontSize: 13),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xEB1A1A1A),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFF333333)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF121212),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: TabBar(
                                controller: _tabController,
                                onTap: (_) {
                                  if (_isLoading) return;
                                  setState(() {
                                    _error = null;
                                    _success = null;
                                  });
                                },
                                indicatorSize: TabBarIndicatorSize.tab,
                                dividerColor: Colors.transparent,
                                indicator: BoxDecoration(
                                  color: const Color(0xFF2E7D5B),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                labelColor: Colors.white,
                                unselectedLabelColor: const Color(0xFFB0BDB6),
                                labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                                tabs: const [
                                  Tab(text: 'Masuk'),
                                  Tab(text: 'Daftar'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            if (_error != null) ...[
                              _banner(
                                icon: Icons.error_outline,
                                text: _error!,
                                bgColor: const Color(0xFF3A1F1F),
                                borderColor: const Color(0xFFE57373),
                                iconColor: const Color(0xFFE57373),
                                textColor: const Color(0xFFFFB4B4),
                              ),
                              const SizedBox(height: 14),
                            ],
                            if (_success != null) ...[
                              _banner(
                                icon: Icons.check_circle_outline,
                                text: _success!,
                                bgColor: const Color(0xFF1F3A2E),
                                borderColor: const Color(0xFF5FCF9A),
                                iconColor: const Color(0xFF5FCF9A),
                                textColor: const Color(0xFFD5F5E3),
                              ),
                              const SizedBox(height: 14),
                            ],
                            isLoginTab
                                ? _buildLoginForm(store.useSupabase)
                                : _buildRegisterForm(store.useSupabase),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _banner({
    required IconData icon,
    required String text,
    required Color bgColor,
    required Color borderColor,
    required Color iconColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: textColor, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _submitButton(String label, VoidCallback onPressed) {
    return FilledButton(
      onPressed: _isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF2E7D5B),
        disabledBackgroundColor: const Color(0xFF2E7D5B).withValues(alpha: 0.6),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: _isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
    );
  }

  Widget _buildLoginForm(bool useSupabase) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _loginUserCtrl,
          enabled: !_isLoading,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: useSupabase ? 'Email' : 'Username / Email',
            prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF5FCF9A)),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _loginPassCtrl,
          enabled: !_isLoading,
          obscureText: _hideLoginPass,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _handleLogin(),
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF5FCF9A)),
            suffixIcon: IconButton(
              icon: Icon(_hideLoginPass ? Icons.visibility_off : Icons.visibility, color: const Color(0xFFB0BDB6)),
              onPressed: () => setState(() => _hideLoginPass = !_hideLoginPass),
            ),
          ),
        ),
        const SizedBox(height: 18),
        _submitButton('Masuk', _handleLogin),
        if (!useSupabase) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1F3A2E).withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF2E7D5B).withValues(alpha: 0.6)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Color(0xFF5FCF9A), size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Demo: admin / 123456',
                    style: TextStyle(color: Color(0xFFD5E5DC), fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: _isLoading ? null : _fillDemo,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF5FCF9A),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Isi Demo', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRegisterForm(bool useSupabase) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _regNameCtrl,
          enabled: !_isLoading,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Nama Lengkap',
            prefixIcon: Icon(Icons.badge_outlined, color: Color(0xFF5FCF9A)),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _regUserCtrl,
          enabled: !_isLoading,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: useSupabase ? 'Email' : 'Username / Email',
            prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF5FCF9A)),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _regPassCtrl,
          enabled: !_isLoading,
          obscureText: _hideRegPass,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: 'Password (min. 6 karakter)',
            prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF5FCF9A)),
            suffixIcon: IconButton(
              icon: Icon(_hideRegPass ? Icons.visibility_off : Icons.visibility, color: const Color(0xFFB0BDB6)),
              onPressed: () => setState(() => _hideRegPass = !_hideRegPass),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _regConfirmCtrl,
          enabled: !_isLoading,
          obscureText: _hideRegConfirm,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _handleRegister(),
          decoration: InputDecoration(
            labelText: 'Konfirmasi Password',
            prefixIcon: const Icon(Icons.lock_reset, color: Color(0xFF5FCF9A)),
            suffixIcon: IconButton(
              icon: Icon(_hideRegConfirm ? Icons.visibility_off : Icons.visibility, color: const Color(0xFFB0BDB6)),
              onPressed: () => setState(() => _hideRegConfirm = !_hideRegConfirm),
            ),
          ),
        ),
        const SizedBox(height: 18),
        _submitButton('Daftar & Masuk', _handleRegister),
      ],
    );
  }
}
