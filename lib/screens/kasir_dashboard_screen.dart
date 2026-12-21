import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'login_screen.dart';

class KasirDashboardScreen extends StatefulWidget {
  final String cashierName;
  final VoidCallback? onLogout; // Opsional: dihubungkan ke auth/router utama

  const KasirDashboardScreen({
    super.key,
    this.cashierName = 'Kasir LaundryKu',
    this.onLogout,
  });

  @override
  State<KasirDashboardScreen> createState() => _KasirDashboardScreenState();
}

class _KasirDashboardScreenState extends State<KasirDashboardScreen> {
  final _KasirLocalStore _store = _KasirLocalStore.instance;

  int _selectedNavIndex = 0;

  // --- State Menu 1: Kasir (Input Order / POS) ---
  _CustomerItem? _selectedCustomer;
  String _customerSearchQuery = '';
  _LaundryServicePackage? _selectedService;
  double _quantity = 3.0;
  late final TextEditingController _qtyController;
  String _selectedParfum = 'Sakura';
  final TextEditingController _notesController = TextEditingController();

  bool _isPaidNow = true;
  String _paymentMethod = 'Tunai';
  final TextEditingController _cashReceivedController = TextEditingController();

  // --- State Menu 2: Antrean Cucian ---
  String _queueSearchQuery = '';
  String _queueStatusFilter = 'Semua';

  // --- State Menu 3: Data Pelanggan ---
  String _customerListSearchQuery = '';

  static const List<String> _parfumOptions = [
    'Sakura',
    'Lavender',
    'Ocean Fresh',
  ];

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController(text: '3.0');
    if (_store.customers.isNotEmpty) {
      _selectedCustomer = _store.customers.first;
    }
    if (_store.services.isNotEmpty) {
      _selectedService = _store.services.first;
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _notesController.dispose();
    _cashReceivedController.dispose();
    super.dispose();
  }

  int get _currentTotalBill {
    final service = _selectedService;
    if (service == null) return 0;
    return (_quantity * service.price).round();
  }

  int get _cashReceivedAmount {
    final cleaned = _cashReceivedController.text.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    return int.tryParse(cleaned) ?? 0;
  }

  int get _changeAmount => _cashReceivedAmount - _currentTotalBill;

  void _updateQuantity(double newQty) {
    final clamped = newQty < 0.5
        ? 0.5
        : double.parse(newQty.toStringAsFixed(1));
    setState(() {
      _quantity = clamped;
      _qtyController.text = clamped % 1 == 0
          ? clamped.toStringAsFixed(1)
          : clamped.toString();
    });
  }

  void _selectService(_LaundryServicePackage service) {
    setState(() {
      _selectedService = service;
      if (service.unit == 'pcs' && _quantity > 10) {
        _quantity = 1.0;
        _qtyController.text = '1.0';
      }
    });
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Keluar dari Panel Kasir?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Sesi kasir saat ini akan ditutup. Pastikan transaksi shift sudah diperiksa.',
          style: TextStyle(fontSize: 13, color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // Tutup dialog dulu

              if (widget.onLogout != null) {
                widget.onLogout!();
                return;
              }

              // Fallback jika onLogout tidak diisi: bersihkan seluruh stack & ke LoginScreen
              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  String _getPageTitle() {
    switch (_selectedNavIndex) {
      case 0:
        return 'Kasir (Input Order)';
      case 1:
        return 'Antrean Cucian';
      case 2:
        return 'Data Pelanggan';
      case 3:
        return 'Rekap Shift Kasir';
      default:
        return 'Panel Kasir';
    }
  }

  InputDecoration _fieldDecoration({
    String? labelText,
    String? hintText,
    IconData? prefixIcon,
    String? suffixText,
    TextStyle? suffixStyle,
    EdgeInsetsGeometry? contentPadding,
    bool isDense = false,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      isDense: isDense,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 20, color: const Color(0xFF64748B))
          : null,
      suffixText: suffixText,
      suffixStyle: suffixStyle,
      contentPadding:
          contentPadding ??
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        if (_store.services.isNotEmpty &&
            (_selectedService == null ||
                !_store.services.any((s) => s.id == _selectedService!.id))) {
          _selectedService = _store.services.first;
        } else if (_selectedService != null) {
          final updated = _store.services.firstWhere(
            (s) => s.id == _selectedService!.id,
            orElse: () => _selectedService!,
          );
          _selectedService = updated;
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 768;

            if (isDesktop) {
              return Scaffold(
                backgroundColor: const Color(0xFFF8FAFC),
                body: Row(
                  children: [
                    _buildDesktopSidebar(),
                    Expanded(
                      child: Column(
                        children: [
                          _buildDesktopTopBar(),
                          Expanded(
                            child: _buildActivePageContent(isDesktop: true),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return Scaffold(
              backgroundColor: const Color(0xFFF8FAFC),
              appBar: _buildMobileAppBar(),
              body: _buildActivePageContent(isDesktop: false),
              bottomNavigationBar: _buildMobileBottomNav(),
            );
          },
        );
      },
    );
  }

  // ===========================================================================
  // STRUKTUR NAVIGASI DESKTOP (>= 768px) & MOBILE (< 768px)
  // ===========================================================================

  Widget _buildDesktopSidebar() {
    final activeQueueCount = _store.orders
        .where((o) => !(o.status == _OrderStatus.selesai && o.isPickedUp))
        .length;

    return Container(
      width: 250,
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        border: Border(right: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_laundry_service_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LaundryKu',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        'Panel Kasir',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 14),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _buildSidebarItem(
                  index: 0,
                  icon: Icons.point_of_sale_rounded,
                  label: 'Kasir (Input Order)',
                ),
                _buildSidebarItem(
                  index: 1,
                  icon: Icons.local_laundry_service_rounded,
                  label: 'Antrean Cucian',
                  badgeCount: activeQueueCount,
                ),
                _buildSidebarItem(
                  index: 2,
                  icon: Icons.people_alt_rounded,
                  label: 'Data Pelanggan',
                ),
                _buildSidebarItem(
                  index: 3,
                  icon: Icons.receipt_long_rounded,
                  label: 'Rekap Shift',
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _handleLogout,
                icon: const Icon(
                  Icons.logout_rounded,
                  size: 18,
                  color: Color(0xFFDC2626),
                ),
                label: const Text(
                  'Keluar Akun',
                  style: TextStyle(
                    color: Color(0xFFDC2626),
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: const BorderSide(color: Color(0xFFFECACA)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem({
    required int index,
    required IconData icon,
    required String label,
    int? badgeCount,
  }) {
    final isSelected = _selectedNavIndex == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: isSelected ? const Color(0xFFEFF6FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _selectedNavIndex = index),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isSelected
                      ? const Color(0xFF2563EB)
                      : const Color(0xFF64748B),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF2563EB)
                          : const Color(0xFF334155),
                    ),
                  ),
                ),
                if (badgeCount != null && badgeCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF2563EB)
                          : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF475569),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopTopBar() {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _getPageTitle(),
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user_rounded,
                  size: 16,
                  color: Color(0xFF2563EB),
                ),
                const SizedBox(width: 6),
                Text(
                  'Halo, ${widget.cashierName}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1D4ED8),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Kasir',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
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

  PreferredSizeWidget _buildMobileAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF2563EB),
      foregroundColor: Colors.white,
      elevation: 0,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0x2EFFFFFF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.local_laundry_service_rounded,
              size: 18,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'LaundryKu • Panel Kasir',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  _getPageTitle(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xE0FFFFFF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x33FFFFFF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Kasir',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Keluar Akun',
          onPressed: _handleLogout,
          icon: const Icon(Icons.logout_rounded, size: 20),
        ),
      ],
    );
  }

  Widget _buildMobileBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: NavigationBar(
        height: 66,
        selectedIndex: _selectedNavIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDBEAFE),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (idx) => setState(() => _selectedNavIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.point_of_sale_outlined, size: 21),
            selectedIcon: Icon(
              Icons.point_of_sale_rounded,
              color: Color(0xFF2563EB),
              size: 21,
            ),
            label: 'Kasir',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_laundry_service_outlined, size: 21),
            selectedIcon: Icon(
              Icons.local_laundry_service_rounded,
              color: Color(0xFF2563EB),
              size: 21,
            ),
            label: 'Antrean',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded, size: 21),
            selectedIcon: Icon(
              Icons.people_alt_rounded,
              color: Color(0xFF2563EB),
              size: 21,
            ),
            label: 'Pelanggan',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined, size: 21),
            selectedIcon: Icon(
              Icons.receipt_long_rounded,
              color: Color(0xFF2563EB),
              size: 21,
            ),
            label: 'Rekap Shift',
          ),
        ],
      ),
    );
  }

  Widget _buildActivePageContent({required bool isDesktop}) {
    switch (_selectedNavIndex) {
      case 0:
        return _buildPosOrderView(isDesktop: isDesktop);
      case 1:
        return _buildQueueView(isDesktop: isDesktop);
      case 2:
        return _buildCustomerView(isDesktop: isDesktop);
      case 3:
        return _buildShiftRecapView(isDesktop: isDesktop);
      default:
        return _buildPosOrderView(isDesktop: isDesktop);
    }
  }

  // ===========================================================================
  // MENU 1: KASIR (INPUT ORDER) — TATA LETAK POS MODERN
  // ===========================================================================

  Widget _buildPosOrderView({required bool isDesktop}) {
    if (isDesktop) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(right: 12, bottom: 24),
                child: Column(
                  children: [
                    _buildCustomerSelectionCard(),
                    const SizedBox(height: 18),
                    _buildServiceAndWeightCard(isDesktop: true),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 4,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: _buildReceiptPreviewAndPaymentCard(),
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCustomerSelectionCard(),
          const SizedBox(height: 14),
          _buildServiceAndWeightCard(isDesktop: false),
          const SizedBox(height: 14),
          _buildReceiptPreviewAndPaymentCard(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildCustomerSelectionCard() {
    final filteredCustomers = _store.customers.where((c) {
      if (_customerSearchQuery.trim().isEmpty) return true;
      final q = _customerSearchQuery.toLowerCase();
      return c.name.toLowerCase().contains(q) || c.whatsapp.contains(q);
    }).toList();

    return _buildWhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.person_search_rounded,
                  color: Color(0xFF2563EB),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1. Data Pelanggan',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'Pilih pelanggan terdaftar atau daftarkan pelanggan baru',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _showAddCustomerModal(selectAfterSave: true),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                label: const Text('+ Pelanggan Baru'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF6FF),
                  foregroundColor: const Color(0xFF2563EB),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: Color(0xFFBFDBFE)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: (val) => setState(() => _customerSearchQuery = val),
            decoration: _fieldDecoration(
              hintText: 'Cari nama pelanggan atau nomor WhatsApp...',
              prefixIcon: Icons.search_rounded,
              isDense: true,
            ),
          ),
          const SizedBox(height: 12),
          if (filteredCustomers.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Text(
                'Pelanggan tidak ditemukan. Klik "+ Pelanggan Baru" untuk mendaftarkan.',
                style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: filteredCustomers.map((customer) {
                  final isSelected = _selectedCustomer?.id == customer.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() => _selectedCustomer = customer);
                      },
                      avatar: CircleAvatar(
                        backgroundColor: isSelected
                            ? Colors.white
                            : const Color(0xFFDBEAFE),
                        child: Text(
                          customer.name.isNotEmpty
                              ? customer.name[0].toUpperCase()
                              : 'P',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                      ),
                      label: Text(
                        customer.name,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF334155),
                        ),
                      ),
                      selectedColor: const Color(0xFF2563EB),
                      backgroundColor: const Color(0xFFF8FAFC),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFF2563EB)
                            : const Color(0xFFE2E8F0),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          if (_selectedCustomer != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF059669),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_selectedCustomer!.name} • ${_selectedCustomer!.whatsapp}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          _selectedCustomer!.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildServiceAndWeightCard({required bool isDesktop}) {
    final services = _store.services;
    final currentUnit = _selectedService?.unit ?? 'kg';
    final step = currentUnit == 'pcs' ? 1.0 : 0.5;

    return _buildWhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.local_laundry_service_rounded,
                  color: Color(0xFF2563EB),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '2. Pilih Layanan, Berat & Parfum',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'Pilih paket layanan cucian sesuai kebutuhan pelanggan',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, boxConstraints) {
              final crossAxisCount = boxConstraints.maxWidth >= 520 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: services.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: isDesktop ? 1.65 : 1.5,
                ),
                itemBuilder: (context, index) {
                  final srv = services[index];
                  final isSelected = _selectedService?.id == srv.id;

                  return InkWell(
                    onTap: () => _selectService(srv),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFEFF6FF)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF2563EB)
                              : const Color(0xFFE2E8F0),
                          width: isSelected ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  srv.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? const Color(0xFF1D4ED8)
                                        : const Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 18,
                                  color: Color(0xFF2563EB),
                                ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_formatRupiah(srv.price)}/${srv.unit}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF2563EB),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Est. ${srv.durationEstimate}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 18),
          const Text(
            'Berat / Jumlah Cucian',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildStepperButton(
                icon: Icons.remove_rounded,
                onTap: () => _updateQuantity(_quantity - step),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 110,
                child: TextField(
                  controller: _qtyController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: _fieldDecoration(
                    suffixText: currentUnit,
                    suffixStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (val) {
                    final parsed = double.tryParse(val.replaceAll(',', '.'));
                    if (parsed != null && parsed > 0) {
                      setState(() => _quantity = parsed);
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              _buildStepperButton(
                icon: Icons.add_rounded,
                onTap: () => _updateQuantity(_quantity + step),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children:
                        (currentUnit == 'pcs'
                                ? [1.0, 2.0, 3.0]
                                : [1.5, 2.5, 3.0, 5.0])
                            .map((preset) {
                              final label = preset % 1 == 0
                                  ? '${preset.toInt()} $currentUnit'
                                  : '$preset $currentUnit';
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ActionChip(
                                  label: Text(
                                    label,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  backgroundColor: const Color(0xFFF1F5F9),
                                  side: BorderSide.none,
                                  onPressed: () => _updateQuantity(preset),
                                ),
                              );
                            })
                            .toList(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Pilihan Parfum Laundry',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _parfumOptions.map((parfum) {
              final isSelected = _selectedParfum == parfum;
              return ChoiceChip(
                selected: isSelected,
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.spa_rounded,
                      size: 15,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF2563EB),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      parfum,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
                selectedColor: const Color(0xFF2563EB),
                backgroundColor: const Color(0xFFF8FAFC),
                side: BorderSide(
                  color: isSelected
                      ? const Color(0xFF2563EB)
                      : const Color(0xFFE2E8F0),
                ),
                onSelected: (_) => setState(() => _selectedParfum = parfum),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            decoration: _fieldDecoration(
              labelText: 'Catatan Kasir (Opsional)',
              hintText: 'Contoh: Pisahkan pakaian putih, noda di kerah kemeja',
              prefixIcon: Icons.edit_note_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepperButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Icon(icon, color: const Color(0xFF2563EB), size: 22),
      ),
    );
  }

  Widget _buildReceiptPreviewAndPaymentCard() {
    final service = _selectedService;
    final nextCode = _store.nextOrderCode;
    final qtyDisplay = _quantity % 1 == 0
        ? _quantity.toInt().toString()
        : _quantity.toStringAsFixed(1);

    return _buildWhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ringkasan Nota',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Text(
                  nextCode,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                _buildReceiptSummaryRow(
                  'Pelanggan',
                  _selectedCustomer?.name ?? 'Belum dipilih',
                  isBoldValue: true,
                ),
                const SizedBox(height: 8),
                _buildReceiptSummaryRow(
                  'Layanan',
                  service != null
                      ? '${service.name} ($qtyDisplay ${service.unit})'
                      : '-',
                ),
                const SizedBox(height: 8),
                _buildReceiptSummaryRow(
                  'Harga Satuan',
                  service != null
                      ? '${_formatRupiah(service.price)} / ${service.unit}'
                      : '-',
                ),
                const SizedBox(height: 8),
                _buildReceiptSummaryRow('Parfum', _selectedParfum),
                const SizedBox(height: 8),
                _buildReceiptSummaryRow(
                  'Estimasi Selesai',
                  service?.durationEstimate ?? '-',
                  valueColor: const Color(0xFF0284C7),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Tagihan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF334155),
                      ),
                    ),
                    Text(
                      _formatRupiah(_currentTotalBill),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Status Pembayaran',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildPaymentStatusOption(
                  title: 'Bayar Sekarang',
                  subtitle: 'Lunas',
                  isSelected: _isPaidNow,
                  activeColor: const Color(0xFF059669),
                  onTap: () => setState(() => _isPaidNow = true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildPaymentStatusOption(
                  title: 'Bayar Nanti',
                  subtitle: 'Saat Diambil',
                  isSelected: !_isPaidNow,
                  activeColor: const Color(0xFFD97706),
                  onTap: () => setState(() => _isPaidNow = false),
                ),
              ),
            ],
          ),
          if (_isPaidNow) ...[
            const SizedBox(height: 14),
            const Text(
              'Metode Pembayaran',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Tunai', 'QRIS', 'Transfer Bank'].map((method) {
                final selected = _paymentMethod == method;
                return ChoiceChip(
                  selected: selected,
                  label: Text(
                    method,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : const Color(0xFF334155),
                    ),
                  ),
                  selectedColor: const Color(0xFF2563EB),
                  backgroundColor: const Color(0xFFF8FAFC),
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFF2563EB)
                        : const Color(0xFFE2E8F0),
                  ),
                  onSelected: (_) => setState(() => _paymentMethod = method),
                );
              }).toList(),
            ),
            if (_paymentMethod == 'Tunai') ...[
              const SizedBox(height: 12),
              TextField(
                controller: _cashReceivedController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: _fieldDecoration(
                  labelText: 'Uang Tunai Diterima (Rp)',
                  hintText: 'Contoh: 50000',
                  prefixIcon: Icons.payments_outlined,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildQuickCashChip('Uang Pas', _currentTotalBill),
                    const SizedBox(width: 6),
                    _buildQuickCashChip('Rp 50.000', 50000),
                    const SizedBox(width: 6),
                    _buildQuickCashChip('Rp 100.000', 100000),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _cashReceivedAmount == 0
                      ? const Color(0xFFF8FAFC)
                      : (_changeAmount >= 0
                            ? const Color(0xFFD1FAE5)
                            : const Color(0xFFFEE2E2)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _cashReceivedAmount > 0 && _changeAmount < 0
                          ? 'Uang Kurang'
                          : 'Kembalian Tunai',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _cashReceivedAmount == 0
                            ? const Color(0xFF64748B)
                            : (_changeAmount >= 0
                                  ? const Color(0xFF065F46)
                                  : const Color(0xFF991B1B)),
                      ),
                    ),
                    Text(
                      _formatRupiah(_changeAmount.abs()),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _cashReceivedAmount == 0
                            ? const Color(0xFF0F172A)
                            : (_changeAmount >= 0
                                  ? const Color(0xFF059669)
                                  : const Color(0xFFDC2626)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _submitOrderAndOpenReceipt,
              icon: const Icon(Icons.receipt_long_rounded, size: 20),
              label: const Text(
                'Simpan Pesanan & Buat Nota',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickCashChip(String label, int amount) {
    return ActionChip(
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFF2563EB),
        ),
      ),
      backgroundColor: const Color(0xFFEFF6FF),
      side: const BorderSide(color: Color(0xFFBFDBFE)),
      onPressed: () {
        setState(() {
          _cashReceivedController.text = amount.toString();
        });
      },
    );
  }

  Widget _buildPaymentStatusOption({
    required String title,
    required String subtitle,
    required bool isSelected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withAlpha(26)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFE2E8F0),
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isSelected ? activeColor : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? activeColor : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptSummaryRow(
    String label,
    String value, {
    bool isBoldValue = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isBoldValue ? FontWeight.w700 : FontWeight.w600,
              color: valueColor ?? const Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );
  }

  void _submitOrderAndOpenReceipt() {
    if (_selectedCustomer == null) {
      _showSnackBar('Pilih pelanggan terlebih dahulu.', isError: true);
      return;
    }
    if (_selectedService == null) {
      _showSnackBar('Pilih layanan laundry terlebih dahulu.', isError: true);
      return;
    }
    if (_isPaidNow &&
        _paymentMethod == 'Tunai' &&
        _cashReceivedAmount > 0 &&
        _cashReceivedAmount < _currentTotalBill) {
      _showSnackBar(
        'Nominal uang tunai kurang dari total tagihan.',
        isError: true,
      );
      return;
    }

    final paidCash = _paymentMethod == 'Tunai'
        ? (_cashReceivedAmount > 0 ? _cashReceivedAmount : _currentTotalBill)
        : _currentTotalBill;
    final changeCash = (_isPaidNow && _paymentMethod == 'Tunai')
        ? (paidCash - _currentTotalBill)
        : 0;

    final createdOrder = _store.addOrder(
      customerName: _selectedCustomer!.name,
      customerPhone: _selectedCustomer!.whatsapp,
      service: _selectedService!,
      quantity: _quantity,
      isPaid: _isPaidNow,
      paymentMethod: _isPaidNow ? _paymentMethod : 'Bayar Nanti',
      parfum: _selectedParfum,
      notes: _notesController.text.trim(),
    );

    setState(() {
      _notesController.clear();
      _cashReceivedController.clear();
    });

    _showDigitalReceiptModal(
      createdOrder,
      cashPaid: _isPaidNow && _paymentMethod == 'Tunai' ? paidCash : null,
      cashChange: _isPaidNow && _paymentMethod == 'Tunai' ? changeCash : null,
    );
  }

  // ===========================================================================
  // MENU 2: ANTREAN CUCIAN (UPDATE STATUS 1-KLIK)
  // ===========================================================================

  Widget _buildQueueView({required bool isDesktop}) {
    final allOrders = _store.orders;

    final filteredOrders = allOrders.where((order) {
      final matchesSearch =
          _queueSearchQuery.trim().isEmpty ||
          order.code.toLowerCase().contains(_queueSearchQuery.toLowerCase()) ||
          order.customerName.toLowerCase().contains(
            _queueSearchQuery.toLowerCase(),
          );

      if (!matchesSearch) return false;

      switch (_queueStatusFilter) {
        case 'Diterima':
          return order.status == _OrderStatus.diterima;
        case 'Dicuci':
          return order.status == _OrderStatus.dicuci;
        case 'Disetrika':
          return order.status == _OrderStatus.disetrika;
        case 'Siap Diambil':
          return order.status == _OrderStatus.selesai && !order.isPickedUp;
        default:
          return true;
      }
    }).toList();

    final filterTabs = [
      'Semua',
      'Diterima',
      'Dicuci',
      'Disetrika',
      'Siap Diambil',
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWhiteCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  onChanged: (val) => setState(() => _queueSearchQuery = val),
                  decoration: _fieldDecoration(
                    hintText:
                        'Cari nomor order (#LK0012) atau nama pelanggan...',
                    prefixIcon: Icons.search_rounded,
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: filterTabs.map((tab) {
                      final isSelected = _queueStatusFilter == tab;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: isSelected,
                          label: Text(
                            tab,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF475569),
                            ),
                          ),
                          selectedColor: const Color(0xFF2563EB),
                          backgroundColor: const Color(0xFFF8FAFC),
                          side: BorderSide(
                            color: isSelected
                                ? const Color(0xFF2563EB)
                                : const Color(0xFFE2E8F0),
                          ),
                          onSelected: (_) =>
                              setState(() => _queueStatusFilter = tab),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (filteredOrders.isEmpty)
            _buildWhiteCard(
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    'Tidak ada antrean cucian yang sesuai dengan filter.',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 13.5),
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredOrders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _buildQueueOrderCard(filteredOrders[index]);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildQueueOrderCard(_LaundryOrder order) {
    final statusBg = order.isPickedUp
        ? const Color(0xFFF1F5F9)
        : order.status.backgroundColor;
    final statusColor = order.isPickedUp
        ? const Color(0xFF475569)
        : order.status.color;
    final statusText = order.isPickedUp ? 'Sudah Diambil' : order.status.label;

    return _buildWhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  order.code,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.customerName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.serviceName} • ${order.formattedQuantity} • ${_formatRupiah(order.totalPrice)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Parfum ${order.parfum} • ${order.dateLabel}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: order.isPaid
                          ? const Color(0xFFD1FAE5)
                          : const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.isPaid
                          ? 'Lunas (${order.paymentMethod})'
                          : 'Belum Lunas',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: order.isPaid
                            ? const Color(0xFF059669)
                            : const Color(0xFFDC2626),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (order.notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Text(
                'Catatan: ${order.notes}',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF92400E),
                ),
              ),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!order.isPickedUp) _buildQuickStatusActionButton(order),
              if (!order.isPaid)
                ElevatedButton.icon(
                  onPressed: () => _showSettlePaymentDialog(order),
                  icon: const Icon(Icons.payments_rounded, size: 16),
                  label: const Text('Terima Pelunasan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () => _showDigitalReceiptModal(order),
                icon: const Icon(Icons.receipt_outlined, size: 16),
                label: const Text('Lihat Nota'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2563EB),
                  side: const BorderSide(color: Color(0xFFBFDBFE)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatusActionButton(_LaundryOrder order) {
    String buttonLabel;
    Color buttonColor;
    IconData buttonIcon;
    VoidCallback onPressed;

    switch (order.status) {
      case _OrderStatus.diterima:
        buttonLabel = 'Mulai Cuci';
        buttonColor = const Color(0xFF2563EB);
        buttonIcon = Icons.local_laundry_service_rounded;
        onPressed = () {
          _store.updateOrderStatus(order.code, _OrderStatus.dicuci);
          _showSnackBar('${order.code} diubah menjadi Dicuci.');
        };
        break;
      case _OrderStatus.dicuci:
        buttonLabel = 'Setrika';
        buttonColor = const Color(0xFFD97706);
        buttonIcon = Icons.iron_rounded;
        onPressed = () {
          _store.updateOrderStatus(order.code, _OrderStatus.disetrika);
          _showSnackBar('${order.code} diubah menjadi Disetrika.');
        };
        break;
      case _OrderStatus.disetrika:
        buttonLabel = 'Siap Diambil';
        buttonColor = const Color(0xFF059669);
        buttonIcon = Icons.check_circle_outline_rounded;
        onPressed = () {
          _store.updateOrderStatus(order.code, _OrderStatus.selesai);
          _showSnackBar('${order.code} Selesai & Siap Diambil!');
        };
        break;
      case _OrderStatus.selesai:
        buttonLabel = 'Selesaikan & Diambil';
        buttonColor = const Color(0xFF0F172A);
        buttonIcon = Icons.shopping_bag_outlined;
        onPressed = () {
          if (!order.isPaid) {
            _showSnackBar(
              'Harap klik "Terima Pelunasan" terlebih dahulu sebelum diserahkan.',
              isError: true,
            );
            return;
          }
          _store.markOrderAsPickedUp(order.code);
          _showSnackBar('${order.code} telah diambil oleh pelanggan.');
        };
        break;
    }

    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(buttonIcon, size: 16),
      label: Text(buttonLabel),
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonColor,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showSettlePaymentDialog(_LaundryOrder order) {
    String chosenMethod = 'Tunai';
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                'Pelunasan Order ${order.code}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pelanggan: ${order.customerName}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Total Tagihan: ${_formatRupiah(order.totalPrice)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Pilih Metode Pelunasan:',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Tunai', 'QRIS', 'Transfer Bank'].map((m) {
                      return ChoiceChip(
                        selected: chosenMethod == m,
                        label: Text(m),
                        selectedColor: const Color(0xFF2563EB),
                        labelStyle: TextStyle(
                          color: chosenMethod == m
                              ? Colors.white
                              : const Color(0xFF0F172A),
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) =>
                            setDialogState(() => chosenMethod = m),
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    _store.markOrderAsPaid(
                      order.code,
                      paymentMethod: chosenMethod,
                    );
                    Navigator.pop(ctx);
                    _showSnackBar(
                      'Order ${order.code} telah dilunasi ($chosenMethod).',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Konfirmasi Lunas'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ===========================================================================
  // MENU 3: DATA PELANGGAN
  // ===========================================================================

  Widget _buildCustomerView({required bool isDesktop}) {
    final customers = _store.customers.where((c) {
      if (_customerListSearchQuery.trim().isEmpty) return true;
      final q = _customerListSearchQuery.toLowerCase();
      return c.name.toLowerCase().contains(q) || c.whatsapp.contains(q);
    }).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWhiteCard(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (val) =>
                        setState(() => _customerListSearchQuery = val),
                    decoration: _fieldDecoration(
                      hintText: 'Cari nama pelanggan atau nomor HP...',
                      prefixIcon: Icons.search_rounded,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () =>
                      _showAddCustomerModal(selectAfterSave: false),
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                  label: Text(
                    isDesktop ? '+ Daftarkan Pelanggan Baru' : '+ Pelanggan',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: customers.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final customer = customers[index];
              return _buildWhiteCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: const Color(0xFFDBEAFE),
                      child: Text(
                        customer.name.isNotEmpty
                            ? customer.name[0].toUpperCase()
                            : 'P',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  customer.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${customer.totalOrders}x Order',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            customer.whatsapp,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF475569),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            customer.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _selectedCustomer = customer;
                          _selectedNavIndex = 0;
                        });
                        _showSnackBar(
                          'Pelanggan ${customer.name} dipilih di Kasir.',
                        );
                      },
                      icon: const Icon(
                        Icons.add_shopping_cart_rounded,
                        size: 16,
                      ),
                      label: const Text('Buat Order'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEFF6FF),
                        foregroundColor: const Color(0xFF2563EB),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: Color(0xFFBFDBFE)),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // MENU 4: REKAP SHIFT KASIR
  // ===========================================================================

  Widget _buildShiftRecapView({required bool isDesktop}) {
    final orders = _store.orders;
    final completedOrPickedCount = orders
        .where((o) => o.status == _OrderStatus.selesai)
        .length;

    final kpiCards = [
      _ShiftKpiData(
        title: 'Order Masuk Hari Ini',
        value: '${_store.todayOrdersCount} Pesanan',
        subtitle: 'Total transaksi terdaftar',
        icon: Icons.receipt_long_rounded,
        accentColor: const Color(0xFF2563EB),
        softBg: const Color(0xFFEFF6FF),
      ),
      _ShiftKpiData(
        title: 'Cucian Selesai / Diambil',
        value: '$completedOrPickedCount Cucian',
        subtitle: 'Siap ambil & sudah diambil',
        icon: Icons.check_circle_rounded,
        accentColor: const Color(0xFF059669),
        softBg: const Color(0xFFD1FAE5),
      ),
      _ShiftKpiData(
        title: 'Pemasukan Tunai (Laci Kasir)',
        value: _formatRupiah(_store.todayCashRevenue),
        subtitle: 'Uang fisik diterima kasir',
        icon: Icons.payments_rounded,
        accentColor: const Color(0xFFD97706),
        softBg: const Color(0xFFFEF3C7),
      ),
      _ShiftKpiData(
        title: 'Pemasukan Non-Tunai',
        value: _formatRupiah(_store.todayNonCashRevenue),
        subtitle: 'QRIS & Transfer Bank',
        icon: Icons.qr_code_scanner_rounded,
        accentColor: const Color(0xFF0284C7),
        softBg: const Color(0xFFE0F2FE),
      ),
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: kpiCards.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop ? 4 : 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: isDesktop ? 1.55 : 1.35,
            ),
            itemBuilder: (context, index) {
              final item = kpiCards[index];
              return _buildWhiteCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: item.softBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            item.icon,
                            size: 18,
                            color: item.accentColor,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          _buildWhiteCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Riwayat Transaksi Shift Hari Ini',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Seluruh transaksi masuk dan pelunasan tercatat otomatis pada shift kasir',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 14),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: orders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              order.code,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order.customerName,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                Text(
                                  '${order.serviceName} • ${order.formattedQuantity} • ${order.dateLabel}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _formatRupiah(order.totalPrice),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: order.isPaid
                                      ? (order.paymentMethod == 'Tunai'
                                            ? const Color(0xFFFEF3C7)
                                            : const Color(0xFFE0F2FE))
                                      : const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  order.isPaid
                                      ? order.paymentMethod
                                      : 'Belum Lunas',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: order.isPaid
                                        ? (order.paymentMethod == 'Tunai'
                                              ? const Color(0xFFB45309)
                                              : const Color(0xFF0369A1))
                                        : const Color(0xFFDC2626),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // MODAL TAMBAH PELANGGAN BARU & NOTA TRANSAKSI DIGITAL LAUNDRYKU
  // ===========================================================================

  void _showAddCustomerModal({required bool selectAfterSave}) {
    final nameController = TextEditingController();
    final waController = TextEditingController();
    final addressController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF2563EB)),
              SizedBox(width: 10),
              Text(
                'Daftarkan Pelanggan Baru',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: _fieldDecoration(
                    labelText: 'Nama Lengkap Pelanggan',
                    hintText: 'Contoh: Ahmad Fauzan',
                    prefixIcon: Icons.person_outline_rounded,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: waController,
                  keyboardType: TextInputType.phone,
                  decoration: _fieldDecoration(
                    labelText: 'Nomor WhatsApp',
                    hintText: 'Contoh: 081234567890',
                    prefixIcon: Icons.phone_android_rounded,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressController,
                  maxLines: 2,
                  decoration: _fieldDecoration(
                    labelText: 'Alamat Lengkap',
                    hintText: 'Contoh: Jl. MT Haryono No. 45, Balikpapan',
                    prefixIcon: Icons.location_on_outlined,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final wa = waController.text.trim();
                final addr = addressController.text.trim();
                if (name.isEmpty || wa.isEmpty) {
                  _showSnackBar(
                    'Nama dan No. WhatsApp wajib diisi.',
                    isError: true,
                  );
                  return;
                }
                final added = _store.addCustomer(
                  name: name,
                  whatsapp: wa,
                  address: addr.isEmpty ? '-' : addr,
                );
                if (selectAfterSave) {
                  setState(() => _selectedCustomer = added);
                }
                Navigator.pop(ctx);
                _showSnackBar('Pelanggan $name berhasil ditambahkan.');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan Pelanggan'),
            ),
          ],
        );
      },
    );
  }

  void _showDigitalReceiptModal(
    _LaundryOrder order, {
    int? cashPaid,
    int? cashChange,
  }) {
    final waReceiptText =
        '''
*NOTA TRANSAKSI DIGITAL - LAUNDRYKU*
Bersih, Rapi, Tepat Waktu
--------------------------------
No. Nota   : ${order.code}
Pelanggan  : ${order.customerName}
Layanan    : ${order.serviceName} (${order.formattedQuantity})
Parfum     : ${order.parfum}
Estimasi   : ${order.estimateLabel}
Total      : ${_formatRupiah(order.totalPrice)}
Pembayaran : ${order.isPaid ? 'LUNAS (${order.paymentMethod})' : 'BELUM LUNAS'}
--------------------------------
Terima kasih telah mempercayakan cucian Anda di LaundryKu!
''';

    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.local_laundry_service_rounded,
                        color: Color(0xFF2563EB),
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Nota Transaksi Digital LaundryKu',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const Text(
                      'Bersih, Rapi, Tepat Waktu',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'No. Order: ${order.code}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          _buildReceiptSummaryRow(
                            'Pelanggan',
                            order.customerName,
                            isBoldValue: true,
                          ),
                          const SizedBox(height: 8),
                          _buildReceiptSummaryRow(
                            'No. WhatsApp',
                            order.customerPhone,
                          ),
                          const SizedBox(height: 8),
                          _buildReceiptSummaryRow(
                            'Waktu Masuk',
                            order.dateLabel,
                          ),
                          const SizedBox(height: 8),
                          _buildReceiptSummaryRow(
                            'Estimasi Selesai',
                            order.estimateLabel,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(height: 1),
                          ),
                          _buildReceiptSummaryRow(
                            '${order.serviceName} (${order.formattedQuantity})',
                            _formatRupiah(order.totalPrice),
                            isBoldValue: true,
                          ),
                          const SizedBox(height: 6),
                          _buildReceiptSummaryRow('Parfum', order.parfum),
                          if (order.notes.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _buildReceiptSummaryRow('Catatan', order.notes),
                          ],
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(height: 1),
                          ),
                          _buildReceiptSummaryRow(
                            'Status Bayar',
                            order.isPaid
                                ? 'LUNAS (${order.paymentMethod})'
                                : 'BELUM LUNAS',
                            isBoldValue: true,
                            valueColor: order.isPaid
                                ? const Color(0xFF059669)
                                : const Color(0xFFDC2626),
                          ),
                          if (cashPaid != null) ...[
                            const SizedBox(height: 6),
                            _buildReceiptSummaryRow(
                              'Tunai Diterima',
                              _formatRupiah(cashPaid),
                            ),
                            const SizedBox(height: 6),
                            _buildReceiptSummaryRow(
                              'Kembalian',
                              _formatRupiah(cashChange ?? 0),
                              isBoldValue: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _showSnackBar(
                                'Struk ${order.code} dikirim ke printer thermal kasir.',
                              );
                            },
                            icon: const Icon(Icons.print_rounded, size: 17),
                            label: const Text('Cetak Struk'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF0F172A),
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: waReceiptText),
                              );
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              if (!mounted) return;
                              _showSnackBar(
                                'Nota digital disalin! Siap dikirim ke WhatsApp ${order.customerPhone}.',
                              );
                            },
                            icon: const Icon(Icons.send_rounded, size: 17),
                            label: const Text('Kirim WhatsApp'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF059669),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text(
                        'Tutup Nota',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWhiteCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? const Color(0xFFDC2626)
            : const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

// =============================================================================
// INTERNAL MODELS, STORE & FALLBACK LOGIN (MANDIRI TANPA FILE EKSTERNAL)
// =============================================================================

String _formatRupiah(int amount) {
  final isNegative = amount < 0;
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final reverseIndex = digits.length - i;
    buffer.write(digits[i]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) {
      buffer.write('.');
    }
  }
  return '${isNegative ? '-Rp ' : 'Rp '}${buffer.toString()}';
}

enum _OrderStatus { diterima, dicuci, disetrika, selesai }

extension _OrderStatusExt on _OrderStatus {
  String get label {
    switch (this) {
      case _OrderStatus.diterima:
        return 'Diterima';
      case _OrderStatus.dicuci:
        return 'Dicuci';
      case _OrderStatus.disetrika:
        return 'Disetrika';
      case _OrderStatus.selesai:
        return 'Selesai';
    }
  }

  Color get color {
    switch (this) {
      case _OrderStatus.diterima:
        return const Color(0xFF0284C7);
      case _OrderStatus.dicuci:
        return const Color(0xFF2563EB);
      case _OrderStatus.disetrika:
        return const Color(0xFFD97706);
      case _OrderStatus.selesai:
        return const Color(0xFF059669);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case _OrderStatus.diterima:
        return const Color(0xFFE0F2FE);
      case _OrderStatus.dicuci:
        return const Color(0xFFDBEAFE);
      case _OrderStatus.disetrika:
        return const Color(0xFFFEF3C7);
      case _OrderStatus.selesai:
        return const Color(0xFFD1FAE5);
    }
  }
}

class _LaundryServicePackage {
  final String id;
  final String name;
  final int price;
  final String unit;
  final String durationEstimate;

  const _LaundryServicePackage({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    this.durationEstimate = '24 Jam',
  });
}

class _LaundryOrder {
  final String code;
  final String customerName;
  final String customerPhone;
  final String serviceName;
  final double quantity;
  final String unit;
  final int unitPrice;
  final _OrderStatus status;
  final bool isPaid;
  final String paymentMethod;
  final String dateLabel;
  final String estimateLabel;
  final bool isPickedUp;
  final String parfum;
  final String notes;

  const _LaundryOrder({
    required this.code,
    required this.customerName,
    required this.customerPhone,
    required this.serviceName,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.status,
    required this.isPaid,
    required this.paymentMethod,
    required this.dateLabel,
    required this.estimateLabel,
    this.isPickedUp = false,
    this.parfum = 'Sakura',
    this.notes = '',
  });

  int get totalPrice => (quantity * unitPrice).round();

  String get formattedQuantity {
    final qtyText = quantity % 1 == 0
        ? quantity.toInt().toString()
        : quantity.toStringAsFixed(1);
    return '$qtyText $unit';
  }

  _LaundryOrder copyWith({
    _OrderStatus? status,
    bool? isPaid,
    String? paymentMethod,
    bool? isPickedUp,
  }) {
    return _LaundryOrder(
      code: code,
      customerName: customerName,
      customerPhone: customerPhone,
      serviceName: serviceName,
      quantity: quantity,
      unit: unit,
      unitPrice: unitPrice,
      status: status ?? this.status,
      isPaid: isPaid ?? this.isPaid,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      dateLabel: dateLabel,
      estimateLabel: estimateLabel,
      isPickedUp: isPickedUp ?? this.isPickedUp,
      parfum: parfum,
      notes: notes,
    );
  }
}

class _CustomerItem {
  final String id;
  final String name;
  final String whatsapp;
  final String address;
  final int totalOrders;

  const _CustomerItem({
    required this.id,
    required this.name,
    required this.whatsapp,
    required this.address,
    required this.totalOrders,
  });

  _CustomerItem copyWith({int? totalOrders}) {
    return _CustomerItem(
      id: id,
      name: name,
      whatsapp: whatsapp,
      address: address,
      totalOrders: totalOrders ?? this.totalOrders,
    );
  }
}

class _KasirLocalStore extends ChangeNotifier {
  _KasirLocalStore._();
  static final _KasirLocalStore instance = _KasirLocalStore._();

  int _orderSequence = 12;

  final List<_LaundryServicePackage> services = const [
    _LaundryServicePackage(
      id: 'srv_1',
      name: 'Cuci Komplit Reguler',
      price: 7000,
      unit: 'kg',
      durationEstimate: '24 Jam',
    ),
    _LaundryServicePackage(
      id: 'srv_2',
      name: 'Cuci Komplit Express',
      price: 12000,
      unit: 'kg',
      durationEstimate: '6 Jam',
    ),
    _LaundryServicePackage(
      id: 'srv_3',
      name: 'Cuci Kering Lipat',
      price: 5500,
      unit: 'kg',
      durationEstimate: '24 Jam',
    ),
    _LaundryServicePackage(
      id: 'srv_4',
      name: 'Setrika Saja',
      price: 5000,
      unit: 'kg',
      durationEstimate: '12 Jam',
    ),
    _LaundryServicePackage(
      id: 'srv_5',
      name: 'Cuci Bedcover',
      price: 25000,
      unit: 'pcs',
      durationEstimate: '48 Jam',
    ),
    _LaundryServicePackage(
      id: 'srv_6',
      name: 'Cuci Sepatu / Tas',
      price: 30000,
      unit: 'pcs',
      durationEstimate: '48 Jam',
    ),
  ];

  final List<_CustomerItem> customers = [
    const _CustomerItem(
      id: 'cust_1',
      name: 'Budi Santoso',
      whatsapp: '081254112233',
      address: 'Jl. Jenderal Sudirman No. 18, Balikpapan',
      totalOrders: 5,
    ),
    const _CustomerItem(
      id: 'cust_2',
      name: 'Siti Rahmawati',
      whatsapp: '081347889900',
      address: 'Perum Bukit Damai Indah Blok D4',
      totalOrders: 8,
    ),
    const _CustomerItem(
      id: 'cust_3',
      name: 'Rizky Pratama',
      whatsapp: '082155667788',
      address: 'Jl. MT Haryono No. 102, Balikpapan',
      totalOrders: 3,
    ),
    const _CustomerItem(
      id: 'cust_4',
      name: 'Dewi Lestari',
      whatsapp: '085246119922',
      address: 'Jl. Ruhui Rahayu No. 27, Balikpapan',
      totalOrders: 6,
    ),
  ];

  final List<_LaundryOrder> orders = [
    const _LaundryOrder(
      code: '#LK0011',
      customerName: 'Siti Rahmawati',
      customerPhone: '081347889900',
      serviceName: 'Cuci Komplit Express',
      quantity: 3.5,
      unit: 'kg',
      unitPrice: 12000,
      status: _OrderStatus.dicuci,
      isPaid: true,
      paymentMethod: 'QRIS',
      dateLabel: 'Hari ini, 09:15',
      estimateLabel: 'Hari ini, 15:15 (6 Jam)',
      parfum: 'Sakura',
      notes: 'Pisahkan kemeja kerja putih',
    ),
    const _LaundryOrder(
      code: '#LK0010',
      customerName: 'Budi Santoso',
      customerPhone: '081254112233',
      serviceName: 'Cuci Komplit Reguler',
      quantity: 4.0,
      unit: 'kg',
      unitPrice: 7000,
      status: _OrderStatus.selesai,
      isPaid: false,
      paymentMethod: 'Bayar Nanti',
      dateLabel: 'Kemarin, 14:20',
      estimateLabel: 'Hari ini, 14:20 (24 Jam)',
      parfum: 'Ocean Fresh',
    ),
    const _LaundryOrder(
      code: '#LK0009',
      customerName: 'Dewi Lestari',
      customerPhone: '085246119922',
      serviceName: 'Cuci Bedcover',
      quantity: 2.0,
      unit: 'pcs',
      unitPrice: 25000,
      status: _OrderStatus.disetrika,
      isPaid: true,
      paymentMethod: 'Tunai',
      dateLabel: 'Hari ini, 08:00',
      estimateLabel: 'Lusa, 08:00 (48 Jam)',
      parfum: 'Lavender',
    ),
  ];

  String get nextOrderCode => '#LK${_orderSequence.toString().padLeft(4, '0')}';

  int get todayOrdersCount => orders.length;

  int get todayCashRevenue => orders
      .where((o) => o.isPaid && o.paymentMethod == 'Tunai')
      .fold(0, (sum, o) => sum + o.totalPrice);

  int get todayNonCashRevenue => orders
      .where((o) => o.isPaid && o.paymentMethod != 'Tunai')
      .fold(0, (sum, o) => sum + o.totalPrice);

  _LaundryOrder addOrder({
    required String customerName,
    required String customerPhone,
    required _LaundryServicePackage service,
    required double quantity,
    required bool isPaid,
    required String paymentMethod,
    required String parfum,
    required String notes,
  }) {
    final now = TimeOfDay.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');

    final newOrder = _LaundryOrder(
      code: nextOrderCode,
      customerName: customerName,
      customerPhone: customerPhone,
      serviceName: service.name,
      quantity: quantity,
      unit: service.unit,
      unitPrice: service.price,
      status: _OrderStatus.diterima,
      isPaid: isPaid,
      paymentMethod: paymentMethod,
      dateLabel: 'Hari ini, $hh:$mm',
      estimateLabel: '${service.durationEstimate} dari $hh:$mm',
      parfum: parfum,
      notes: notes,
    );

    _orderSequence++;
    orders.insert(0, newOrder);

    final custIndex = customers.indexWhere((c) => c.name == customerName);
    if (custIndex != -1) {
      final oldCust = customers[custIndex];
      customers[custIndex] = oldCust.copyWith(
        totalOrders: oldCust.totalOrders + 1,
      );
    }

    notifyListeners();
    return newOrder;
  }

  void updateOrderStatus(String code, _OrderStatus newStatus) {
    final index = orders.indexWhere((o) => o.code == code);
    if (index != -1) {
      orders[index] = orders[index].copyWith(status: newStatus);
      notifyListeners();
    }
  }

  void markOrderAsPickedUp(String code) {
    final index = orders.indexWhere((o) => o.code == code);
    if (index != -1) {
      orders[index] = orders[index].copyWith(isPickedUp: true);
      notifyListeners();
    }
  }

  void markOrderAsPaid(String code, {required String paymentMethod}) {
    final index = orders.indexWhere((o) => o.code == code);
    if (index != -1) {
      orders[index] = orders[index].copyWith(
        isPaid: true,
        paymentMethod: paymentMethod,
      );
      notifyListeners();
    }
  }

  _CustomerItem addCustomer({
    required String name,
    required String whatsapp,
    required String address,
  }) {
    final newCustomer = _CustomerItem(
      id: 'cust_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      whatsapp: whatsapp,
      address: address,
      totalOrders: 0,
    );
    customers.insert(0, newCustomer);
    notifyListeners();
    return newCustomer;
  }
}

class _ShiftKpiData {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color softBg;

  const _ShiftKpiData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.softBg,
  });
}

class _KasirReloginScreen extends StatefulWidget {
  const _KasirReloginScreen();

  @override
  State<_KasirReloginScreen> createState() => _KasirReloginScreenState();
}

class _KasirReloginScreenState extends State<_KasirReloginScreen> {
  final TextEditingController _nameController = TextEditingController(
    text: 'Kasir LaundryKu',
  );

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Card(
            color: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.local_laundry_service_rounded,
                      color: Color(0xFF2563EB),
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Masuk Panel Kasir',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Nama Kasir Shift',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        final name = _nameController.text.trim().isEmpty
                            ? 'Kasir LaundryKu'
                            : _nameController.text.trim();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) =>
                                KasirDashboardScreen(cashierName: name),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Buka Kasir',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
