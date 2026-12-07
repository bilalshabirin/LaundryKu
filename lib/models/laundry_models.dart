import 'package:flutter/material.dart';

String formatRupiah(int amount) {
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

enum OrderStatus { diterima, dicuci, disetrika, selesai }

extension OrderStatusExt on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.diterima:
        return 'Diterima';
      case OrderStatus.dicuci:
        return 'Dicuci';
      case OrderStatus.disetrika:
        return 'Disetrika';
      case OrderStatus.selesai:
        return 'Selesai';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.diterima:
        return const Color(0xFF0284C7);
      case OrderStatus.dicuci:
        return const Color(0xFF2563EB);
      case OrderStatus.disetrika:
        return const Color(0xFFD97706);
      case OrderStatus.selesai:
        return const Color(0xFF059669);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case OrderStatus.diterima:
        return const Color(0xFFE0F2FE);
      case OrderStatus.dicuci:
        return const Color(0xFFDBEAFE);
      case OrderStatus.disetrika:
        return const Color(0xFFFEF3C7);
      case OrderStatus.selesai:
        return const Color(0xFFD1FAE5);
    }
  }

  OrderStatus? get nextStatus {
    switch (this) {
      case OrderStatus.diterima:
        return OrderStatus.dicuci;
      case OrderStatus.dicuci:
        return OrderStatus.disetrika;
      case OrderStatus.disetrika:
        return OrderStatus.selesai;
      case OrderStatus.selesai:
        return null;
    }
  }
}

class LaundryServicePackage {
  final String id;
  final String name;
  final int price;
  final String unit;
  final String durationEstimate;

  const LaundryServicePackage({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    this.durationEstimate = '24 Jam',
  });

  LaundryServicePackage copyWith({
    String? name,
    int? price,
    String? unit,
    String? durationEstimate,
  }) {
    return LaundryServicePackage(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      durationEstimate: durationEstimate ?? this.durationEstimate,
    );
  }
}

class LaundryOrder {
  final String code;
  final String customerName;
  final String customerPhone;
  final String serviceName;
  final double quantity;
  final String unit;
  final int unitPrice;
  final OrderStatus status;
  final bool isPaid;
  final String paymentMethod;
  final String dateLabel;
  final String estimateLabel;
  final bool isPickedUp;
  final String parfum;
  final String notes;

  const LaundryOrder({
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

  LaundryOrder copyWith({
    OrderStatus? status,
    bool? isPaid,
    String? paymentMethod,
    String? estimateLabel,
    bool? isPickedUp,
    String? parfum,
    String? notes,
  }) {
    return LaundryOrder(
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
      estimateLabel: estimateLabel ?? this.estimateLabel,
      isPickedUp: isPickedUp ?? this.isPickedUp,
      parfum: parfum ?? this.parfum,
      notes: notes ?? this.notes,
    );
  }
}

class CustomerItem {
  final String id;
  final String name;
  final String whatsapp;
  final String address;
  final int totalOrders;

  const CustomerItem({
    required this.id,
    required this.name,
    required this.whatsapp,
    required this.address,
    required this.totalOrders,
  });

  CustomerItem copyWith({
    String? name,
    String? whatsapp,
    String? address,
    int? totalOrders,
  }) {
    return CustomerItem(
      id: id,
      name: name ?? this.name,
      whatsapp: whatsapp ?? this.whatsapp,
      address: address ?? this.address,
      totalOrders: totalOrders ?? this.totalOrders,
    );
  }
}

class CashierAccount {
  final String id;
  final String name;
  final String username;
  final String shift;
  final bool isActive;

  const CashierAccount({
    required this.id,
    required this.name,
    required this.username,
    required this.shift,
    required this.isActive,
  });

  CashierAccount copyWith({
    String? name,
    String? username,
    String? shift,
    bool? isActive,
  }) {
    return CashierAccount(
      id: id,
      name: name ?? this.name,
      username: username ?? this.username,
      shift: shift ?? this.shift,
      isActive: isActive ?? this.isActive,
    );
  }
}

class ExpenseRecord {
  final String id;
  final String title;
  final String category;
  final int amount;
  final String dateLabel;

  const ExpenseRecord({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.dateLabel,
  });
}

class DailyRevenuePoint {
  final String dayLabel;
  final int amount;

  const DailyRevenuePoint({required this.dayLabel, required this.amount});
}
