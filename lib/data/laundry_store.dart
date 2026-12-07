import 'package:flutter/foundation.dart';

import '../models/laundry_models.dart';

class LaundryStore extends ChangeNotifier {
  LaundryStore._internal() {
    _seedInitialData();
  }

  static final LaundryStore instance = LaundryStore._internal();

  final List<LaundryServicePackage> _services = [];
  final List<CustomerItem> _customers = [];
  final List<CashierAccount> _cashiers = [];
  final List<LaundryOrder> _orders = [];
  final List<ExpenseRecord> _expenses = [];

  List<LaundryServicePackage> get services => List.unmodifiable(_services);
  List<CustomerItem> get customers => List.unmodifiable(_customers);
  List<CashierAccount> get cashiers => List.unmodifiable(_cashiers);
  List<LaundryOrder> get orders => List.unmodifiable(_orders);
  List<ExpenseRecord> get expenses => List.unmodifiable(_expenses);

  // Statistik KPI Hari Ini (sinkron otomatis dengan daftar pesanan)
  int get todayOrdersCount => _orders.length;

  int get processingOrdersCount => _orders
      .where(
        (o) =>
            o.status == OrderStatus.diterima ||
            o.status == OrderStatus.dicuci ||
            o.status == OrderStatus.disetrika,
      )
      .length;

  int get readyToPickUpCount => _orders
      .where((o) => o.status == OrderStatus.selesai && !o.isPickedUp)
      .length;

  int get todayRevenue => _orders
      .where((o) => o.isPaid)
      .fold<int>(0, (sum, item) => sum + item.totalPrice);

  // Rekap Keuangan Bulanan (Rp 4.050.000 periode sebelumnya + pendapatan hari ini)
  static const int _previousDaysRevenue = 4050000;

  int get totalMonthlyIncome => _previousDaysRevenue + todayRevenue;

  int get totalMonthlyExpense =>
      _expenses.fold<int>(0, (sum, item) => sum + item.amount);

  int get netProfit => totalMonthlyIncome - totalMonthlyExpense;

  List<DailyRevenuePoint> get weeklyRevenueChart => [
    const DailyRevenuePoint(dayLabel: 'Sen', amount: 520000),
    const DailyRevenuePoint(dayLabel: 'Sel', amount: 480000),
    const DailyRevenuePoint(dayLabel: 'Rab', amount: 640000),
    const DailyRevenuePoint(dayLabel: 'Kam', amount: 590000),
    const DailyRevenuePoint(dayLabel: 'Jum', amount: 780000),
    const DailyRevenuePoint(dayLabel: 'Sab', amount: 860000),
    DailyRevenuePoint(dayLabel: 'Min', amount: todayRevenue),
  ];

  void _seedInitialData() {
    _services.addAll([
      const LaundryServicePackage(
        id: 'SRV-1',
        name: 'Cuci Komplit',
        price: 7000,
        unit: 'kg',
        durationEstimate: '2 Hari',
      ),
      const LaundryServicePackage(
        id: 'SRV-2',
        name: 'Cuci Kering',
        price: 5000,
        unit: 'kg',
        durationEstimate: '1 Hari',
      ),
      const LaundryServicePackage(
        id: 'SRV-3',
        name: 'Express 6 Jam',
        price: 12000,
        unit: 'kg',
        durationEstimate: '6 Jam',
      ),
      const LaundryServicePackage(
        id: 'SRV-4',
        name: 'Setrika Saja',
        price: 4000,
        unit: 'kg',
        durationEstimate: '1 Hari',
      ),
      const LaundryServicePackage(
        id: 'SRV-5',
        name: 'Cuci Bedcover',
        price: 25000,
        unit: 'pcs',
        durationEstimate: '2 Hari',
      ),
    ]);

    _customers.addAll([
      const CustomerItem(
        id: 'CUST-1',
        name: 'Budi Santoso',
        whatsapp: '081234567890',
        address: 'Jl. Merdeka No. 14, Balikpapan',
        totalOrders: 8,
      ),
      const CustomerItem(
        id: 'CUST-2',
        name: 'Siti Rahayu',
        whatsapp: '081398765432',
        address: 'Perum Bukit Damai Blok C2',
        totalOrders: 6,
      ),
      const CustomerItem(
        id: 'CUST-3',
        name: 'Andi Pratama',
        whatsapp: '082110112222',
        address: 'Jl. Jenderal Sudirman No. 88',
        totalOrders: 5,
      ),
      const CustomerItem(
        id: 'CUST-4',
        name: 'Dewi Lestari',
        whatsapp: '085722223333',
        address: 'Jl. MT Haryono No. 21',
        totalOrders: 4,
      ),
      const CustomerItem(
        id: 'CUST-5',
        name: 'Rizky Ramadhan',
        whatsapp: '081277889900',
        address: 'Komplek Griya Asri No. 9',
        totalOrders: 3,
      ),
    ]);

    _cashiers.addAll([
      const CashierAccount(
        id: 'KSR-1',
        name: 'Andi Saputra',
        username: 'kasir.andi',
        shift: 'Pagi (08:00 - 15:00)',
        isActive: true,
      ),
      const CashierAccount(
        id: 'KSR-2',
        name: 'Nadia Putri',
        username: 'kasir.nadia',
        shift: 'Sore (15:00 - 22:00)',
        isActive: true,
      ),
      const CashierAccount(
        id: 'KSR-3',
        name: 'Reza Mahendra',
        username: 'kasir.reza',
        shift: 'Cadangan / Akhir Pekan',
        isActive: false,
      ),
    ]);

    // 12 pesanan hari ini (5 Diproses, 4 Siap Diambil, Total Lunas = Rp 450.000)
    _orders.addAll([
      const LaundryOrder(
        code: '#LK0012',
        customerName: 'Budi Santoso',
        customerPhone: '081234567890',
        serviceName: 'Cuci Komplit',
        quantity: 5.0,
        unit: 'kg',
        unitPrice: 7000,
        status: OrderStatus.dicuci,
        isPaid: true,
        paymentMethod: 'Tunai',
        dateLabel: 'Hari Ini, 09:30',
        estimateLabel: 'Besok, 15:00',
      ),
      const LaundryOrder(
        code: '#LK0011',
        customerName: 'Siti Rahayu',
        customerPhone: '081398765432',
        serviceName: 'Express 6 Jam',
        quantity: 4.0,
        unit: 'kg',
        unitPrice: 12000,
        status: OrderStatus.disetrika,
        isPaid: true,
        paymentMethod: 'QRIS',
        dateLabel: 'Hari Ini, 09:00',
        estimateLabel: 'Hari Ini, 15:00',
      ),
      const LaundryOrder(
        code: '#LK0010',
        customerName: 'Andi Pratama',
        customerPhone: '082110112222',
        serviceName: 'Cuci Kering',
        quantity: 5.0,
        unit: 'kg',
        unitPrice: 5000,
        status: OrderStatus.selesai,
        isPaid: true,
        paymentMethod: 'Transfer',
        dateLabel: 'Hari Ini, 08:15',
        estimateLabel: 'Siap Diambil',
      ),
      const LaundryOrder(
        code: '#LK0009',
        customerName: 'Dewi Lestari',
        customerPhone: '085722223333',
        serviceName: 'Cuci Bedcover',
        quantity: 2.0,
        unit: 'pcs',
        unitPrice: 25000,
        status: OrderStatus.diterima,
        isPaid: false,
        paymentMethod: 'Tunai',
        dateLabel: 'Hari Ini, 10:15',
        estimateLabel: 'Besok, 17:00',
      ),
      const LaundryOrder(
        code: '#LK0008',
        customerName: 'Rizky Ramadhan',
        customerPhone: '081277889900',
        serviceName: 'Cuci Komplit',
        quantity: 6.0,
        unit: 'kg',
        unitPrice: 7000,
        status: OrderStatus.dicuci,
        isPaid: true,
        paymentMethod: 'QRIS',
        dateLabel: 'Hari Ini, 08:45',
        estimateLabel: 'Besok, 14:00',
      ),
      const LaundryOrder(
        code: '#LK0007',
        customerName: 'Nurul Hidayah',
        customerPhone: '081344556677',
        serviceName: 'Express 6 Jam',
        quantity: 4.0,
        unit: 'kg',
        unitPrice: 12000,
        status: OrderStatus.disetrika,
        isPaid: true,
        paymentMethod: 'Tunai',
        dateLabel: 'Hari Ini, 08:30',
        estimateLabel: 'Hari Ini, 14:30',
      ),
      const LaundryOrder(
        code: '#LK0006',
        customerName: 'Hendra Wijaya',
        customerPhone: '081299887766',
        serviceName: 'Cuci Komplit',
        quantity: 5.0,
        unit: 'kg',
        unitPrice: 7000,
        status: OrderStatus.selesai,
        isPaid: true,
        paymentMethod: 'Transfer',
        dateLabel: 'Hari Ini, 08:00',
        estimateLabel: 'Siap Diambil',
      ),
      const LaundryOrder(
        code: '#LK0005',
        customerName: 'Maya Sari',
        customerPhone: '085211223344',
        serviceName: 'Setrika Saja',
        quantity: 8.0,
        unit: 'kg',
        unitPrice: 4000,
        status: OrderStatus.selesai,
        isPaid: true,
        paymentMethod: 'Tunai',
        dateLabel: 'Hari Ini, 07:50',
        estimateLabel: 'Siap Diambil',
      ),
      const LaundryOrder(
        code: '#LK0004',
        customerName: 'Fajar Nugroho',
        customerPhone: '082233445566',
        serviceName: 'Cuci Bedcover',
        quantity: 2.0,
        unit: 'pcs',
        unitPrice: 25000,
        status: OrderStatus.selesai,
        isPaid: true,
        paymentMethod: 'QRIS',
        dateLabel: 'Hari Ini, 07:30',
        estimateLabel: 'Siap Diambil',
      ),
      const LaundryOrder(
        code: '#LK0003',
        customerName: 'Rina Kartika',
        customerPhone: '081355667788',
        serviceName: 'Cuci Komplit',
        quantity: 7.0,
        unit: 'kg',
        unitPrice: 7000,
        status: OrderStatus.selesai,
        isPaid: true,
        paymentMethod: 'Tunai',
        dateLabel: 'Hari Ini, 07:15',
        estimateLabel: 'Sudah Diambil',
        isPickedUp: true,
      ),
      const LaundryOrder(
        code: '#LK0002',
        customerName: 'Dimas Saputra',
        customerPhone: '081266778899',
        serviceName: 'Express 6 Jam',
        quantity: 4.0,
        unit: 'kg',
        unitPrice: 12000,
        status: OrderStatus.selesai,
        isPaid: true,
        paymentMethod: 'Transfer',
        dateLabel: 'Hari Ini, 07:05',
        estimateLabel: 'Sudah Diambil',
        isPickedUp: true,
      ),
      const LaundryOrder(
        code: '#LK0001',
        customerName: 'Tari Melati',
        customerPhone: '085677889900',
        serviceName: 'Setrika Saja',
        quantity: 9.5,
        unit: 'kg',
        unitPrice: 4000,
        status: OrderStatus.selesai,
        isPaid: true,
        paymentMethod: 'Tunai',
        dateLabel: 'Hari Ini, 07:00',
        estimateLabel: 'Sudah Diambil',
        isPickedUp: true,
      ),
    ]);

    _expenses.addAll([
      const ExpenseRecord(
        id: 'EXP-1',
        title: 'Deterjen Cair & Pewangi Premium (20 Liter)',
        category: 'Bahan Baku',
        amount: 450000,
        dateLabel: '25 Nov 2026',
      ),
      const ExpenseRecord(
        id: 'EXP-2',
        title: 'Tagihan Listrik & Air PDAM Bulanan',
        category: 'Utilitas',
        amount: 550000,
        dateLabel: '20 Nov 2026',
      ),
      const ExpenseRecord(
        id: 'EXP-3',
        title: 'Plastik Kemasan, Hanger & Label Nota',
        category: 'Perlengkapan',
        amount: 250000,
        dateLabel: '14 Nov 2026',
      ),
    ]);
  }

  // --- Aksi Manajemen Pesanan (Dipakai Pelanggan, Kasir & Admin) ---
  LaundryOrder addOrder({
    required String customerName,
    required String customerPhone,
    required LaundryServicePackage service,
    required double quantity,
    required bool isPaid,
    required String paymentMethod,
    String notes = '',
    String? estimateLabel,
  }) {
    int maxNum = _orders.length;
    for (final order in _orders) {
      final match = RegExp(r'(\d+)').firstMatch(order.code);
      if (match != null) {
        final numVal = int.tryParse(match.group(1)!) ?? 0;
        if (numVal > maxNum) maxNum = numVal;
      }
    }
    final code = '#LK${(maxNum + 1).toString().padLeft(4, '0')}';

    final createdOrder = LaundryOrder(
      code: code,
      customerName: customerName,
      customerPhone: customerPhone,
      serviceName: service.name,
      quantity: quantity,
      unit: service.unit,
      unitPrice: service.price,
      status: OrderStatus.diterima,
      isPaid: isPaid,
      paymentMethod: paymentMethod,
      dateLabel: 'Baru Saja',
      estimateLabel: estimateLabel ?? service.durationEstimate,
      notes: notes,
    );

    _orders.insert(0, createdOrder);

    // Tambah jumlah order pada pelanggan terkait jika terdaftar
    final custIdx = _customers.indexWhere(
      (c) => c.name.toLowerCase() == customerName.toLowerCase(),
    );
    if (custIdx != -1) {
      _customers[custIdx] = _customers[custIdx].copyWith(
        totalOrders: _customers[custIdx].totalOrders + 1,
      );
    }

    notifyListeners();
    return createdOrder;
  }

  void updateOrderStatus(String code, OrderStatus newStatus) {
    final index = _orders.indexWhere((o) => o.code == code);
    if (index == -1) return;
    _orders[index] = _orders[index].copyWith(
      status: newStatus,
      estimateLabel: newStatus == OrderStatus.selesai ? 'Siap Diambil' : null,
    );
    notifyListeners();
  }

  void markOrderAsPaid(String code) {
    final index = _orders.indexWhere((o) => o.code == code);
    if (index == -1) return;
    _orders[index] = _orders[index].copyWith(isPaid: true);
    notifyListeners();
  }

  // --- Aksi Kelola Layanan & Harga ---
  void addService({
    required String name,
    required int price,
    required String unit,
    required String durationEstimate,
  }) {
    _services.add(
      LaundryServicePackage(
        id: 'SRV-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        price: price,
        unit: unit,
        durationEstimate: durationEstimate,
      ),
    );
    notifyListeners();
  }

  void updateService(
    String id, {
    required String name,
    required int price,
    required String unit,
    required String durationEstimate,
  }) {
    final index = _services.indexWhere((s) => s.id == id);
    if (index == -1) return;
    _services[index] = _services[index].copyWith(
      name: name,
      price: price,
      unit: unit,
      durationEstimate: durationEstimate,
    );
    notifyListeners();
  }

  void deleteService(String id) {
    _services.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  // --- Aksi Pelanggan & Akun Kasir ---
  void addCustomer({
    required String name,
    required String whatsapp,
    required String address,
  }) {
    _customers.insert(
      0,
      CustomerItem(
        id: 'CUST-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        whatsapp: whatsapp,
        address: address,
        totalOrders: 0,
      ),
    );
    notifyListeners();
  }

  void addCashier({
    required String name,
    required String username,
    required String shift,
  }) {
    _cashiers.insert(
      0,
      CashierAccount(
        id: 'KSR-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        username: username,
        shift: shift,
        isActive: true,
      ),
    );
    notifyListeners();
  }

  void toggleCashierStatus(String id) {
    final index = _cashiers.indexWhere((c) => c.id == id);
    if (index == -1) return;
    _cashiers[index] = _cashiers[index].copyWith(
      isActive: !_cashiers[index].isActive,
    );
    notifyListeners();
  }

  void deleteCashier(String id) {
    _cashiers.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  // --- Aksi Laporan Pengeluaran ---
  void addExpense({
    required String title,
    required String category,
    required int amount,
  }) {
    _expenses.insert(
      0,
      ExpenseRecord(
        id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        category: category,
        amount: amount,
        dateLabel: 'Hari Ini',
      ),
    );
    notifyListeners();
  }
}
