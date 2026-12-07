import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class BalikpapanLocationResult {
  final LatLng coordinates;
  final String address;
  final double distanceKm;

  const BalikpapanLocationResult({
    required this.coordinates,
    required this.address,
    required this.distanceKm,
  });
}

class BalikpapanMapPicker extends StatefulWidget {
  final LatLng initialLocation;
  final String initialAddress;
  final double height;
  final ValueChanged<BalikpapanLocationResult> onLocationSelected;

  const BalikpapanMapPicker({
    super.key,
    this.initialLocation = const LatLng(-1.2379, 116.8529),
    this.initialAddress = 'Jl. Jenderal Sudirman, Balikpapan Kota, Balikpapan',
    this.height = 250,
    required this.onLocationSelected,
  });

  @override
  State<BalikpapanMapPicker> createState() => _BalikpapanMapPickerState();
}

class _BalikpapanMapPickerState extends State<BalikpapanMapPicker> {
  static const LatLng _balipapanFallback = LatLng(-1.2379, 116.8529);
  static const LatLng _outletLocation = LatLng(-1.2422, 116.8565);

  final MapController _mapController = MapController();
  late LatLng _selectedPin;
  LatLng? _currentGpsPoint;
  late String _resolvedAddress;
  bool _isSatellite = false;
  bool _isLocatingGps = false;
  bool _isGeocoding = false;

  @override
  void initState() {
    super.initState();
    _selectedPin = widget.initialLocation;
    _resolvedAddress = widget.initialAddress;
  }

  double _calculateDistanceKm(LatLng target) {
    const distance = Distance();
    final meters = distance.as(LengthUnit.Meter, _outletLocation, target);
    return double.parse((meters / 1000.0).toStringAsFixed(2));
  }

  Future<void> _reverseGeocode(LatLng point) async {
    setState(() => _isGeocoding = true);
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2'
        '&lat=${point.latitude}&lon=${point.longitude}&accept-language=id',
      );

      final response = await http
          .get(
            uri,
            headers: kIsWeb
                ? const {'Accept': 'application/json'}
                : const {
                    'Accept': 'application/json',
                    'User-Agent': 'LaundryKuBalikpapan/1.0',
                  },
          )
          .timeout(const Duration(seconds: 7));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final displayName = (data['display_name'] ?? '').toString().trim();
        final addrMap = data['address'] as Map<String, dynamic>?;

        String formatted = displayName;
        if (addrMap != null) {
          final road =
              addrMap['road'] ?? addrMap['pedestrian'] ?? addrMap['neighbourhood'];
          final suburb =
              addrMap['suburb'] ?? addrMap['village'] ?? addrMap['city_district'];
          final city = addrMap['city'] ?? addrMap['town'] ?? 'Balikpapan';
          final parts = [
            if (road != null && road.toString().isNotEmpty) road.toString(),
            if (suburb != null && suburb.toString().isNotEmpty) suburb.toString(),
            city.toString(),
          ];
          if (parts.isNotEmpty) {
            formatted = parts.join(', ');
          }
        }

        if (formatted.isNotEmpty && mounted) {
          setState(() => _resolvedAddress = formatted);
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _resolvedAddress =
              'Titik Peta Balikpapan (${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)})';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isGeocoding = false);
        widget.onLocationSelected(
          BalikpapanLocationResult(
            coordinates: _selectedPin,
            address: _resolvedAddress,
            distanceKm: _calculateDistanceKm(_selectedPin),
          ),
        );
      }
    }
  }

  void _updatePinLocation(LatLng newPoint, {bool moveCamera = false}) {
    setState(() {
      _selectedPin = newPoint;
    });
    if (moveCamera) {
      _mapController.move(newPoint, 16.0);
    }
    _reverseGeocode(newPoint);
  }

  Future<void> _detectCurrentGps() async {
    setState(() => _isLocatingGps = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Layanan GPS nonaktif');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Izin GPS ditolak');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      final gpsLatLng = LatLng(position.latitude, position.longitude);
      if (!mounted) return;
      setState(() {
        _currentGpsPoint = gpsLatLng;
      });
      _updatePinLocation(gpsLatLng, moveCamera: true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _currentGpsPoint = _balipapanFallback;
      });
      _updatePinLocation(_balipapanFallback, moveCamera: true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'GPS browser tidak tersedia/ditolak. Peta diarahkan ke Pusat Kota Balikpapan.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLocatingGps = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final distanceKm = _calculateDistanceKm(_selectedPin);
    final tileUrl = _isSatellite
        ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{x}/{y}'
        : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header kontrol GPS & Toggle Satelit
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _isLocatingGps ? null : _detectCurrentGps,
                  icon: _isLocatingGps
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.my_location_rounded, size: 15),
                  label: Text(
                    _isLocatingGps
                        ? 'Mendeteksi GPS...'
                        : '📍 Posisi GPS Saya Saat Ini',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => setState(() => _isSatellite = !_isSatellite),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isSatellite
                              ? Icons.map_outlined
                              : Icons.satellite_alt_rounded,
                          size: 14,
                          color: const Color(0xFF1E3A8A),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _isSatellite ? 'Peta Jalan' : 'Satelit',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Area Peta Interaktif Balikpapan
          SizedBox(
            height: widget.height,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _selectedPin,
                      initialZoom: 14.5,
                      onTap: (_, point) => _updatePinLocation(point),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: tileUrl,
                        userAgentPackageName: 'com.laundryku.balikpapan',
                      ),
                      MarkerLayer(
                        markers: [
                          // Marker Outlet LaundryKu Balikpapan
                          Marker(
                            point: _outletLocation,
                            width: 130,
                            height: 54,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E3A8A),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'LaundryKu BPN',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.store_mall_directory_rounded,
                                  color: Color(0xFF1E3A8A),
                                  size: 26,
                                ),
                              ],
                            ),
                          ),

                          // Titik Biru Posisi GPS Pengguna
                          if (_currentGpsPoint != null)
                            Marker(
                              point: _currentGpsPoint!,
                              width: 24,
                              height: 24,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3B82F6),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x552563EB),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          // Pin Lokasi Penjemputan Pelanggan
                          Marker(
                            point: _selectedPin,
                            width: 44,
                            height: 44,
                            child: const Icon(
                              Icons.location_pin,
                              color: Color(0xFFDC2626),
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.68),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Ketuk peta untuk memindahkan pin jemput',
                        style: TextStyle(fontSize: 10.5, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Ringkasan Alamat & Jarak Outlet
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.pin_drop_rounded,
                      size: 15,
                      color: Color(0xFFDC2626),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _isGeocoding
                            ? 'Mengambil nama jalan Balikpapan...'
                            : _resolvedAddress,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Koordinat: ${_selectedPin.latitude.toStringAsFixed(5)}, ${_selectedPin.longitude.toStringAsFixed(5)}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Jarak: $distanceKm km',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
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
    );
  }
}

Future<BalikpapanLocationResult?> showBalikpapanMapDialog(
  BuildContext context, {
  LatLng initialLocation = const LatLng(-1.2379, 116.8529),
  String initialAddress = 'Jl. Jenderal Sudirman, Balikpapan Kota, Balikpapan',
}) {
  BalikpapanLocationResult currentResult = BalikpapanLocationResult(
    coordinates: initialLocation,
    address: initialAddress,
    distanceKm: 0.62,
  );

  return showDialog<BalikpapanLocationResult>(
    context: context,
    builder: (dialogCtx) {
      return Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.map_rounded,
                      color: Color(0xFF2563EB),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Pilih Titik Lokasi Balikpapan',
                        style: TextStyle(
                          fontSize: 15.5,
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
                const SizedBox(height: 8),
                BalikpapanMapPicker(
                  initialLocation: initialLocation,
                  initialAddress: initialAddress,
                  height: 270,
                  onLocationSelected: (res) => currentResult = res,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(dialogCtx).pop(currentResult),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text(
                      'Gunakan Lokasi Ini',
                      style: TextStyle(fontWeight: FontWeight.w800),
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
          ),
        ),
      );
    },
  );
}