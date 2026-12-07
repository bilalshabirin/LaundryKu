import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

import '../../data/laundry_store.dart';
import '../../models/laundry_models.dart';
import '../../screens/login_screen.dart';
import 'pelanggan_beranda_tab.dart';
import 'pelanggan_layanan_tab.dart';
import 'pelanggan_profil_tab.dart';
import 'pelanggan_riwayat_tab.dart';

class PelangganMainPage extends StatefulWidget {
  final String customerName;
  final String customerPhone;

  const PelangganMainPage({
    super.key,
    this.customerName = 'Budi Santoso',
    this.customerPhone = '0812-3456-7890',
  });

  @override
  State<PelangganMainPage> createState() => _PelangganMainPageState();
}

class _PelangganMainPageState extends State<PelangganMainPage>
    with SingleTickerProviderStateMixin {
  final LaundryStore _store = LaundryStore.instance;
  late final AnimationController _pulseController;

  int _selectedTabIndex = 0;
  late String _profileName;
  String _profileEmail = 'budi.santoso@email.com';
  late String _profilePhone;
  String _profileBirthDate = '14 Agustus 1998';
  String _profileAddress = 'Jl. Jenderal Sudirman No. 18, Balikpapan';
  LatLng _profileCoordinates = const LatLng(-1.265386, 116.831200);
  Uint8List? _profilePhotoBytes;

  LaundryServicePackage? _selectedServicePackage;
  double _estimatedWeight = 3.0;

  late List<PelangganNotificationData> _notifications;

  static final List<LaundryOrder> _fallbackCustomerOrders = [
    const LaundryOrder(
      code: '#LK0012',
      customerName: 'Budi Santoso',
      customerPhone: '0812-3456-7890',
      serviceName: 'Cuci Komplit',
      quantity: 5.0,
      unit: 'kg',
      unitPrice: 7000,
      status: OrderStatus.dicuci,
      isPaid: true,
      paymentMethod: 'QRIS',
      dateLabel: '30 Nov 2026, 09:30',
      estimateLabel: 'Hari ini, 16:00 WITA',
      parfum: 'Sakura',
      notes: 'Pisahkan kemeja putih kerja',
    ),
    const LaundryOrder(
      code: '#LK0008',
      customerName: 'Budi Santoso',
      customerPhone: '0812-3456-7890',
      serviceName: 'Express 6 Jam',
      quantity: 3.0,
      unit: 'kg',
      unitPrice: 12000,
      status: OrderStatus.selesai,
      isPaid: true,
      paymentMethod: 'Tunai',
      dateLabel: '24 Nov 2026, 10:15',
      estimateLabel: '24 Nov 2026, 16:15 WITA',
      isPickedUp: true,
      parfum: 'Ocean Fresh',
    ),
    const LaundryOrder(
      code: '#LK0004',
      customerName: 'Budi Santoso',
      customerPhone: '0812-3456-7890',
      serviceName: 'Cuci Bedcover',
      quantity: 2.0,
      unit: 'pcs',
      unitPrice: 25000,
      status: OrderStatus.selesai,
      isPaid: true,
      paymentMethod: 'Transfer Bank',
      dateLabel: '15 Nov 2026, 14:00',
      estimateLabel: '17 Nov 2026, 14:00 WITA',
      isPickedUp: true,
      parfum: 'Lavender',
    ),
  ];

  static const LaundryServicePackage _fallbackServicePackage =
      LaundryServicePackage(
        id: 'srv_fallback',
        name: 'Cuci Komplit',
        price: 7000,
        unit: 'kg',
        durationEstimate: '24 Jam',
      );

  List<LaundryServicePackage> get _availableServices {
    if (_store.services.isNotEmpty) {
      return _store.services;
    }
    return const [_fallbackServicePackage];
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _profileName = widget.customerName;
    _profilePhone = widget.customerPhone;

    final cleanUsername = _profileName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '.')
        .replaceAll(RegExp(r'^\.|\.$'), '');
    if (cleanUsername.isNotEmpty) {
      _profileEmail = '$cleanUsername@email.com';
    }

    final matchedCustomer = _store.customers.where(
      (c) => c.name.toLowerCase() == _profileName.toLowerCase(),
    );
    if (matchedCustomer.isNotEmpty) {
      _profileAddress = matchedCustomer.first.address;
    }

    _notifications = [
      const PelangganNotificationData(
        id: 'notif_1',
        title: '🎉 Cucian #LK0012 telah selesai disetrika dan Siap Diambil!',
        timeLabel: 'Baru saja',
        isUnread: true,
      ),
      const PelangganNotificationData(
        id: 'notif_2',
        title: '🧺 Cucian #LK0012 sedang dalam proses pencucian',
        timeLabel: 'Hari ini, 11:00 WITA',
        isUnread: true,
      ),
      const PelangganNotificationData(
        id: 'notif_3',
        title: '🧾 Pembayaran Rp 35.000 telah diterima',
        timeLabel: 'Hari ini, 09:32 WITA',
        isUnread: false,
      ),
    ];
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  List<LaundryOrder> get _customerOrders {
    final normalizedName = _profileName.trim().toLowerCase();
    final storeMatches = _store.orders
        .where((o) => o.customerName.trim().toLowerCase() == normalizedName)
        .toList();

    final existingCodes = storeMatches.map((e) => e.code).toSet();
    final merged = <LaundryOrder>[
      ...storeMatches,
      ..._fallbackCustomerOrders
          .where((f) => !existingCodes.contains(f.code))
          .map(
            (f) => LaundryOrder(
              code: f.code,
              customerName: _profileName,
              customerPhone: _profilePhone,
              serviceName: f.serviceName,
              quantity: f.quantity,
              unit: f.unit,
              unitPrice: f.unitPrice,
              status: f.status,
              isPaid: f.isPaid,
              paymentMethod: f.paymentMethod,
              dateLabel: f.dateLabel,
              estimateLabel: f.estimateLabel,
              isPickedUp: f.isPickedUp,
              parfum: f.parfum,
              notes: f.notes,
            ),
          ),
    ];
    return merged;
  }

  int get _unreadNotifCount => _notifications.where((n) => n.isUnread).length;

  void _markAllNotificationsRead() {
    setState(() {
      _notifications = _notifications
          .map((n) => n.copyWith(isUnread: false))
          .toList();
    });
  }

  void _updateProfilePhoto(Uint8List bytes) {
    setState(() {
      _profilePhotoBytes = bytes;
    });
  }

  void _updateCustomerProfile({
    required String name,
    required String email,
    required String phone,
    required String birthDate,
    required String address,
    required LatLng coordinates,
  }) {
    setState(() {
      _profileName = name;
      _profileEmail = email;
      _profilePhone = phone;
      _profileBirthDate = birthDate;
      _profileAddress = address;
      _profileCoordinates = coordinates;
    });
  }

  void _openCreateOrderModal({
    LaundryServicePackage? initialPackage,
    double? initialQuantity,
  }) {
    showCreateLaundryOrderModal(
      context: context,
      store: _store,
      catalog: _availableServices,
      customerName: _profileName,
      customerPhone: _profilePhone,
      defaultAddress: _profileAddress,
      defaultCoordinates: _profileCoordinates,
      initialPackage: initialPackage,
      initialQuantity: initialQuantity,
      onOrderCreated: (createdOrder, resolvedAddress, coords) {
        setState(() {
          _profileAddress = resolvedAddress;
          _profileCoordinates = coords;
          _selectedTabIndex = 0;
          _notifications = [
            PelangganNotificationData(
              id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
              title:
                  '🧺 Pesanan ${createdOrder.code} (${createdOrder.serviceName}) berhasil dibuat!',
              timeLabel: 'Baru saja',
              isUnread: true,
            ),
            ..._notifications,
          ];
        });
        _showSnackBar(
          'Pesanan ${createdOrder.code} berhasil dibuat & masuk antrean!',
        );
      },
    );
  }

  void _handleLogout() {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showNotificationsPopup() {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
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
                              Icons.notifications_active_rounded,
                              color: Color(0xFF2563EB),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Notifikasi Cucian',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          if (_unreadNotifCount > 0)
                            TextButton(
                              onPressed: () {
                                _markAllNotificationsRead();
                                setDialogState(() {});
                              },
                              child: const Text(
                                'Tandai Dibaca',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2563EB),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._notifications.map((item) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: item.isUnread
                                ? const Color(0xFFEFF6FF)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: item.isUnread
                                  ? const Color(0xFFBFDBFE)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: item.isUnread
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.timeLabel,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (item.isUnread)
                                Container(
                                  width: 8,
                                  height: 8,
                                  margin: const EdgeInsets.only(
                                    top: 4,
                                    left: 8,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF2563EB),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Tutup'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void showDigitalReceiptModal(LaundryOrder order) {
    final shareText =
        '''
*NOTA TRANSAKSI DIGITAL - LAUNDRYKU*
Bersih, Rapi, Tepat Waktu
--------------------------------
No. Pesanan : ${order.code}
Pelanggan   : ${order.customerName}
Tanggal     : ${order.dateLabel}
Layanan     : ${order.serviceName} (${order.formattedQuantity})
Harga       : ${formatRupiah(order.unitPrice)} / ${order.unit}
Total Biaya : ${formatRupiah(order.totalPrice)}
Metode      : ${order.paymentMethod}
Status      : ${order.isPaid ? 'LUNAS' : 'BELUM LUNAS'}
--------------------------------
Terima kasih telah menggunakan LaundryKu!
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
            constraints: const BoxConstraints(maxWidth: 430),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.local_laundry_service_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'LaundryKu',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const Text(
                      'Bersih, Rapi, Tepat Waktu',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                      ),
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
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Text(
                        'Nota Digital • ${order.code}',
                        style: const TextStyle(
                          fontSize: 12.5,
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
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          _receiptInfoRow(
                            'No. Pesanan',
                            order.code,
                            bold: true,
                          ),
                          const SizedBox(height: 8),
                          _receiptInfoRow(
                            'Nama Pelanggan',
                            order.customerName,
                            bold: true,
                          ),
                          const SizedBox(height: 8),
                          _receiptInfoRow('Tanggal Masuk', order.dateLabel),
                          const SizedBox(height: 8),
                          _receiptInfoRow(
                            'Estimasi Selesai',
                            order.estimateLabel,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                          ),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Column(
                              children: [
                                const Row(
                                  children: [
                                    Expanded(
                                      flex: 4,
                                      child: Text(
                                        'Layanan',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'Berat',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        'Subtotal',
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 4,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            order.serviceName,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                          Text(
                                            'Parfum ${order.parfum}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        order.formattedQuantity,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF334155),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        formatRupiah(order.totalPrice),
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Biaya',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF334155),
                                ),
                              ),
                              Text(
                                formatRupiah(order.totalPrice),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF2563EB),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _receiptInfoRow(
                            'Metode Pembayaran',
                            order.paymentMethod,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Status Pembayaran',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: order.isPaid
                                      ? const Color(0xFFD1FAE5)
                                      : const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  order.isPaid ? 'LUNAS' : 'BELUM LUNAS',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: order.isPaid
                                        ? const Color(0xFF10B981)
                                        : const Color(0xFFF59E0B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: shareText),
                              );
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              _showSnackBar(
                                'Nota ${order.code} berhasil disalin untuk dibagikan!',
                              );
                            },
                            icon: const Icon(Icons.share_rounded, size: 17),
                            label: const Text('Bagikan Nota'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _showSnackBar(
                                'Menyiapkan tampilan cetak untuk Nota ${order.code}...',
                              );
                            },
                            icon: const Icon(Icons.print_rounded, size: 17),
                            label: const Text('Cetak'),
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
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text(
                        'Tutup',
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

  Widget _receiptInfoRow(String label, String value, {bool bold = false}) {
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
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: const Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final orders = _customerOrders;

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 768;

            if (isDesktop) {
              return Scaffold(
                backgroundColor: const Color(0xFFF8FAFC),
                body: Column(
                  children: [
                    _buildDesktopTopNav(),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1140),
                          child: _buildCurrentTabBody(
                            orders: orders,
                            isDesktop: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Scaffold(
              backgroundColor: const Color(0xFFF8FAFC),
              body: Column(
                children: [
                  _buildMobileCurvedHeader(),
                  Expanded(
                    child: _buildCurrentTabBody(
                      orders: orders,
                      isDesktop: false,
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: _buildMobileBottomNav(),
            );
          },
        );
      },
    );
  }

  Widget _buildDesktopTopNav() {
    const navItems = ['Beranda', 'Riwayat & Nota', 'Layanan & Harga', 'Profil'];

    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Row(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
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
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LaundryKu',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        'Portal Pelanggan',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(navItems.length, (index) {
                    final isActive = _selectedTabIndex == index;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: InkWell(
                        onTap: () => setState(() => _selectedTabIndex = index),
                        borderRadius: BorderRadius.circular(10),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFF2563EB)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            navItems[index],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isActive
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isActive
                                  ? Colors.white
                                  : const Color(0xFF475569),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildNotificationBellButton(isDarkSurface: false),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Halo, $_profileName',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E3A8A),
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
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Pelanggan',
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
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: _handleLogout,
                    icon: const Icon(
                      Icons.logout_rounded,
                      size: 16,
                      color: Color(0xFFDC2626),
                    ),
                    label: const Text(
                      'Keluar',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFFECACA)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileCurvedHeader() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.of(context).padding.top + 12,
        14,
        18,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x262563EB),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0x2EFFFFFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_laundry_service_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Halo, $_profileName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x33FFFFFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Pelanggan',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                const Text(
                  'LaundryKu • Bersih, Rapi, Tepat Waktu',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: Color(0xE0FFFFFF)),
                ),
              ],
            ),
          ),
          _buildNotificationBellButton(isDarkSurface: true),
          IconButton(
            tooltip: 'Keluar Akun',
            onPressed: _handleLogout,
            icon: const Icon(
              Icons.logout_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationBellButton({required bool isDarkSurface}) {
    final unread = _unreadNotifCount;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Notifikasi',
          onPressed: _showNotificationsPopup,
          icon: Icon(
            Icons.notifications_none_rounded,
            color: isDarkSurface ? Colors.white : const Color(0xFF334155),
            size: 23,
          ),
        ),
        if (unread > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                '$unread',
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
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
        selectedIndex: _selectedTabIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDBEAFE),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (idx) => setState(() => _selectedTabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, size: 21),
            selectedIcon: Icon(
              Icons.home_rounded,
              color: Color(0xFF2563EB),
              size: 21,
            ),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined, size: 21),
            selectedIcon: Icon(
              Icons.receipt_long_rounded,
              color: Color(0xFF2563EB),
              size: 21,
            ),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_laundry_service_outlined, size: 21),
            selectedIcon: Icon(
              Icons.local_laundry_service_rounded,
              color: Color(0xFF2563EB),
              size: 21,
            ),
            label: 'Layanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded, size: 21),
            selectedIcon: Icon(
              Icons.person_rounded,
              color: Color(0xFF2563EB),
              size: 21,
            ),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTabBody({
    required List<LaundryOrder> orders,
    required bool isDesktop,
  }) {
    final processingOrdersCount = orders
        .where((o) => !o.isPickedUp && o.status != OrderStatus.selesai)
        .length;
    final totalTransactionAmount = orders.fold<int>(
      0,
      (sum, o) => sum + o.totalPrice,
    );

    final catalog = _availableServices;
    final activePkg =
        (_selectedServicePackage != null &&
            catalog.any((s) => s.id == _selectedServicePackage!.id))
        ? catalog.firstWhere((s) => s.id == _selectedServicePackage!.id)
        : catalog.first;

    switch (_selectedTabIndex) {
      case 0:
        return PelangganBerandaTab(
          customerName: _profileName,
          orders: orders,
          pulseAnimation: _pulseController,
          isDesktop: isDesktop,
          onOpenCreateOrder: () => _openCreateOrderModal(),
          onOpenReceipt: showDigitalReceiptModal,
          onShowSnackBar: _showSnackBar,
        );
      case 1:
        return PelangganRiwayatTab(
          orders: orders,
          isDesktop: isDesktop,
          onOpenReceipt: showDigitalReceiptModal,
        );
      case 2:
        return PelangganLayananTab(
          catalog: catalog,
          activePackage: activePkg,
          estimatedWeight: _estimatedWeight,
          isDesktop: isDesktop,
          onSelectPackage: (pkg) {
            setState(() {
              _selectedServicePackage = pkg;
              if (pkg.unit == 'pcs' && _estimatedWeight > 10) {
                _estimatedWeight = 1.0;
              } else if (pkg.unit != 'pcs' && _estimatedWeight < 0.5) {
                _estimatedWeight = 3.0;
              }
            });
          },
          onChangeWeight: (delta) {
            setState(() {
              final minVal = activePkg.unit == 'pcs' ? 1.0 : 0.5;
              final next = _estimatedWeight + delta;
              _estimatedWeight = next < minVal
                  ? minVal
                  : double.parse(next.toStringAsFixed(1));
            });
          },
          onOrderPackage: (pkg, qty) {
            _openCreateOrderModal(initialPackage: pkg, initialQuantity: qty);
          },
        );
      case 3:
        return PelangganProfilTab(
          profileName: _profileName,
          profileEmail: _profileEmail,
          profilePhone: _profilePhone,
          profileBirthDate: _profileBirthDate,
          profileAddress: _profileAddress,
          profileCoordinates: _profileCoordinates,
          profilePhotoBytes: _profilePhotoBytes,
          totalOrdersCount: orders.length,
          processingOrdersCount: processingOrdersCount,
          totalTransactionAmount: totalTransactionAmount,
          notifications: _notifications,
          isDesktop: isDesktop,
          onPhotoUpdated: _updateProfilePhoto,
          onProfileUpdated: _updateCustomerProfile,
          onMarkAllNotificationsRead: _markAllNotificationsRead,
          onLogout: _handleLogout,
          onShowSnackBar: _showSnackBar,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
