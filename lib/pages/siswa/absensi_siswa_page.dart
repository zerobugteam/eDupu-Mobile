import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';
import '../../widgets/kamera_wajah_absensi.dart';

typedef RiwayatItem = Map<String, String>;

class AbsensiPage extends StatefulWidget {
  final bool autoOpenCamera;

  const AbsensiPage({super.key, this.autoOpenCamera = true});

  @override
  State<AbsensiPage> createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  // Titik Pusat SMKS Puger (Krajan I, Kasiyan Tim., Kec. Puger, Kab. Jember 68164)
  static const double _schoolLat = -8.358500;
  static const double _schoolLng = 113.479200;
  double get _maxRadius => SchoolDataStore.instance.radiusPresensiMeter;

  // Koordinat tervalidasi (hanya aktif setelah GPS berhasil atau simulasi debug)
  double _currentLat = -8.358680;
  double _currentLng = 113.479350;
  bool _lokasiSiap = false;
  bool _gpsMati = false;
  bool _izinDitolakPermanen = false;
  bool _isGpsLoading = false;
  String _gpsStatusText = 'Memeriksa izin & sensor lokasi...';

  Uint8List? _fotoSelfieBytes;
  String _jamMasuk = '-';
  String _jamPulang = '-';

  final List<RiwayatItem> _riwayat = const [
    {
      'tanggal': 'Jumat, 13 Nov 2026',
      'jam': '06:48 - 11:20 WIB',
      'status': 'Hadir',
    },
    {
      'tanggal': 'Kamis, 12 Nov 2026',
      'jam': '06:52 - 14:32 WIB',
      'status': 'Hadir',
    },
    {
      'tanggal': 'Rabu, 11 Nov 2026',
      'jam': '06:45 - 14:35 WIB',
      'status': 'Hadir',
    },
  ];

  @override
  void initState() {
    super.initState();
    SchoolDataStore.instance.addListener(_onStoreChanged);
    _ambilLokasiGpsAsli();
  }

  @override
  void dispose() {
    SchoolDataStore.instance.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  // Fungsi untuk mengambil koordinat GPS asli dari perangkat
  Future<bool> _ambilLokasiGpsAsli() async {
    setState(() {
      _isGpsLoading = true;
      _gpsMati = false;
      _izinDitolakPermanen = false;
      _gpsStatusText = 'Mengakses sensor GPS...';
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return false;
        setState(() {
          _lokasiSiap = false;
          _gpsMati = true;
          _isGpsLoading = false;
          _gpsStatusText =
              'Layanan GPS tidak aktif. Aktifkan lokasi perangkat untuk melakukan absensi.';
        });
        _pesan(
            'GPS tidak aktif. Mohon aktifkan lokasi Anda.', AppColors.warning);
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (!mounted) return false;
          setState(() {
            _lokasiSiap = false;
            _isGpsLoading = false;
            _gpsStatusText =
                'Izin akses lokasi ditolak. Izinkan akses lokasi agar kehadiran dapat diverifikasi.';
          });
          _pesan('Izin akses lokasi ditolak oleh pengguna.', AppColors.danger);
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return false;
        setState(() {
          _lokasiSiap = false;
          _izinDitolakPermanen = true;
          _isGpsLoading = false;
          _gpsStatusText =
              'Izin lokasi ditolak permanen. Buka Pengaturan aplikasi untuk mengaktifkan izin lokasi.';
        });
        _pesan('Izin lokasi ditolak permanen di pengaturan perangkat.',
            AppColors.danger);
        return false;
      }

      // Ambil posisi koordinat saat ini
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 6),
        ),
      );

      if (!mounted) return false;

      setState(() {
        _currentLat = position.latitude;
        _currentLng = position.longitude;
        _lokasiSiap = true;
        _isGpsLoading = false;
        _gpsStatusText =
            'GPS Aktif (${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)})';
      });

      return true;
    } catch (e) {
      if (!mounted) return false;
      setState(() {
        _lokasiSiap = false;
        _isGpsLoading = false;
        _gpsStatusText =
            'Gagal membaca koordinat GPS. Pastikan GPS aktif lalu ketuk Coba Lagi.';
      });
      _pesan('Gagal mendapatkan koordinat GPS.', AppColors.danger);
      return false;
    }
  }

  double get _jarakMeter {
    const double r = 6371000;
    final dLat = (_currentLat - _schoolLat) * (pi / 180);
    final dLon = (_currentLng - _schoolLng) * (pi / 180);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_schoolLat * (pi / 180)) *
            cos(_currentLat * (pi / 180)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  bool get _dalamArea => _lokasiSiap && _jarakMeter <= _maxRadius;

  // Fungsi simulasi manual jika sedang testing tanpa GPS nyata
  void _ubahSimulasi(bool dalamSekolah) {
    setState(() {
      _lokasiSiap = true;
      _gpsMati = false;
      _izinDitolakPermanen = false;
      _currentLat = dalamSekolah ? -8.358680 : -8.362100;
      _currentLng = dalamSekolah ? 113.479350 : 113.480500;
      _gpsStatusText = dalamSekolah
          ? 'Mode Simulasi: Dalam Sekolah'
          : 'Mode Simulasi: Luar Sekolah';
    });
  }

  bool _validasiRadiusSebelumAbsen() {
    if (!_lokasiSiap) {
      _pesan(
        'Lokasi GPS belum terverifikasi. Izinkan akses lokasi terlebih dahulu.',
        AppColors.danger,
      );
      return false;
    }
    if (!_dalamArea) {
      _pesan(
        'Gagal: Anda berada di luar radius ${_maxRadius.toInt()}m SMKS Puger.',
        AppColors.danger,
      );
      return false;
    }
    return true;
  }

  void _simpanHasilAbsen(bool isMasuk, Uint8List bytes) {
    final now = TimeOfDay.now();
    final jam =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';

    setState(() {
      _fotoSelfieBytes = bytes;
      if (isMasuk) {
        _jamMasuk = jam;
        SchoolDataStore.instance.updatePresensi(
          '240108',
          'Hadir',
          jam: 'Masuk $jam • Pulang $_jamPulang',
        );
      } else {
        _jamPulang = jam;
        SchoolDataStore.instance.updatePresensi(
          '240108',
          'Hadir',
          jam: 'Masuk $_jamMasuk • Pulang $jam',
        );
      }
    });
    _pesan(
      isMasuk
          ? 'Absen Datang tercatat ($jam) & tersinkron ke Wali Murid, Guru, dan TU.'
          : 'Absen Pulang tercatat ($jam) & tersinkron ke Wali Murid, Guru, dan TU.',
      AppColors.success,
    );
  }

  void _pesan(String teks, Color warna) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(teks),
        backgroundColor: warna,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inArea = _dalamArea;
    final jarak = _jarakMeter.toStringAsFixed(0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Header
                const Text(
                  'Absensi Siswa',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Ahmad Zeki Saputra • XI AKL 1 • SMKS Puger',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
                const SizedBox(height: 16),

                // 2. Kamera Wajah Langsung (Otomatis aktif saat halaman dibuka)
                KameraWajahAbsensi(
                  judul: 'Kamera Wajah Kehadiran',
                  jamDatang: _jamMasuk,
                  jamPulang: _jamPulang,
                  fotoSelfieBytes: _fotoSelfieBytes,
                  autoStartCamera: widget.autoOpenCamera,
                  onValidasiSebelumAbsen: _validasiRadiusSebelumAbsen,
                  onAbsenDatang: (bytes) => _simpanHasilAbsen(true, bytes),
                  onAbsenPulang: (bytes) => _simpanHasilAbsen(false, bytes),
                  onPesanError: (msg) => _pesan(msg, AppColors.danger),
                ),
                const SizedBox(height: 14),

                // 3. Kartu Koordinat & Status GPS Asli
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _isGpsLoading
                                ? Icons.gps_not_fixed_rounded
                                : (!_lokasiSiap
                                    ? Icons.location_disabled_rounded
                                    : (inArea
                                        ? Icons.location_on
                                        : Icons.location_off)),
                            color: _isGpsLoading
                                ? AppColors.primary
                                : (!_lokasiSiap || !inArea
                                    ? AppColors.danger
                                    : AppColors.success),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _isGpsLoading
                                  ? 'Memeriksa Lokasi GPS...'
                                  : (!_lokasiSiap
                                      ? 'Lokasi Belum Terverifikasi'
                                      : (inArea
                                          ? 'Dalam Area Sekolah ($jarak m dari pusat)'
                                          : 'Di Luar Area Sekolah ($jarak m, Maks ${_maxRadius.toInt()} m)')),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: _isGpsLoading
                                    ? AppColors.text
                                    : (!_lokasiSiap || !inArea
                                        ? AppColors.danger
                                        : AppColors.success),
                              ),
                            ),
                          ),
                          if (_isGpsLoading)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            IconButton(
                              icon: const Icon(Icons.my_location,
                                  size: 20, color: AppColors.primary),
                              tooltip: 'Ambil Lokasi GPS Terbaru',
                              onPressed: _ambilLokasiGpsAsli,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _gpsStatusText,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.text),
                      ),
                      if (!_isGpsLoading && !_lokasiSiap) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _ambilLokasiGpsAsli,
                              icon: const Icon(Icons.refresh_rounded, size: 16),
                              label: const Text('Izinkan / Coba Lagi'),
                            ),
                            if (!kIsWeb && (_izinDitolakPermanen || _gpsMati))
                              TextButton.icon(
                                onPressed: _gpsMati
                                    ? Geolocator.openLocationSettings
                                    : Geolocator.openAppSettings,
                                icon: const Icon(Icons.settings_outlined,
                                    size: 16),
                                label: Text(_gpsMati
                                    ? 'Aktifkan GPS'
                                    : 'Buka Pengaturan'),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 4),
                      const Text(
                        'Titik SMKS Puger: -8.358500, 113.479200',
                        style:
                            TextStyle(fontSize: 11.5, color: AppColors.muted),
                      ),
                      if (kDebugMode) ...[
                        const Divider(height: 16, color: AppColors.border),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            const Text(
                              'Simulasi Uji Coba:',
                              style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.muted),
                            ),
                            Wrap(
                              spacing: 4,
                              children: [
                                TextButton(
                                  onPressed: () => _ubahSimulasi(true),
                                  child: const Text('Simulasi Masuk',
                                      style: TextStyle(fontSize: 11.5)),
                                ),
                                TextButton(
                                  onPressed: () => _ubahSimulasi(false),
                                  child: const Text(
                                    'Simulasi Luar',
                                    style: TextStyle(
                                        fontSize: 11.5, color: AppColors.danger),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 4. Riwayat Terakhir
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Riwayat Terakhir',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Divider(height: 20, color: AppColors.border),
                      for (final item in _riwayat)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['tanggal'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      item['jam'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: AcademicStatusBadge(
                                  status: item['status'] ?? 'Hadir',
                                  compact: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
