import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' hide Path;

import 'listing_form_screen.dart';

class _CodColors {
  static const Color primary = Color(0xFF0E6B64);
  static const Color accent = Color(0xFFF97316);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color mapBackground = Color(0xFFE5ECEF);
  static const Color border = Color(0xFFE5E7EB);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color error = Color(0xFFDC2626);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color warningText = Color(0xFF92400E);
}

class PickCodScreen extends StatefulWidget {
  const PickCodScreen({
    super.key,
    this.initialLocation,
    this.onResolveAddress,
    this.locationFetcher,
  });

  static const CodLocationData defaultLocation = CodLocationData(
    name: 'Perpustakaan Undiksha, lantai 1',
    lat: -8.1161,
    lng: 115.0873,
  );

  static const double _defaultZoom = 17.0;

  static const List<CodLocationData> campusPresets = [
    CodLocationData(
      name: 'Perpustakaan Undiksha, lantai 1',
      lat: -8.1161,
      lng: 115.0873,
    ),
    CodLocationData(
      name: 'Auditorium Undiksha',
      lat: -8.1168,
      lng: 115.0882,
    ),
    CodLocationData(
      name: 'Gedung FTK Undiksha',
      lat: -8.1180,
      lng: 115.0870,
    ),
    CodLocationData(
      name: 'Gerbang Utama Undiksha',
      lat: -8.1156,
      lng: 115.0867,
    ),
  ];

  final CodLocationData? initialLocation;
  final Future<String?> Function(double lat, double lng)? onResolveAddress;
  final Future<CodLocationData?> Function()? locationFetcher;

  @override
  State<PickCodScreen> createState() => _PickCodScreenState();
}

class _PickCodScreenState extends State<PickCodScreen> {
  final _mapController = MapController();

  late LatLng _selectedPoint;
  late String _locationName;
  bool _isLocating = false;
  bool _hasGpsWarning = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialLocation ?? PickCodScreen.defaultLocation;
    _selectedPoint = LatLng(initial.lat, initial.lng);
    _locationName = initial.name;
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? _CodColors.error : _CodColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  String _formatCoordinates(LatLng point) {
    return '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
  }

  String _findNearestLabel(LatLng point) {
    const distance = Distance();
    CodLocationData? nearest;
    double nearestMeters = double.infinity;

    for (final preset in PickCodScreen.campusPresets) {
      final meters = distance.as(
        LengthUnit.Meter,
        point,
        LatLng(preset.lat, preset.lng),
      );
      if (meters < nearestMeters) {
        nearestMeters = meters;
        nearest = preset;
      }
    }

    if (nearest != null && nearestMeters <= 120) {
      return nearest.name;
    }
    return 'Titik pilihan (${_formatCoordinates(point)})';
  }

  Future<void> _updateSelectedPoint(
    LatLng point, {
    String? explicitName,
    bool moveCamera = false,
  }) async {
    final fallbackName = explicitName ?? _findNearestLabel(point);

    setState(() {
      _selectedPoint = point;
      _locationName = fallbackName;
      _statusMessage = null;
      _hasGpsWarning = false;
    });

    if (moveCamera) {
      _mapController.move(point, PickCodScreen._defaultZoom);
    }

    if (explicitName == null && widget.onResolveAddress != null) {
      try {
        final resolved =
            await widget.onResolveAddress!(point.latitude, point.longitude);
        if (!mounted || _selectedPoint != point) return;
        if (resolved != null && resolved.trim().isNotEmpty) {
          setState(() => _locationName = resolved.trim());
        }
      } catch (_) {}
    }
  }

  Future<void> _handleUseCurrentLocation() async {
    if (_isLocating) return;

    setState(() {
      _isLocating = true;
      _statusMessage = null;
      _hasGpsWarning = false;
    });

    try {
      if (widget.locationFetcher != null) {
        final customLocation = await widget.locationFetcher!();
        if (!mounted) return;
        if (customLocation != null) {
          await _updateSelectedPoint(
            LatLng(customLocation.lat, customLocation.lng),
            explicitName: customLocation.name,
            moveCamera: true,
          );
        }
        return;
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setGpsWarning(
          'Layanan GPS tidak aktif. Pilih titik secara manual di peta.',
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _setGpsWarning(
            'Izin lokasi ditolak. Kamu tetap bisa memilih titik manual di peta.',
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _setGpsWarning(
          'Izin lokasi ditolak permanen. Aktifkan di pengaturan atau pilih titik di peta.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      if (!mounted) return;
      await _updateSelectedPoint(
        LatLng(position.latitude, position.longitude),
        moveCamera: true,
      );
    } catch (_) {
      _setGpsWarning(
        'Gagal mengambil lokasi GPS. Pilih titik secara manual di peta.',
      );
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  void _setGpsWarning(String message) {
    if (!mounted) return;
    setState(() {
      _hasGpsWarning = true;
      _statusMessage = message;
    });
    _showSnackBar(message, isError: true);
  }

  Future<void> _showRenameSheet() async {
    final controller = TextEditingController(text: _locationName);
    final updatedName = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _CodColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nama titik COD',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _CodColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Contoh: Perpustakaan Undiksha, lantai 1',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _CodColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: _CodColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PickCodScreen.campusPresets
                    .map(
                      (preset) => ActionChip(
                        label: Text(
                          preset.name,
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: _CodColors.mapBackground,
                        side: BorderSide.none,
                        onPressed: () {
                          controller.text = preset.name;
                          Navigator.of(context).pop(preset.name);
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _CodColors.primary,
                    foregroundColor: _CodColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    final text = controller.text.trim();
                    if (text.isNotEmpty) {
                      Navigator.of(context).pop(text);
                    }
                  },
                  child: const Text(
                    'Simpan nama',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    controller.dispose();

    if (updatedName != null && updatedName.trim().isNotEmpty && mounted) {
      setState(() => _locationName = updatedName.trim());
    }
  }

  void _handleConfirm() {
    Navigator.of(context).pop(
      CodLocationData(
        name: _locationName,
        lat: _selectedPoint.latitude,
        lng: _selectedPoint.longitude,
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      decoration: const BoxDecoration(
        color: _CodColors.surface,
        border: Border(
          bottom: BorderSide(color: _CodColors.border),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text(
                    'Kembali',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _CodColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Expanded(
                  child: Text(
                    'Pilih titik COD',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: _CodColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomCard() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _CodColors.surface,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_hasGpsWarning && _statusMessage != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: _CodColors.warningBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_off_outlined,
                        size: 16,
                        color: _CodColors.warningText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _CodColors.warningText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const Text(
                'Titik dipilih',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _CodColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: _showRenameSheet,
                borderRadius: BorderRadius.circular(6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _locationName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _CodColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: _CodColors.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Koordinat tersimpan. Pembeli akan melihat titik ini.',
                style: TextStyle(
                  fontSize: 12,
                  color: _CodColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed:
                            _isLocating ? null : _handleUseCurrentLocation,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _CodColors.primary,
                          side: const BorderSide(
                            color: _CodColors.primary,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        child: _isLocating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: _CodColors.primary,
                                ),
                              )
                            : const Text(
                                'Gunakan lokasi saya',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _handleConfirm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _CodColors.primary,
                          foregroundColor: _CodColors.surface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Konfirmasi',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _CodColors.mapBackground,
      body: Column(
        children: [
          _buildAppBar(),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selectedPoint,
                    initialZoom: PickCodScreen._defaultZoom,
                    minZoom: 10,
                    maxZoom: 19,
                    backgroundColor: _CodColors.mapBackground,
                    onTap: (_, point) => _updateSelectedPoint(point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.harmonymarket.app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _selectedPoint,
                          width: 48,
                          height: 54,
                          alignment: Alignment.topCenter,
                          child: const _CodMapPin(),
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _buildBottomCard(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CodMapPin extends StatelessWidget {
  const _CodMapPin();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(40, 48),
      painter: _CodMapPinPainter(),
    );
  }
}

class _CodMapPinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final circleRadius = w * 0.42;
    final circleCenterY = circleRadius + 2;

    final path = Path()
      ..moveTo(cx, h - 2)
      ..quadraticBezierTo(cx - circleRadius * 0.9, h * 0.62, cx - circleRadius,
          circleCenterY)
      ..arcToPoint(
        Offset(cx + circleRadius, circleCenterY),
        radius: Radius.circular(circleRadius),
      )
      ..quadraticBezierTo(
          cx + circleRadius * 0.9, h * 0.62, cx, h - 2)
      ..close();

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.28), 4, false);

    final fillPaint = Paint()
      ..color = _CodColors.accent
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..color = _CodColors.surface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
