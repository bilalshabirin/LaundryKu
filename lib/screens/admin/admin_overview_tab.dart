import 'package:flutter/material.dart';

import '../../data/laundry_store.dart';
import '../../models/laundry_models.dart';
import '../../widgets/receipt_modal.dart';

class AdminOverviewTab extends StatelessWidget {
  final VoidCallback onNavigateToOrders;

  const AdminOverviewTab({super.key, required this.onNavigateToOrders});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LaundryStore.instance,
      builder: (context, _) {
        final store = LaundryStore.instance;
        final recentOrders = store.orders.take(4).toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final bool isDesktop = constraints.maxWidth >= 700;

            return ListView(
              padding: EdgeInsets.all(isDesktop ? 24 : 16),
              children: [
                // 4 Kartu KPI Sejajar (4 kolom di Web, 2x2 Grid di HP)
                _buildKpiSection(store, isDesktop),
                const SizedBox(height: 20),

                // Grafik Batang Pendapatan 7 Hari Terakhir
                _buildRevenueChartCard(store),
                const SizedBox(height: 20),

                // Daftar / Tabel Pesanan Terbaru
                _buildRecentOrdersCard(context, recentOrders, isDesktop),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildKpiSection(LaundryStore store, bool isDesktop) {
    final kpis = [
      _KpiItem(
        title: 'Pesanan Hari Ini',
        value: '${store.todayOrdersCount}',
        subtitle: '+12% dari kemarin',
        icon: Icons.shopping_bag_rounded,
        accentColor: const Color(0xFF2563EB),
        bgColor: const Color(0xFFEFF6FF),
      ),
      _KpiItem(
        title: 'Sedang Diproses',
        value: '${store.processingOrdersCount}',
        subtitle: 'Diterima, Dicuci & Setrika',
        icon: Icons.autorenew_rounded,
        accentColor: const Color(0xFFD97706),
        bgColor: const Color(0xFFFEF3C7),
      ),
      _KpiItem(
        title: 'Siap Diambil',
        value: '${store.readyToPickUpCount}',
        subtitle: 'Cucian selesai & rapi',
        icon: Icons.check_circle_rounded,
        accentColor: const Color(0xFF059669),
        bgColor: const Color(0xFFD1FAE5),
      ),
      _KpiItem(
        title: 'Pendapatan Hari Ini',
        value: formatRupiah(store.todayRevenue),
        subtitle: 'Transaksi berstatus Lunas',
        icon: Icons.payments_rounded,
        accentColor: const Color(0xFF1D4ED8),
        bgColor: const Color(0xFFDBEAFE),
      ),
    ];

    if (isDesktop) {
      return Row(
        children: kpis
            .map(
              (item) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: item == kpis.last ? 0 : 14),
                  child: _KpiCardWidget(item: item),
                ),
              ),
            )
            .toList(),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _KpiCardWidget(item: kpis[0])),
            const SizedBox(width: 12),
            Expanded(child: _KpiCardWidget(item: kpis[1])),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _KpiCardWidget(item: kpis[2])),
            const SizedBox(width: 12),
            Expanded(child: _KpiCardWidget(item: kpis[3])),
          ],
        ),
      ],
    );
  }

  Widget _buildRevenueChartCard(LaundryStore store) {
    final points = store.weeklyRevenueChart;
    final int maxAmount = points.fold<int>(
      1,
      (prev, e) => e.amount > prev ? e.amount : prev,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Grafik Pendapatan 7 Hari Terakhir',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Performa pemasukan harian usaha LaundryKu',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1FAE5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '+14.5% Minggu Ini',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF059669),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 175,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: points.map((point) {
                final double ratio = (point.amount / maxAmount).clamp(
                  0.15,
                  1.0,
                );
                final bool isToday = point.dayLabel == 'Min';
                final String shortAmount = '${(point.amount / 1000).round()}rb';

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          shortAmount,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isToday
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isToday
                                ? const Color(0xFF1D4ED8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Flexible(
                          child: FractionallySizedBox(
                            heightFactor: ratio,
                            child: Container(
                              width: double.infinity,
                              constraints: const BoxConstraints(maxWidth: 38),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: isToday
                                      ? const [
                                          Color(0xFF1D4ED8),
                                          Color(0xFF3B82F6),
                                        ]
                                      : const [
                                          Color(0xFF93C5FD),
                                          Color(0xFFBFDBFE),
                                        ],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          point.dayLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isToday
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: isToday
                                ? const Color(0xFF1D4ED8)
                                : const Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentOrdersCard(
    BuildContext context,
    List<LaundryOrder> recentOrders,
    bool isDesktop,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pesanan Terbaru',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              TextButton.icon(
                onPressed: onNavigateToOrders,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text('Lihat Semua'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...recentOrders.map(
            (order) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.customerName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${order.serviceName} • ${order.formattedQuantity} • ${formatRupiah(order.totalPrice)}',
                          style: const TextStyle(
                            fontSize: 12,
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
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () => showReceiptModal(context, order),
                        child: const Text(
                          'Lihat Detail / Nota',
                          style: TextStyle(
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
          ),
        ],
      ),
    );
  }
}

class _KpiItem {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color bgColor;

  const _KpiItem({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.bgColor,
  });
}

class _KpiCardWidget extends StatelessWidget {
  final _KpiItem item;

  const _KpiCardWidget({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: item.bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: item.accentColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            item.value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.subtitle,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
