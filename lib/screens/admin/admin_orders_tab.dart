import 'package:flutter/material.dart';

import '../../data/laundry_store.dart';
import '../../models/laundry_models.dart';
import '../../widgets/receipt_modal.dart';

class AdminOrdersTab extends StatefulWidget {
  const AdminOrdersTab({super.key});

  @override
  State<AdminOrdersTab> createState() => _AdminOrdersTabState();
}

class _AdminOrdersTabState extends State<AdminOrdersTab> {
  final TextEditingController _searchController = TextEditingController();
  OrderStatus? _selectedFilter; // null = Semua

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddOrderModal(BuildContext context) {
    final store = LaundryStore.instance;
    if (store.services.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan paket layanan terlebih dahulu!'),
        ),
      );
      return;
    }

    CustomerItem selectedCustomer = store.customers.first;
    LaundryServicePackage selectedService = store.services.first;
    final TextEditingController qtyController = TextEditingController(
      text: '3',
    );
    String paymentMethod = 'Tunai';
    bool isPaid = true;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final double qty =
                double.tryParse(qtyController.text.replaceAll(',', '.')) ?? 0;
            final int estimatedTotal = (qty * selectedService.price).round();

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 440),
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Tambah Pesanan Baru',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Data pelanggan & paket layanan terhubung langsung dengan sistem.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Pilih Pelanggan
                      DropdownButtonFormField<CustomerItem>(
                        initialValue: selectedCustomer,
                        decoration: const InputDecoration(
                          labelText: 'Pilih Pelanggan',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        items: store.customers
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text('${c.name} (${c.whatsapp})'),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => selectedCustomer = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),

                      // Pilih Paket Layanan
                      DropdownButtonFormField<LaundryServicePackage>(
                        initialValue: selectedService,
                        decoration: const InputDecoration(
                          labelText: 'Paket Layanan',
                          prefixIcon: Icon(
                            Icons.local_laundry_service_outlined,
                          ),
                        ),
                        items: store.services
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(
                                  '${s.name} (${formatRupiah(s.price)}/${s.unit})',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => selectedService = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),

                      // Input Berat / Jumlah
                      TextField(
                        controller: qtyController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setModalState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Jumlah / Berat (${selectedService.unit})',
                          prefixIcon: const Icon(Icons.scale_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Metode Pembayaran
                      DropdownButtonFormField<String>(
                        initialValue: paymentMethod,
                        decoration: const InputDecoration(
                          labelText: 'Metode Pembayaran',
                          prefixIcon: Icon(Icons.payment_rounded),
                        ),
                        items: const ['Tunai', 'Transfer', 'QRIS']
                            .map(
                              (m) => DropdownMenuItem(value: m, child: Text(m)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => paymentMethod = val);
                          }
                        },
                      ),
                      const SizedBox(height: 8),

                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Status Pembayaran Lunas',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        value: isPaid,
                        activeThumbColor: const Color(0xFF2563EB),
                        onChanged: (val) => setModalState(() => isPaid = val),
                      ),

                      // Kotak Total Biaya Otomatis
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Biaya:',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                            Text(
                              formatRupiah(estimatedTotal),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1D4ED8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Batal'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: qty <= 0
                                  ? null
                                  : () {
                                      store.addOrder(
                                        customerName: selectedCustomer.name,
                                        customerPhone:
                                            selectedCustomer.whatsapp,
                                        service: selectedService,
                                        quantity: qty,
                                        isPaid: isPaid,
                                        paymentMethod: paymentMethod,
                                      );
                                      Navigator.pop(ctx);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Pesanan baru berhasil ditambahkan!',
                                          ),
                                          backgroundColor: Color(0xFF2563EB),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Simpan Pesanan'),
                            ),
                          ),
                        ],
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LaundryStore.instance,
      builder: (context, _) {
        final store = LaundryStore.instance;
        final query = _searchController.text.toLowerCase().trim();

        final filteredOrders = store.orders.where((order) {
          final matchesStatus =
              _selectedFilter == null || order.status == _selectedFilter;
          final matchesQuery =
              query.isEmpty ||
              order.code.toLowerCase().contains(query) ||
              order.customerName.toLowerCase().contains(query) ||
              order.serviceName.toLowerCase().contains(query);
          return matchesStatus && matchesQuery;
        }).toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final bool isDesktop = constraints.maxWidth >= 700;

            return Column(
              children: [
                // Bar Pencarian, Filter Status & Tombol Tambah Pesanan
                Container(
                  padding: EdgeInsets.fromLTRB(
                    isDesktop ? 24 : 16,
                    16,
                    isDesktop ? 24 : 16,
                    12,
                  ),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isDesktop)
                        Row(
                          children: [
                            Expanded(child: _buildSearchField()),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: () => _openAddOrderModal(context),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Tambah Pesanan Baru'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _buildSearchField(),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: () => _openAddOrderModal(context),
                          icon: const Icon(Icons.add_rounded, size: 19),
                          label: const Text('Tambah Pesanan Baru'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChipItem(
                              label: 'Semua (${store.orders.length})',
                              isSelected: _selectedFilter == null,
                              onTap: () =>
                                  setState(() => _selectedFilter = null),
                            ),
                            ...OrderStatus.values.map((status) {
                              final count = store.orders
                                  .where((o) => o.status == status)
                                  .length;
                              return _FilterChipItem(
                                label: '${status.label} ($count)',
                                isSelected: _selectedFilter == status,
                                onTap: () =>
                                    setState(() => _selectedFilter = status),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Daftar Kartu Pesanan
                Expanded(
                  child: filteredOrders.isEmpty
                      ? const Center(
                          child: Text(
                            'Tidak ada pesanan yang sesuai filter.',
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.all(isDesktop ? 24 : 16),
                          itemCount: filteredOrders.length,
                          itemBuilder: (context, index) {
                            final order = filteredOrders[index];
                            return _OrderManagementCard(order: order);
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: const InputDecoration(
        hintText: 'Cari nomor pesanan (#LK0012) atau nama pelanggan...',
        prefixIcon: Icon(Icons.search_rounded),
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: const Color(0xFF2563EB),
        backgroundColor: const Color(0xFFF1F5F9),
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: isSelected ? Colors.white : const Color(0xFF475569),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected
                ? const Color(0xFF2563EB)
                : const Color(0xFFE2E8F0),
          ),
        ),
      ),
    );
  }
}

class _OrderManagementCard extends StatelessWidget {
  final LaundryOrder order;

  const _OrderManagementCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final nextStatus = order.status.nextStatus;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.code,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D4ED8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: order.status.backgroundColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status.label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: order.status.color,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: order.isPaid
                      ? const Color(0xFFD1FAE5)
                      : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  order.isPaid ? 'Lunas' : 'Belum Lunas',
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
          const SizedBox(height: 12),
          Row(
            children: [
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
                    const SizedBox(height: 3),
                    Text(
                      '${order.serviceName} (${order.formattedQuantity}) • ${order.dateLabel}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                formatRupiah(order.totalPrice),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1D4ED8),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFE2E8F0)),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: [
              if (nextStatus != null)
                ElevatedButton.icon(
                  onPressed: () {
                    LaundryStore.instance.updateOrderStatus(
                      order.code,
                      nextStatus,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Status ${order.code} diperbarui menjadi "${nextStatus.label}"',
                        ),
                        backgroundColor: const Color(0xFF2563EB),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: const Icon(Icons.fast_forward_rounded, size: 17),
                  label: Text('Lanjut ke: ${nextStatus.label}'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: Color(0xFF059669),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Proses Cucian Selesai',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ],
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () => showReceiptModal(context, order),
                icon: const Icon(Icons.receipt_long_rounded, size: 17),
                label: const Text('Lihat Nota Transaksi'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1D4ED8),
                  side: const BorderSide(color: Color(0xFF93C5FD)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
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
}
