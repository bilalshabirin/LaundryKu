import 'package:flutter/material.dart';

import '../../models/laundry_models.dart';

class PelangganLayananTab extends StatelessWidget {
  final List<LaundryServicePackage> catalog;
  final LaundryServicePackage activePackage;
  final double estimatedWeight;
  final bool isDesktop;
  final ValueChanged<LaundryServicePackage> onSelectPackage;
  final ValueChanged<double> onChangeWeight;
  final void Function(LaundryServicePackage pkg, double qty) onOrderPackage;

  const PelangganLayananTab({
    super.key,
    required this.catalog,
    required this.activePackage,
    required this.estimatedWeight,
    required this.isDesktop,
    required this.onSelectPackage,
    required this.onChangeWeight,
    required this.onOrderPackage,
  });

  int _parseHours(String durationEstimate) {
    final match = RegExp(r'(\d+)').firstMatch(durationEstimate);
    final numVal = match != null ? (int.tryParse(match.group(1)!) ?? 24) : 24;
    if (durationEstimate.toLowerCase().contains('hari')) {
      return numVal * 24;
    }
    return numVal;
  }

  String _calculateEstimatedFinishText(String durationEstimate) {
    final hours = _parseHours(durationEstimate);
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

  String _serviceShortDescription(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('komplit')) {
      return 'Cuci bersih, pengeringan, setrika uap & lipat rapi';
    }
    if (lower.contains('kering')) {
      return 'Cuci bersih, pengeringan mesin & lipat tanpa setrika';
    }
    if (lower.contains('express')) {
      return 'Layanan kilat prioritas selesai dalam hitungan jam';
    }
    if (lower.contains('setrika')) {
      return 'Setrika uap licin, rapi, harum & siap masuk lemari';
    }
    if (lower.contains('bedcover')) {
      return 'Pencucian khusus bedcover, selimut & sprei ukuran besar';
    }
    return 'Perawatan pakaian higienis, wangi & tepat waktu';
  }

  ({IconData icon, Color fg, Color bg}) _serviceVisualStyle(int index) {
    switch (index % 5) {
      case 0:
        return (
          icon: Icons.local_laundry_service_rounded,
          fg: const Color(0xFF2563EB),
          bg: const Color(0xFFEFF6FF),
        );
      case 1:
        return (
          icon: Icons.air_rounded,
          fg: const Color(0xFF0891B2),
          bg: const Color(0xFFECFEFF),
        );
      case 2:
        return (
          icon: Icons.bolt_rounded,
          fg: const Color(0xFFD97706),
          bg: const Color(0xFFFEF3C7),
        );
      case 3:
        return (
          icon: Icons.iron_rounded,
          fg: const Color(0xFF059669),
          bg: const Color(0xFFECFDF5),
        );
      default:
        return (
          icon: Icons.bed_rounded,
          fg: const Color(0xFF4F46E5),
          bg: const Color(0xFFEEF2FF),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = activePackage.unit == 'pcs' ? 1.0 : 0.5;
    final estimatedTotal = (estimatedWeight * activePackage.price).round();
    final weightDisplay = estimatedWeight % 1 == 0
        ? '${estimatedWeight.toInt()} ${activePackage.unit}'
        : '${estimatedWeight.toStringAsFixed(1)} ${activePackage.unit}';

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Katalog Layanan & Simulasi Harga',
            style: TextStyle(
              fontSize: isDesktop ? 22 : 18,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Daftar harga resmi LaundryKu dan kalkulator perkiraan biaya sebelum memesan',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 18),

          // Kalkulator Simulasi Hitung Biaya
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(isDesktop ? 22 : 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x262563EB),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.calculate_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Simulasi Hitung Biaya Laundry',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Pilih Paket Layanan:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFDBEAFE),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: catalog.map((pkg) {
                    final isSelected = pkg.id == activePackage.id;
                    return InkWell(
                      onTap: () => onSelectPackage(pkg),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFFFFFFF)
                              : Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFFFFFFF)
                                : Colors.white.withValues(alpha: 0.42),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isSelected) ...[
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 15,
                                color: Color(0xFF2563EB),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: Text(
                                '${pkg.name} (${formatRupiah(pkg.price)}/${pkg.unit})',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? const Color(0xFF1E3A8A)
                                      : const Color(0xFFFFFFFF),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, boxConstraints) {
                    final isNarrow = boxConstraints.maxWidth < 400;

                    final stepperWidget = Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisSize: isNarrow
                            ? MainAxisSize.max
                            : MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _stepperBtn(
                            icon: Icons.remove_rounded,
                            onTap: () => onChangeWeight(-step),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              weightDisplay,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          _stepperBtn(
                            icon: Icons.add_rounded,
                            onTap: () => onChangeWeight(step),
                          ),
                        ],
                      ),
                    );

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isNarrow) ...[
                            const Text(
                              'Perkiraan Berat / Jumlah',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF334155),
                              ),
                            ),
                            const SizedBox(height: 8),
                            stepperWidget,
                          ] else
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Perkiraan Berat / Jumlah',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF334155),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                stepperWidget,
                              ],
                            ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                          ),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Estimasi Total Biaya',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                formatRupiah(estimatedTotal),
                                style: TextStyle(
                                  fontSize: isNarrow ? 18.5 : 21,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF2563EB),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Estimasi Selesai',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _calculateEstimatedFinishText(
                                    activePackage.durationEstimate,
                                  ),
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
                    );
                  },
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () =>
                        onOrderPackage(activePackage, estimatedWeight),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1E3A8A),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Pesan Paket Ini Sekarang',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          const Text(
            'Daftar Harga Layanan LaundryKu',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          if (isDesktop)
            _buildDesktopServiceTwoColumnList()
          else
            Column(
              children: List.generate(catalog.length, (index) {
                final item = catalog[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildCompactServiceCard(
                    item: item,
                    index: index,
                    isSelected: item.id == activePackage.id,
                  ),
                );
              }),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDesktopServiceTwoColumnList() {
    final rows = <Widget>[];
    for (int i = 0; i < catalog.length; i += 2) {
      final firstItem = catalog[i];
      final hasSecond = i + 1 < catalog.length;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildCompactServiceCard(
                    item: firstItem,
                    index: i,
                    isSelected: firstItem.id == activePackage.id,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: hasSecond
                      ? _buildCompactServiceCard(
                          item: catalog[i + 1],
                          index: i + 1,
                          isSelected: catalog[i + 1].id == activePackage.id,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildCompactServiceCard({
    required LaundryServicePackage item,
    required int index,
    required bool isSelected,
  }) {
    final style = _serviceVisualStyle(index);

    return InkWell(
      onTap: () => onSelectPackage(item),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF2563EB)
                : const Color(0xFFE2E8F0),
            width: isSelected ? 1.6 : 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x060F172A),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: style.bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(style.icon, size: 22, color: style.fg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _serviceShortDescription(item.name),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF64748B),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 11,
                          color: Color(0xFF475569),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Est. ${item.durationEstimate}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  formatRupiah(item.price),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2563EB),
                  ),
                ),
                Text(
                  'per ${item.unit}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 30,
                  child: ElevatedButton(
                    onPressed: () =>
                        onOrderPackage(item, item.unit == 'pcs' ? 1.0 : 3.0),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEFF6FF),
                      foregroundColor: const Color(0xFF2563EB),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                        side: const BorderSide(color: Color(0xFFBFDBFE)),
                      ),
                    ),
                    child: const Text(
                      'Pesan',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepperBtn({required IconData icon, required VoidCallback onTap}) {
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
}
