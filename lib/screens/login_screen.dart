import 'package:flutter/material.dart';

import '../data/laundry_store.dart';
import '../models/user_role.dart';
import 'dashboard_screen.dart';
import 'kasir_dashboard_screen.dart';
import 'pelanggan_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identityController = TextEditingController();
  final _passwordController = TextEditingController();

  UserRole _selectedRole = UserRole.admin;
  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _identityController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  IconData get _roleIcon {
    switch (_selectedRole) {
      case UserRole.admin:
        return Icons.admin_panel_settings_outlined;
      case UserRole.kasir:
        return Icons.point_of_sale_rounded;
      case UserRole.pelanggan:
        return Icons.person_outline_rounded;
    }
  }

  String get _footerNote {
    if (_selectedRole == UserRole.pelanggan) {
      return 'Gunakan nomor WhatsApp yang terdaftar saat transaksi di kasir untuk memantau status cucian.';
    }
    return 'Akun Admin & Kasir dikelola melalui menu Manajemen Karyawan oleh Pemilik Laundry.';
  }

  void _fillDemoCredentials() {
    setState(() {
      _identityController.text = _selectedRole.demoIdentifier;
      _passwordController.text = _selectedRole.demoPassword;
    });
  }

  void _handleLogin() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final identity = _identityController.text.trim();
    final resolvedName = _selectedRole.resolveDisplayName(identity);

    if (_selectedRole == UserRole.kasir) {
      final matchedCashier = LaundryStore.instance.cashiers.where(
        (c) =>
            c.username.toLowerCase() == identity.toLowerCase() ||
            c.name.toLowerCase() == identity.toLowerCase() ||
            identity.toLowerCase().startsWith(c.username.toLowerCase()),
      );

      if (matchedCashier.isNotEmpty && !matchedCashier.first.isActive) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Akun kasir ini sedang nonaktif. Hubungi Admin untuk mengaktifkan.',
            ),
            backgroundColor: Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      final cashierName = matchedCashier.isNotEmpty
          ? matchedCashier.first.name
          : resolvedName;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => KasirDashboardScreen(cashierName: cashierName),
        ),
      );
      return;
    }

    if (_selectedRole == UserRole.pelanggan) {
      final normalizedInput = identity
          .replaceAll(RegExp(r'[\s\-]'), '')
          .toLowerCase();
      final matchedOrder = LaundryStore.instance.orders.where((o) {
        final orderPhone = o.customerPhone
            .replaceAll(RegExp(r'[\s\-]'), '')
            .toLowerCase();
        final orderName = o.customerName.trim().toLowerCase();
        return (orderPhone.isNotEmpty && orderPhone == normalizedInput) ||
            orderName == identity.toLowerCase();
      });

      final customerName = matchedOrder.isNotEmpty
          ? matchedOrder.first.customerName
          : resolvedName;
      final customerPhone =
          matchedOrder.isNotEmpty &&
              matchedOrder.first.customerPhone.trim().isNotEmpty
          ? matchedOrder.first.customerPhone
          : (RegExp(r'^[0-9+\-\s]+$').hasMatch(identity)
                ? identity
                : '0812-3456-7890');

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PelangganDashboardScreen(
            customerName: customerName,
            customerPhone: customerPhone,
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            DashboardScreen(role: _selectedRole, displayName: resolvedName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 768;

          if (isDesktop) {
            return Row(
              children: [
                Expanded(flex: 5, child: _buildBrandingPanel(isDesktop: true)),
                Expanded(
                  flex: 5,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 28,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: _buildLoginForm(),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildBrandingPanel(isDesktop: false),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  child: _buildLoginForm(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBrandingPanel({required bool isDesktop}) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -55,
            left: -45,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            bottom: -65,
            right: -35,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 48 : 24,
              vertical: isDesktop ? 48 : 30,
            ),
            child: Column(
              mainAxisAlignment: isDesktop
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.local_laundry_service_rounded,
                        color: Color(0xFF2563EB),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'LaundryKu',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Bersih, Rapi, Tepat Waktu',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: isDesktop ? 36 : 20),
                Text(
                  'Kelola Usaha Laundry Lebih Mudah, Cepat & Terstruktur',
                  style: TextStyle(
                    fontSize: isDesktop ? 28 : 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Platform manajemen operasional terpadu untuk pemilik usaha, kasir, dan pelanggan dalam satu ekosistem digital.',
                  style: TextStyle(
                    fontSize: isDesktop ? 14 : 13,
                    color: Colors.white.withValues(alpha: 0.88),
                    height: 1.5,
                  ),
                ),
                if (isDesktop) ...[
                  const SizedBox(height: 32),
                  _buildFeatureItem(
                    icon: Icons.track_changes_rounded,
                    title: 'Pantau Status Real-Time',
                    subtitle: 'Lacak progres cucian dari diterima, dicuci, disetrika hingga siap diambil.',
                  ),
                  const SizedBox(height: 18),
                  _buildFeatureItem(
                    icon: Icons.receipt_long_rounded,
                    title: 'Nota Digital Otomatis',
                    subtitle: 'Hitung biaya otomatis dan bagikan struk transaksi langsung ke pelanggan.',
                  ),
                  const SizedBox(height: 18),
                  _buildFeatureItem(
                    icon: Icons.bar_chart_rounded,
                    title: 'Laporan Keuangan Akurat',
                    subtitle: 'Rekap pemasukan harian, pengeluaran operasional, dan laba bersih secara instan.',
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.white.withValues(alpha: 0.82),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selamat Datang',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Silakan pilih peran dan masuk ke akun Anda',
            style: TextStyle(fontSize: 13.5, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: UserRole.values.map((role) {
                final isSelected = _selectedRole == role;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedRole = role;
                        _identityController.clear();
                        _passwordController.clear();
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF2563EB)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        role.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDBEAFE)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(_roleIcon, size: 18, color: const Color(0xFF2563EB)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _selectedRole.accessDescription,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1E40AF),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _fillDemoCredentials,
            icon: const Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: Color(0xFFD97706),
            ),
            label: Text(
              'Isi Akun Demo ${_selectedRole.label}',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2563EB),
              ),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFF8FAFC),
              side: const BorderSide(color: Color(0xFFBFDBFE)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Email / No. HP / Username',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _identityController,
            decoration: InputDecoration(
              hintText: _selectedRole.inputPlaceholder,
              prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Email, No. HP, atau username wajib diisi';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          const Text(
            'Kata Sandi',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              hintText: 'Masukkan kata sandi',
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Kata sandi wajib diisi';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _rememberMe,
                      activeColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      onChanged: (val) {
                        setState(() => _rememberMe = val ?? true);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Ingat Saya',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Gunakan tombol "Isi Akun Demo" di atas atau hubungi Admin LaundryKu.',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: const Text(
                  'Lupa Kata Sandi?',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _handleLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Masuk sebagai ${_selectedRole.label}',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 17,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _footerNote,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF64748B),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
