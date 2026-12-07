import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../models/laundry_models.dart';
import 'balikpapan_map_picker.dart';

class PelangganNotificationData {
  final String id;
  final String title;
  final String timeLabel;
  final bool isUnread;

  const PelangganNotificationData({
    required this.id,
    required this.title,
    required this.timeLabel,
    this.isUnread = true,
  });

  PelangganNotificationData copyWith({bool? isUnread}) {
    return PelangganNotificationData(
      id: id,
      title: title,
      timeLabel: timeLabel,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}

class PelangganProfilTab extends StatelessWidget {
  final String profileName;
  final String profileEmail;
  final String profilePhone;
  final String profileBirthDate;
  final String profileAddress;
  final LatLng profileCoordinates;
  final Uint8List? profilePhotoBytes;
  final int totalOrdersCount;
  final int processingOrdersCount;
  final int totalTransactionAmount;
  final List<PelangganNotificationData> notifications;
  final bool isDesktop;
  final ValueChanged<Uint8List> onPhotoUpdated;
  final void Function({
    required String name,
    required String email,
    required String phone,
    required String birthDate,
    required String address,
    required LatLng coordinates,
  })
  onProfileUpdated;
  final VoidCallback onMarkAllNotificationsRead;
  final VoidCallback onLogout;
  final ValueChanged<String> onShowSnackBar;

  const PelangganProfilTab({
    super.key,
    required this.profileName,
    required this.profileEmail,
    required this.profilePhone,
    required this.profileBirthDate,
    required this.profileAddress,
    required this.profileCoordinates,
    required this.profilePhotoBytes,
    required this.totalOrdersCount,
    required this.processingOrdersCount,
    required this.totalTransactionAmount,
    required this.notifications,
    required this.isDesktop,
    required this.onPhotoUpdated,
    required this.onProfileUpdated,
    required this.onMarkAllNotificationsRead,
    required this.onLogout,
    required this.onShowSnackBar,
  });

  Future<void> _pickProfilePhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        onPhotoUpdated(bytes);
        onShowSnackBar('Foto profil berhasil diperbarui!');
      }
    } catch (_) {
      onShowSnackBar('Gagal memuat gambar dari perangkat.');
    }
  }

  void _showEditProfileModal(BuildContext context) {
    final nameCtrl = TextEditingController(text: profileName);
    final emailCtrl = TextEditingController(text: profileEmail);
    final phoneCtrl = TextEditingController(text: profilePhone);
    final birthCtrl = TextEditingController(text: profileBirthDate);
    final addrCtrl = TextEditingController(text: profileAddress);
    LatLng tempCoords = profileCoordinates;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 480,
                  maxHeight: MediaQuery.of(dialogCtx).size.height * 0.88,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 10, 10),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.manage_accounts_rounded,
                              color: Color(0xFF2563EB),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Edit Data Diri & Alamat',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(dialogCtx).pop(),
                            icon: const Icon(Icons.close_rounded, size: 20),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: nameCtrl,
                              decoration: InputDecoration(
                                labelText: 'Nama Lengkap',
                                prefixIcon: const Icon(
                                  Icons.person_outline_rounded,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: 'Email',
                                prefixIcon: const Icon(Icons.email_outlined),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText: 'Nomor WhatsApp',
                                prefixIcon: const Icon(
                                  Icons.phone_android_rounded,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: birthCtrl,
                              decoration: InputDecoration(
                                labelText: 'Tanggal Lahir',
                                prefixIcon: const Icon(Icons.cake_outlined),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Alamat Penjemputan',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () async {
                                    final mapRes =
                                        await showBalikpapanMapDialog(
                                          dialogCtx,
                                          initialLocation: tempCoords,
                                          initialAddress: addrCtrl.text,
                                        );
                                    if (mapRes != null) {
                                      setDialogState(() {
                                        tempCoords = mapRes.coordinates;
                                        addrCtrl.text = mapRes.address;
                                      });
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.map_rounded,
                                    size: 15,
                                    color: Color(0xFF2563EB),
                                  ),
                                  label: const Text(
                                    'Pilih Alamat di Peta Balikpapan',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2563EB),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            TextField(
                              controller: addrCtrl,
                              maxLines: 2,
                              decoration: InputDecoration(
                                labelText: 'Alamat Rumah Lengkap',
                                helperText:
                                    'Koordinat GPS: ${tempCoords.latitude.toStringAsFixed(5)}, ${tempCoords.longitude.toStringAsFixed(5)}',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(dialogCtx).pop(),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Batal'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                final newName = nameCtrl.text.trim();
                                final newPhone = phoneCtrl.text.trim();
                                if (newName.isEmpty || newPhone.isEmpty) {
                                  return;
                                }
                                onProfileUpdated(
                                  name: newName,
                                  email: emailCtrl.text.trim().isEmpty
                                      ? profileEmail
                                      : emailCtrl.text.trim(),
                                  phone: newPhone,
                                  birthDate: birthCtrl.text.trim().isEmpty
                                      ? profileBirthDate
                                      : birthCtrl.text.trim(),
                                  address: addrCtrl.text.trim().isEmpty
                                      ? profileAddress
                                      : addrCtrl.text.trim(),
                                  coordinates: tempCoords,
                                );
                                Navigator.of(dialogCtx).pop();
                                onShowSnackBar(
                                  'Data diri & alamat Balikpapan berhasil diperbarui!',
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Simpan Perubahan',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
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

  @override
  Widget build(BuildContext context) {
    final leftColumn = Column(
      children: [
        _buildProfileHeaderCard(),
        const SizedBox(height: 16),
        _buildPersonalInfoCard(context),
      ],
    );

    final rightColumn = Column(
      children: [
        _buildPickupMapCard(),
        const SizedBox(height: 16),
        _buildNotificationsAndAccountCard(),
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: leftColumn),
                const SizedBox(width: 20),
                Expanded(flex: 5, child: rightColumn),
              ],
            )
          : Column(
              children: [
                leftColumn,
                const SizedBox(height: 16),
                rightColumn,
                const SizedBox(height: 24),
              ],
            ),
    );
  }

  // BAGIAN A: HEADER KARTU PROFIL & UNGGAH FOTO
  Widget _buildProfileHeaderCard() {
    final initial = profileName.isNotEmpty ? profileName[0].toUpperCase() : 'B';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                height: 112,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -24,
                      top: -28,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -18,
                      bottom: -36,
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: -46,
                child: GestureDetector(
                  onTap: _pickProfilePhoto,
                  child: Stack(
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFDBEAFE),
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1F0F172A),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: profilePhotoBytes != null
                              ? Image.memory(
                                  profilePhotoBytes!,
                                  width: 96,
                                  height: 96,
                                  fit: BoxFit.cover,
                                )
                              : Center(
                                  child: Text(
                                    initial,
                                    style: const TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF1E3A8A),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 54),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Text(
                  profileName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: const Text(
                    '⭐ Member Aktif LaundryKu',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFB45309),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _pickProfilePhoto,
                  icon: const Icon(
                    Icons.photo_camera_outlined,
                    size: 15,
                    color: Color(0xFF2563EB),
                  ),
                  label: const Text(
                    'Ubah Foto Profil',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatBox(
                    label: 'Total Cucian',
                    value: '$totalOrdersCount',
                    accent: const Color(0xFF2563EB),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatBox(
                    label: 'Sedang Diproses',
                    value: '$processingOrdersCount',
                    accent: const Color(0xFFD97706),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatBox(
                    label: 'Total Transaksi',
                    value: formatRupiah(totalTransactionAmount),
                    accent: const Color(0xFF059669),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    required String label,
    required String value,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
                color: accent,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  // BAGIAN B: KARTU INFORMASI DATA DIRI & ALAMAT TERVERIFIKASI PETA
  Widget _buildPersonalInfoCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi Data Diri & Alamat',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),
          _infoRowBox(
            icon: Icons.person_outline_rounded,
            label: 'Nama Lengkap',
            value: profileName,
          ),
          const SizedBox(height: 10),
          _infoRowBox(
            icon: Icons.email_outlined,
            label: 'Email',
            value: profileEmail,
          ),
          const SizedBox(height: 10),
          _infoRowBox(
            icon: Icons.phone_android_rounded,
            label: 'Nomor WhatsApp',
            value: profilePhone,
          ),
          const SizedBox(height: 10),
          _infoRowBox(
            icon: Icons.cake_outlined,
            label: 'Tanggal Lahir',
            value: profileBirthDate,
          ),
          const SizedBox(height: 10),
          _infoRowBox(
            icon: Icons.location_on_outlined,
            label: 'Alamat Rumah (Terverifikasi Peta Balikpapan)',
            value:
                '$profileAddress\nKoordinat: ${profileCoordinates.latitude.toStringAsFixed(5)}, ${profileCoordinates.longitude.toStringAsFixed(5)}',
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 45,
            child: ElevatedButton.icon(
              onPressed: () => _showEditProfileModal(context),
              icon: const Icon(Icons.edit_location_alt_rounded, size: 18),
              label: const Text(
                'Edit Data Diri & Alamat',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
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

  Widget _infoRowBox({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF2563EB)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // PENGATURAN ALAMAT PENJEMPUTAN INTERAKTIF BALIKPAPAN
  Widget _buildPickupMapCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.map_rounded, size: 19, color: Color(0xFF2563EB)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pengaturan Titik Jemput Balikpapan',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Sesuaikan pin penjemputan kurir atau lacak posisi GPS Anda saat ini',
            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 12),
          BalikpapanMapPicker(
            initialLocation: profileCoordinates,
            initialAddress: profileAddress,
            height: 210,
            onLocationSelected: (result) {
              onProfileUpdated(
                name: profileName,
                email: profileEmail,
                phone: profilePhone,
                birthDate: profileBirthDate,
                address: result.address,
                coordinates: result.coordinates,
              );
              onShowSnackBar('Titik penjemputan Balikpapan diperbarui!');
            },
          ),
        ],
      ),
    );
  }

  // BAGIAN C: KARTU NOTIFIKASI STATUS CUCIAN & PENGATURAN AKUN
  Widget _buildNotificationsAndAccountCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Notifikasi Status Cucian',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              TextButton(
                onPressed: onMarkAllNotificationsRead,
                child: const Text(
                  'Tandai Semua Dibaca',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...notifications.map((notif) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: notif.isUnread
                    ? const Color(0xFFEFF6FF)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: notif.isUnread
                      ? const Color(0xFFBFDBFE)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: notif.isUnread
                          ? const Color(0xFFDBEAFE)
                          : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.notifications_active_rounded,
                      size: 16,
                      color: notif.isUnread
                          ? const Color(0xFF2563EB)
                          : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notif.title,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: notif.isUnread
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          notif.timeLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (notif.isUnread)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(top: 5, left: 8),
                      decoration: const BoxDecoration(
                        color: Color(0xFF2563EB),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            );
          }),
          const Divider(height: 22, color: Color(0xFFE2E8F0)),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: onLogout,
              icon: const Icon(
                Icons.logout_rounded,
                size: 18,
                color: Color(0xFFDC2626),
              ),
              label: const Text(
                'Keluar Akun',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFDC2626),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFFECACA)),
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
}
