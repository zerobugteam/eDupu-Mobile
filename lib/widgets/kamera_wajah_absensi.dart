import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_colors.dart';
import 'academic_widgets.dart';
import 'bingkai_wajah_painter.dart';
import 'kartu_absensi_selfie.dart';

/// Widget kamera langsung terintegrasi untuk menangkap wajah saat absensi.
/// Langsung menyalakan kamera depan begitu halaman Absensi dibuka, lengkap dengan
/// bingkai oval pemandu wajah seperti pada sistem presensi biometrik.
class KameraWajahAbsensi extends StatefulWidget {
  final String judul;
  final String jamDatang;
  final String jamPulang;
  final Uint8List? fotoSelfieBytes;
  final String labelDatang;
  final String labelPulang;
  final bool autoStartCamera;
  final bool Function()? onValidasiSebelumAbsen;
  final ValueChanged<Uint8List> onAbsenDatang;
  final ValueChanged<Uint8List> onAbsenPulang;
  final ValueChanged<String>? onPesanError;

  const KameraWajahAbsensi({
    super.key,
    this.judul = 'Kamera Wajah Absensi',
    required this.jamDatang,
    required this.jamPulang,
    required this.fotoSelfieBytes,
    this.labelDatang = 'Absen Datang',
    this.labelPulang = 'Absen Pulang',
    this.autoStartCamera = true,
    this.onValidasiSebelumAbsen,
    required this.onAbsenDatang,
    required this.onAbsenPulang,
    this.onPesanError,
  });

  @override
  State<KameraWajahAbsensi> createState() => _KameraWajahAbsensiState();
}

class _KameraWajahAbsensiState extends State<KameraWajahAbsensi>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  Future<void>? _initializeControllerFuture;
  CameraLensDirection _arahLensa = CameraLensDirection.front;
  bool _torchAktif = false;
  bool _sedangProsesFoto = false;
  bool _sedangVerifikasiWajah = false;
  Uint8List? _fotoSementara;
  bool _sedangInisialisasi = false;
  bool _perluReinit = false;
  bool _sempatInactive = false;
  bool _isDisposed = false;
  String? _errorKamera;
  int _cameraKeyIndex = 0;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.autoStartCamera) {
      Future<void>.delayed(const Duration(milliseconds: 550), () {
        if (mounted && !_isDisposed) _initCamera();
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.autoStartCamera || _isDisposed || !mounted) return;
    if (state == AppLifecycleState.paused) {
      _sempatInactive = false;
      if (!_sedangInisialisasi) {
        _stopCamera();
      }
    } else if (state == AppLifecycleState.inactive) {
      _sempatInactive = true;
    } else if (state == AppLifecycleState.resumed) {
      if (_sedangInisialisasi) {
        _perluReinit = true;
        return;
      }
      final c = _cameraController;
      final butuhInit =
          c == null || !c.value.isInitialized || c.value.hasError || _sempatInactive;
      _sempatInactive = false;
      if (butuhInit) {
        Future<void>.delayed(const Duration(milliseconds: 250), () {
          if (mounted && !_isDisposed) _initCamera();
        });
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _stopCamera() async {
    final old = _cameraController;
    if (mounted && !_isDisposed) {
      setState(() {
        _cameraController = null;
        _initializeControllerFuture = null;
      });
    } else {
      _cameraController = null;
      _initializeControllerFuture = null;
    }
    if (old != null) {
      try {
        await old.dispose();
      } catch (_) {}
    }
  }

  Future<CameraController?> _buatDanInitController(
    CameraDescription camera,
    ResolutionPreset preset,
  ) async {
    final controller = CameraController(
      camera,
      preset,
      enableAudio: false,
      imageFormatGroup: kIsWeb ? null : ImageFormatGroup.jpeg,
    );

    final initFuture = controller.initialize().then((_) async {
      try {
        await controller.setFlashMode(FlashMode.off);
      } catch (_) {}
    });

    if (!mounted || _isDisposed) {
      await controller.dispose();
      return null;
    }

    _cameraController = controller;
    setState(() {
      _initializeControllerFuture = initFuture;
      _cameraKeyIndex++;
    });

    await initFuture.timeout(const Duration(seconds: 8));
    return controller;
  }

  Future<void> _initCamera() async {
    if (!mounted || _isDisposed || _sedangInisialisasi) {
      if (_sedangInisialisasi) _perluReinit = true;
      return;
    }
    _sedangInisialisasi = true;
    _perluReinit = false;
    setState(() {
      _errorKamera = null;
    });

    await _stopCamera();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted || _isDisposed) {
      _sedangInisialisasi = false;
      return;
    }

    try {
      final cameras = await availableCameras();
      if (!mounted || _isDisposed) return;

      if (cameras.isEmpty) {
        setState(() {
          _errorKamera = 'Kamera tidak ditemukan pada perangkat ini.';
        });
        return;
      }

      final selected = cameras.firstWhere(
        (c) => c.lensDirection == _arahLensa,
        orElse: () => cameras.first,
      );

      CameraController? controller;
      try {
        controller = await _buatDanInitController(
          selected,
          ResolutionPreset.medium,
        );
      } catch (e) {
        if (e is CameraException &&
            (e.code.contains('Denied') || e.code.contains('Restricted'))) {
          rethrow;
        }
        // Fallback resolusi rendah untuk perangkat dengan keterbatasan Camera2 HAL
        await _stopCamera();
        if (!mounted || _isDisposed) return;
        controller = await _buatDanInitController(
          selected,
          ResolutionPreset.low,
        );
      }

      if (controller != null && mounted && !_isDisposed) {
        controller.addListener(() {
          if (!mounted || _isDisposed) return;
          if (controller!.value.hasError && _errorKamera == null) {
            setState(() {
              _errorKamera =
                  'Koneksi kamera terputus. Tekan Coba Lagi untuk memuat ulang.';
            });
          }
        });
        setState(() {});
      }
    } catch (_) {
      if (!mounted || _isDisposed) return;
      await _stopCamera();
      if (!mounted || _isDisposed) return;
      setState(() {
        _errorKamera =
            'Kamera langsung tidak tersedia. Periksa izin kamera atau tekan Coba Lagi.';
      });
    } finally {
      _sedangInisialisasi = false;
      if (_perluReinit && mounted && !_isDisposed) {
        _perluReinit = false;
        Future<void>.delayed(const Duration(milliseconds: 200), _initCamera);
      }
    }
  }

  Future<void> _gantiKamera() async {
    if (_sedangProsesFoto) return;
    setState(() {
      _arahLensa = _arahLensa == CameraLensDirection.front
          ? CameraLensDirection.back
          : CameraLensDirection.front;
      _torchAktif = false;
    });
    await _initCamera();
  }

  Future<void> _toggleTorch() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    final next = !_torchAktif;
    try {
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _torchAktif = next);
    } catch (_) {
      widget.onPesanError?.call('Lampu flash tidak didukung pada kamera ini.');
    }
  }

  Future<void> _tangkapWajahDanAbsen(bool isDatang) async {
    if (_sedangProsesFoto || _sedangVerifikasiWajah) return;

    if (widget.onValidasiSebelumAbsen != null &&
        !widget.onValidasiSebelumAbsen!()) {
      return;
    }

    setState(() => _sedangProsesFoto = true);
    Uint8List? bytes;

    try {
      final controller = _cameraController;
      if (controller != null &&
          controller.value.isInitialized &&
          !controller.value.hasError &&
          !controller.value.isTakingPicture) {
        await _initializeControllerFuture;
        final XFile foto = await controller.takePicture();
        bytes = await foto.readAsBytes();
      } else {
        bytes = await ambilFotoSelfie(context, _picker);
      }
    } catch (_) {
      // Fallback ke kamera sistem jika takePicture gagal pada perangkat tertentu
      if (mounted) {
        try {
          bytes = await ambilFotoSelfie(context, _picker);
        } catch (_) {
          if (mounted) {
            widget.onPesanError?.call(
              'Gagal mengambil foto wajah. Pastikan izin kamera aktif.',
            );
          }
        }
      }
    }

    if (!mounted) return;
    if (bytes == null) {
      setState(() => _sedangProsesFoto = false);
      return;
    }

    // Tahap pencocokan wajah (saat ini simulasi lokal; sambungkan ke ApiService saat backend siap)
    setState(() {
      _sedangProsesFoto = false;
      _sedangVerifikasiWajah = true;
      _fotoSementara = bytes;
    });

    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (!mounted || _isDisposed) return;

    setState(() {
      _sedangVerifikasiWajah = false;
      _fotoSementara = null;
    });

    if (isDatang) {
      widget.onAbsenDatang(bytes);
    } else {
      widget.onAbsenPulang(bytes);
    }
  }

  String get _statusBadge {
    if (widget.jamDatang != '-' && widget.jamPulang != '-') return 'Selesai';
    if (widget.jamDatang != '-') return 'Hadir';
    return 'Siap Absen';
  }

  @override
  Widget build(BuildContext context) {
    final sudahDatang = widget.jamDatang != '-';
    final sudahPulang = widget.jamPulang != '-';
    final selesaiHariIni = sudahDatang && sudahPulang;
    final isMobile = MediaQuery.sizeOf(context).width < 520;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.judul,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: AcademicStatusBadge(
                  status: _statusBadge,
                  compact: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Viewport Kamera Wajah Langsung
          if (!selesaiHariIni)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: isMobile ? 310 : 340,
                color: const Color(0xFF0F1A2C),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_fotoSementara != null)
                      Transform.flip(
                        flipX: _arahLensa == CameraLensDirection.front,
                        child: Image.memory(
                          _fotoSementara!,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      _buildPreviewContent(),
                    if (_fotoSementara == null &&
                        _cameraController != null &&
                        _cameraController!.value.isInitialized)
                      const CustomPaint(painter: BingkaiWajahPainter()),
                    if (_fotoSementara == null &&
                        _cameraController != null &&
                        _cameraController!.value.isInitialized)
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Row(
                          children: [
                            _overlayPillButton(
                              icon: Icons.cameraswitch_rounded,
                              label: _arahLensa == CameraLensDirection.front
                                  ? 'Depan'
                                  : 'Belakang',
                              onTap: _sedangProsesFoto ? null : _gantiKamera,
                            ),
                            if (!kIsWeb) ...[
                              const SizedBox(width: 8),
                              _overlayCircleButton(
                                icon: _torchAktif
                                    ? Icons.flash_on_rounded
                                    : Icons.flash_off_rounded,
                                active: _torchAktif,
                                onTap: _sedangProsesFoto ? null : _toggleTorch,
                              ),
                            ],
                          ],
                        ),
                      ),
                    Positioned(
                      bottom: 14,
                      left: 14,
                      right: 14,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_sedangVerifikasiWajah) ...[
                                const SizedBox(
                                  width: 13,
                                  height: 13,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: Text(
                                  _sedangVerifikasiWajah
                                      ? 'Sedang mencocokkan wajah...'
                                      : (_sedangProsesFoto
                                          ? 'Menangkap foto wajah...'
                                          : (_cameraController != null &&
                                                  _cameraController!
                                                      .value.isInitialized
                                              ? 'Posisikan wajah di dalam bingkai oval'
                                              : (!widget.autoStartCamera
                                                  ? 'Pratinjau kamera wajah siap di perangkat'
                                                  : (_errorKamera != null
                                                      ? 'Gunakan tombol Absen di bawah atau Coba Lagi'
                                                      : 'Menyiapkan kamera depan...')))),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          if (widget.fotoSelfieBytes != null || sudahDatang) ...[
            if (!selesaiHariIni) const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  if (widget.fotoSelfieBytes != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Transform.flip(
                        flipX: _arahLensa == CameraLensDirection.front,
                        child: Image.memory(
                          widget.fotoSelfieBytes!,
                          width: 46,
                          height: 46,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ] else ...[
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.verified_rounded,
                        color: AppColors.success,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Datang: ${widget.jamDatang}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Pulang: ${widget.jamPulang}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          const Divider(height: 22, color: AppColors.border),
          // 1 Tombol Dinamis: Absen Datang -> otomatis lanjut Absen Pulang -> Selesai
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: (selesaiHariIni ||
                      _sedangProsesFoto ||
                      _sedangVerifikasiWajah)
                  ? null
                  : () => _tangkapWajahDanAbsen(!sudahDatang),
              style: FilledButton.styleFrom(
                backgroundColor: selesaiHariIni
                    ? AppColors.success
                    : (sudahDatang ? AppColors.secondary : AppColors.primary),
              ),
              icon: (_sedangProsesFoto || _sedangVerifikasiWajah)
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      selesaiHariIni
                          ? Icons.verified_rounded
                          : Icons.face_rounded,
                      size: 20,
                    ),
              label: Text(
                _sedangVerifikasiWajah
                    ? 'Mencocokkan Wajah...'
                    : (_sedangProsesFoto
                        ? 'Mengambil Foto...'
                        : (selesaiHariIni
                            ? 'Absensi Hari Ini Selesai'
                            : (sudahDatang
                                ? widget.labelPulang
                                : widget.labelDatang))),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewContent() {
    final controller = _cameraController;
    final initFuture = _initializeControllerFuture;

    if (controller != null && initFuture != null) {
      return FutureBuilder<void>(
        future: initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done &&
              controller.value.isInitialized &&
              controller.value.previewSize != null) {
            final previewSize = controller.value.previewSize!;
            final isPortrait =
                MediaQuery.orientationOf(context) == Orientation.portrait;
            final swap = isPortrait && previewSize.width > previewSize.height;
            final boxW = swap ? previewSize.height : previewSize.width;
            final boxH = swap ? previewSize.width : previewSize.height;

            return Transform.flip(
              // Android CameraPreview sudah mirror bawaan untuk kamera depan; cukup flip di Web.
              flipX: kIsWeb && _arahLensa == CameraLensDirection.front,
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: boxW,
                  height: boxH,
                  child: CameraPreview(
                    controller,
                    key: ValueKey('kamera_wajah_$_cameraKeyIndex'),
                  ),
                ),
              ),
            );
          }
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        },
      );
    }

    if (_errorKamera != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.videocam_off_outlined,
                color: Colors.white70,
                size: 38,
              ),
              const SizedBox(height: 10),
              Text(
                _errorKamera!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: _initCamera,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                    ),
                    child: const Text('Coba Lagi'),
                  ),
                  if (!kIsWeb)
                    TextButton(
                      onPressed: Geolocator.openAppSettings,
                      child: const Text(
                        'Buka Pengaturan',
                        style: TextStyle(color: AppColors.heroAccent),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (!widget.autoStartCamera) {
      return const Center(
        child: Icon(
          Icons.face_rounded,
          color: Colors.white54,
          size: 54,
        ),
      );
    }

    return const Center(
      child: CircularProgressIndicator(color: Colors.white),
    );
  }

  Widget _overlayPillButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.58),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 15),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overlayCircleButton({
    required IconData icon,
    required bool active,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: active
              ? AppColors.heroAccent
              : Colors.black.withValues(alpha: 0.58),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: active ? Colors.black : Colors.white,
          size: 16,
        ),
      ),
    );
  }
}
