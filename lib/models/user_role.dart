enum UserRole { admin, kasir, pelanggan }

extension UserRoleExtension on UserRole {
  String get label {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.kasir:
        return 'Kasir';
      case UserRole.pelanggan:
        return 'Pelanggan';
    }
  }

  String get accessDescription {
    switch (this) {
      case UserRole.admin:
        return 'Kelola operasional laundry, akun karyawan, harga layanan, dan laporan keuangan.';
      case UserRole.kasir:
        return 'Catat pesanan pelanggan, hitung biaya cucian, proses pembayaran, dan cetak nota.';
      case UserRole.pelanggan:
        return 'Pantau status cucian secara real-time, estimasi selesai, dan riwayat transaksi.';
    }
  }

  String get inputPlaceholder {
    switch (this) {
      case UserRole.admin:
        return 'admin@laundryku.id atau username';
      case UserRole.kasir:
        return 'kasir@laundryku.id atau 0812xxxx';
      case UserRole.pelanggan:
        return '0812xxxx atau email pelanggan';
    }
  }

  String get demoIdentifier {
    switch (this) {
      case UserRole.admin:
        return 'admin@laundryku.id';
      case UserRole.kasir:
        return 'kasir.andi@laundryku.id';
      case UserRole.pelanggan:
        return '081234567890';
    }
  }

  String get demoPassword {
    switch (this) {
      case UserRole.admin:
        return 'Admin123!';
      case UserRole.kasir:
        return 'Kasir123!';
      case UserRole.pelanggan:
        return 'Pelanggan123!';
    }
  }

  String resolveDisplayName(String rawInput) {
    final cleaned = rawInput.trim();
    final lower = cleaned.toLowerCase();

    if (lower == 'admin@laundryku.id' || lower == 'admin') {
      return 'Admin LaundryKu';
    }
    if (lower == 'kasir.andi@laundryku.id' || lower == 'andi') {
      return 'Andi Pratama';
    }
    if (cleaned == '081234567890') {
      return 'Budi Santoso';
    }

    // Jika input hanya berupa angka (misal "12" atau nomor HP)
    if (RegExp(r'^[0-9]+$').hasMatch(cleaned)) {
      switch (this) {
        case UserRole.admin:
          return 'Admin LaundryKu';
        case UserRole.kasir:
          return 'Andi (Kasir)';
        case UserRole.pelanggan:
          return 'Pelanggan #$cleaned';
      }
    }

    // Jika format email, ambil bagian sebelum '@' lalu rapikan huruf kapitalnya
    String baseName = cleaned.contains('@')
        ? cleaned.split('@').first
        : cleaned;
    baseName = baseName.replaceAll(RegExp(r'[._-]+'), ' ').trim();
    if (baseName.isEmpty) return label;

    return baseName
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
