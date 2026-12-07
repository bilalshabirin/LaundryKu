import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

import '../../data/laundry_store.dart';
import '../../models/laundry_models.dart';
import 'balikpapan_map_picker.dart';

class TimelineStageData {
  final String title;
  final String subtitle;

  const TimelineStageData({required this.title, required this.subtitle});
}

Future<void> showCreateLaundryOrderModal({
  required BuildContext context,
  required LaundryStore store,
  required List<LaundryServicePackage> catalog,
  required String customerName,
  required String customerPhone,
  required String defaultAddress,
  required LatLng defaultCoordinates,
  required void Function(
    LaundryOrder createdOrder,
    String resolvedAddress,
    LatLng coords,
  )
  onOrderCreated,
  LaundryServicePackage? initialPackage,
  double? initialQuantity,
}) async {
  LaundryServicePackage selectedPkg =
      initialPackage != null && catalog.any((s) => s.id == initialPackage.id)
      ? catalog.firstWhere((s) => s.id == initialPackage.id)
      : catalog.first;

  double quantity = initialQuantity ?? (selectedPkg.unit == 'pcs' ? 1.0 : 3.0);
  String deliveryOption = 'Antar ke Outlet';
  String paymentMethod = 'Tunai saat selesai';
  bool showMapSection = false;
  LatLng selectedCoords = defaultCoordinates;
  String pickupAddress = defaultAddress;
  double distanceKm = 0.62;

  final notesController = TextEditingController();
  final addressController = TextEditingController(text: defaultAddress);

  const deliveryOptions = ['Antar ke Outlet', 'Antar-Jemput Kurir'];
  const paymentOptions = ['Tunai saat selesai', 'QRIS', 'Transfer'];

  int parseHours(String durationEstimate) {
    final match = RegExp(r'(\d+)').firstMatch(durationEstimate);
    final numVal = match != null ? (int.tryParse(match.group(1)!) ?? 24) : 24;
    if (durationEstimate.toLowerCase().contains('hari')) {
      return numVal * 24;
    }
    return numVal;
  }

  String buildEstimatedFinish(String durationEstimate) {
    final hours = parseHours(durationEstimate);
    final finish = DateTime.now().add(Duration(hours: hours));
    final hh = finish.hour.toString().padLeft(2, '0');
    final mm = finish.minute.toString().padLeft(2, '0');
    final now = DateTime.now();

    if (finish.day == now.day &&
        finish.month == now.month &&
        finish.year == now.year) {
      return 'Hari ini, $hh:$mm WITA ($durationEstimate)';
    }
    if (finish.difference(now).inHours <= 36) {
      return 'Besok, $hh:$mm WITA ($durationEstimate)';
    }
    return '${finish.day}/${finish.month}/${finish.year}, $hh:$mm WITA ($durationEstimate)';
  }

  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final step = selectedPkg.unit == 'pcs' ? 1.0 : 0.5;
          final minVal = selectedPkg.unit == 'pcs' ? 1.0 : 0.5;
          final totalEstimate = (quantity * selectedPkg.price).round();
          final qtyText = quantity % 1 == 0
              ? '${quantity.toInt()} ${selectedPkg.unit}'
              : '${quantity.toStringAsFixed(1)} ${selectedPkg.unit}';
          final estFinish = buildEstimatedFinish(selectedPkg.durationEstimate);

          return Dialog(
            backgroundColor: Colors.white,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 520,
                maxHeight: MediaQuery.of(dialogContext).size.height * 0.90,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header Modal Tetap
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 10, 10),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.local_laundry_service_rounded,
                            color: Color(0xFF2563EB),
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Buat Pesanan Laundry',
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                'Pesanan langsung masuk ke antrean outlet',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),

                  // Konten Form Scrollable
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Pilih Layanan
                          const Text(
                            'Pilih Layanan Laundry',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFCBD5E1),
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedPkg.id,
                                isExpanded: true,
                                borderRadius: BorderRadius.circular(12),
                                items: catalog.map((pkg) {
                                  return DropdownMenuItem<String>(
                                    value: pkg.id,
                                    child: Text(
                                      '${pkg.name} • ${formatRupiah(pkg.price)}/${pkg.unit} (${pkg.durationEstimate})',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (newId) {
                                  if (newId == null) return;
                                  setDialogState(() {
                                    selectedPkg = catalog.firstWhere(
                                      (p) => p.id == newId,
                                    );
                                    if (selectedPkg.unit == 'pcs' &&
                                        quantity > 10) {
                                      quantity = 1.0;
                                    }
                                  });
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // 2. Perkiraan Berat / Jumlah
                          const Text(
                            'Perkiraan Berat / Jumlah',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _dialogStepperBtn(
                                  icon: Icons.remove_rounded,
                                  onTap: () {
                                    final next = quantity - step;
                                    setDialogState(() {
                                      quantity = next < minVal
                                          ? minVal
                                          : double.parse(
                                              next.toStringAsFixed(1),
                                            );
                                    });
                                  },
                                ),
                                Text(
                                  qtyText,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                _dialogStepperBtn(
                                  icon: Icons.add_rounded,
                                  onTap: () {
                                    final next = quantity + step;
                                    setDialogState(() {
                                      quantity = double.parse(
                                        next.toStringAsFixed(1),
                                      );
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // 3. Metode Pengantaran + Tombol Lihat Peta Lokasi
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Metode Pengantaran',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  setDialogState(() {
                                    showMapSection = !showMapSection;
                                  });
                                },
                                icon: const Icon(
                                  Icons.map_outlined,
                                  size: 15,
                                  color: Color(0xFF2563EB),
                                ),
                                label: Text(
                                  showMapSection
                                      ? 'Sembunyikan Peta'
                                      : 'Lihat Peta Lokasi',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: deliveryOptions.map((opt) {
                              final isSelected = deliveryOption == opt;
                              return InkWell(
                                onTap: () {
                                  setDialogState(() {
                                    deliveryOption = opt;
                                    if (opt == 'Antar-Jemput Kurir') {
                                      showMapSection = true;
                                    }
                                  });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFF2563EB)
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        opt == 'Antar-Jemput Kurir'
                                            ? Icons.delivery_dining_rounded
                                            : Icons.storefront_rounded,
                                        size: 16,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF475569),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        opt,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: isSelected
                                              ? Colors.white
                                              : const Color(0xFF334155),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),

                          // Peta Interaktif Balikpapan (otomatis terbuka saat Antar-Jemput Kurir)
                          if (showMapSection) ...[
                            const SizedBox(height: 12),
                            BalikpapanMapPicker(
                              initialLocation: selectedCoords,
                              initialAddress: pickupAddress,
                              height: 210,
                              onLocationSelected: (locResult) {
                                setDialogState(() {
                                  selectedCoords = locResult.coordinates;
                                  pickupAddress = locResult.address;
                                  distanceKm = locResult.distanceKm;
                                  addressController.text = locResult.address;
                                });
                              },
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: addressController,
                              onChanged: (val) => pickupAddress = val,
                              decoration: InputDecoration(
                                labelText:
                                    'Detail Alamat Penjemputan Balikpapan',
                                labelStyle: const TextStyle(fontSize: 12),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),

                          // 4. Metode Pembayaran
                          const Text(
                            'Metode Pembayaran',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: paymentOptions.map((pay) {
                              final isSelected = paymentMethod == pay;
                              return InkWell(
                                onTap: () =>
                                    setDialogState(() => paymentMethod = pay),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFFEFF6FF)
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFFCBD5E1),
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Text(
                                    pay,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFF475569),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 14),

                          // 5. Catatan Khusus
                          const Text(
                            'Catatan Khusus (Opsional)',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: notesController,
                            maxLines: 2,
                            decoration: InputDecoration(
                              hintText: 'Contoh: Pisahkan baju putih, parfum Sakura...',
                              hintStyle: const TextStyle(fontSize: 12.5),
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFCBD5E1),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFCBD5E1),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Ringkasan Biaya & Estimasi Selesai
                          Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFBFDBFE),
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Estimasi Total Biaya',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1E3A8A),
                                      ),
                                    ),
                                    Text(
                                      formatRupiah(totalEstimate),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF2563EB),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Target Selesai',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        estFinish,
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF10B981),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Tombol Konfirmasi Fixed di Bagian Bawah Modal (Bebas Overlap Area Sentuh)
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(20),
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final rawNote = notesController.text.trim();
                            final finalAddr =
                                addressController.text.trim().isEmpty
                                ? pickupAddress
                                : addressController.text.trim();

                            final composedNotes =
                                deliveryOption == 'Antar-Jemput Kurir'
                                ? 'Antar-Jemput ($distanceKm km) • $finalAddr [${selectedCoords.latitude.toStringAsFixed(5)}, ${selectedCoords.longitude.toStringAsFixed(5)}]${rawNote.isNotEmpty ? ' • $rawNote' : ''}'
                                : 'Antar ke Outlet${rawNote.isNotEmpty ? ' • $rawNote' : ''}';

                            final createdOrder = store.addOrder(
                              customerName: customerName,
                              customerPhone: customerPhone,
                              service: selectedPkg,
                              quantity: quantity,
                              isPaid: paymentMethod != 'Tunai saat selesai',
                              paymentMethod: paymentMethod,
                              notes: composedNotes,
                              estimateLabel: estFinish,
                            );

                            Navigator.of(dialogContext).pop();
                            onOrderCreated(
                              createdOrder,
                              finalAddr,
                              selectedCoords,
                            );
                          },
                          icon: const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 19,
                          ),
                          label: const Text(
                            'Konfirmasi & Buat Pesanan',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _dialogStepperBtn({
  required IconData icon,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Icon(icon, size: 17, color: const Color(0xFF2563EB)),
    ),
  );
}

class PelangganBerandaTab extends StatelessWidget {
  final List<LaundryOrder> orders;
  final bool isDesktop;
  final String customerName;
  final Animation<double> pulseAnimation;
  final VoidCallback onOpenCreateOrder;
  final ValueChanged<LaundryOrder> onOpenReceipt;
  final ValueChanged<String> onShowSnackBar;

  const PelangganBerandaTab({
    super.key,
    required this.orders,
    required this.isDesktop,
    required this.customerName,
    required this.pulseAnimation,
    required this.onOpenCreateOrder,
    required this.onOpenReceipt,
    required this.onShowSnackBar,
  });

  int _statusToStepIndex(OrderStatus status) {
    switch (status) {
      case OrderStatus.diterima:
        return 0;
      case OrderStatus.dicuci:
        return 1;
      case OrderStatus.disetrika:
        return 2;
      case OrderStatus.selesai:
        return 3;
    }
  }

  String _heroStatusBadgeText(LaundryOrder order) {
    if (order.isPickedUp) return 'Sudah Diambil';
    switch (order.status) {
      case OrderStatus.diterima:
        return 'Pesanan Diterima';
      case OrderStatus.dicuci:
        return 'Sedang Dicuci';
      case OrderStatus.disetrika:
        return 'Pengeringan & Setrika';
      case OrderStatus.selesai:
        return 'Siap Diambil';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeOrders = orders.where((o) => !o.isPickedUp).toList();
    final heroOrder = activeOrders.isNotEmpty
        ? activeOrders.first
        : (orders.isNotEmpty ? orders.first : null);
    final otherActiveOrders = activeOrders.length > 1
        ? activeOrders.sublist(1)
        : <LaundryOrder>[];

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pantau Cucian Anda',
                      style: TextStyle(
                        fontSize: isDesktop ? 22 : 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Status cucian diperbarui secara real-time oleh tim LaundryKu',
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              if (heroOrder != null) ...[
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: onOpenCreateOrder,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(isDesktop ? 'Pesan Laundry Baru' : 'Pesan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 16 : 12,
                      vertical: 11,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          if (heroOrder == null)
            _buildEmptyHeroCard()
          else
            _buildHeroOrderCard(heroOrder),
          if (otherActiveOrders.isNotEmpty) ...[
            const SizedBox(height: 22),
            const Text(
              'Pesanan Aktif Lainnya',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 12),
            ...otherActiveOrders.map(_buildSecondaryActiveCard),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildEmptyHeroCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 36 : 20,
        vertical: isDesktop ? 44 : 32,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFDBEAFE), width: 2),
            ),
            child: const Icon(
              Icons.local_laundry_service_rounded,
              size: 40,
              color: Color(0xFF2563EB),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Belum Ada Cucian Aktif',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: const Text(
              'Mulai pesan layanan laundry sekarang dan pantau progres cucianmu secara real-time di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: onOpenCreateOrder,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: const Text(
              'Pesan Laundry Sekarang',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroOrderCard(LaundryOrder order) {
    final isReadyOrDone = order.status == OrderStatus.selesai;
    final statusColor = isReadyOrDone
        ? const Color(0xFF10B981)
        : const Color(0xFFF59E0B);
    final statusSoftBg = isReadyOrDone
        ? const Color(0xFFD1FAE5)
        : const Color(0xFFFEF3C7);
    final currentStep = _statusToStepIndex(order.status);

    final stages = [
      TimelineStageData(title: 'Pesanan Diterima', subtitle: order.dateLabel),
      TimelineStageData(
        title: 'Proses Pencucian',
        subtitle: currentStep >= 1
            ? 'Sedang diproses di mesin cuci'
            : 'Menunggu antrean pencucian',
      ),
      TimelineStageData(
        title: 'Pengeringan & Penyetrikaan',
        subtitle: currentStep >= 2
            ? 'Sedang dikeringkan & disetrika uap'
            : 'Tahap berikutnya',
      ),
      TimelineStageData(
        title: 'Selesai & Siap Diambil',
        subtitle: currentStep >= 3
            ? 'Siap diambil di outlet LaundryKu'
            : 'Target: ${order.estimateLabel}',
      ),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_laundry_service_rounded,
                  color: Color(0xFF2563EB),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${order.code} • ${order.serviceName} • ${order.formattedQuantity}',
                      style: TextStyle(
                        fontSize: isDesktop ? 18 : 15,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.schedule_rounded,
                            size: 14,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Estimasi Selesai: ${order.estimateLabel}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (order.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: Color(0xFF2563EB),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.notes,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusSoftBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isReadyOrDone
                      ? Icons.check_circle_rounded
                      : Icons.autorenew_rounded,
                  size: 15,
                  color: statusColor,
                ),
                const SizedBox(width: 5),
                Text(
                  _heroStatusBadgeText(order),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Biaya Cucian',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatRupiah(order.totalPrice),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: order.isPaid
                          ? const Color(0xFFD1FAE5)
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.isPaid
                          ? 'Lunas (${order.paymentMethod})'
                          : 'Belum Lunas (${order.paymentMethod})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: order.isPaid
                            ? const Color(0xFF10B981)
                            : const Color(0xFFF59E0B),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Timeline Progres Cucian',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),
          Column(
            children: List.generate(stages.length, (index) {
              final stage = stages[index];
              final isCompleted =
                  index < currentStep ||
                  (index == currentStep && currentStep == 3);
              final isCurrent = index == currentStep && currentStep < 3;
              final isLast = index == stages.length - 1;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      _buildTimelineNode(
                        isCompleted: isCompleted,
                        isCurrent: isCurrent,
                      ),
                      if (!isLast)
                        Container(
                          width: 2.5,
                          height: 36,
                          color: isCompleted
                              ? const Color(0xFF2563EB)
                              : const Color(0xFFE2E8F0),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stage.title,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: (isCompleted || isCurrent)
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: (isCompleted || isCurrent)
                                        ? const Color(0xFF0F172A)
                                        : const Color(0xFF94A3B8),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  stage.subtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isCurrent
                                        ? const Color(0xFF2563EB)
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isCurrent) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFBFDBFE),
                                ),
                              ),
                              child: const Text(
                                'Tahap Aktif',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2563EB),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
          const Divider(height: 20, color: Color(0xFFE2E8F0)),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: () => onOpenReceipt(order),
                icon: const Icon(Icons.receipt_long_rounded, size: 17),
                label: const Text('Lihat Nota Digital'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final waText =
                      'Halo Outlet LaundryKu Balikpapan, saya $customerName ingin menanyakan progres pesanan ${order.code} (${order.serviceName}).';
                  await Clipboard.setData(ClipboardData(text: waText));
                  onShowSnackBar(
                    'Pesan WhatsApp ke Outlet Balikpapan (0812-5555-8899) tersalin!',
                  );
                },
                icon: const Icon(
                  Icons.chat_rounded,
                  size: 17,
                  color: Color(0xFF10B981),
                ),
                label: const Text(
                  'Hubungi Outlet (WhatsApp)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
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
    );
  }

  Widget _buildTimelineNode({
    required bool isCompleted,
    required bool isCurrent,
  }) {
    if (isCompleted) {
      return Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: Color(0xFF10B981),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check_rounded, color: Colors.white, size: 17),
      );
    }

    if (isCurrent) {
      return AnimatedBuilder(
        animation: pulseAnimation,
        builder: (context, _) {
          final haloScale = 1.0 + (pulseAnimation.value * 0.25);
          return SizedBox(
            width: 28,
            height: 28,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scale: haloScale,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: Color(0x332563EB),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
      ),
    );
  }

  Widget _buildSecondaryActiveCard(LaundryOrder order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              order.code,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2563EB),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${order.serviceName} (${order.formattedQuantity})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  '${order.status.label} • ${formatRupiah(order.totalPrice)}',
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
          TextButton(
            onPressed: () => onOpenReceipt(order),
            child: const Text(
              'Lihat Nota',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2563EB),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
