import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_colors.dart';
import '../pages/siswa/web_camera_dialog.dart';
import 'academic_widgets.dart';

/// Membuka kamera depan (atau dialog kamera di web) lalu mengembalikan bytes foto.
/// Mengembalikan null jika pengguna membatalkan pengambilan foto.
Future<Uint8List?> ambilFotoSelfie(
  BuildContext context,
  ImagePicker picker,
) async {
  if (kIsWeb) {
    return showDialog<Uint8List>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const WebCameraDialog(),
    );
  }
  final XFile? foto = await picker.pickImage(
    source: ImageSource.camera,
    preferredCameraDevice: CameraDevice.front,
    imageQuality: 70,
    maxWidth: 800,
  );
  if (foto == null) return null;
  return foto.readAsBytes();
}

/// Kartu presensi 1-langkah: mengetuk Absen Datang/Pulang langsung membuka kamera selfie.
class KartuAbsensiSelfie extends StatelessWidget {
  final String judul;
  final String jamDatang;
  final String jamPulang;
  final Uint8List? fotoSelfieBytes;
  final bool sedangBukaKamera;
  final String labelDatang;
  final String labelPulang;
  final VoidCallback onAbsenDatang;
  final VoidCallback onAbsenPulang;

  const KartuAbsensiSelfie({
    super.key,
    this.judul = 'Presensi Kehadiran Hari Ini',
    required this.jamDatang,
    required this.jamPulang,
    required this.fotoSelfieBytes,
    required this.sedangBukaKamera,
    this.labelDatang = 'Absen Datang',
    this.labelPulang = 'Absen Pulang',
    required this.onAbsenDatang,
    required this.onAbsenPulang,
  });

  String get _statusBadge {
    if (jamDatang != '-' && jamPulang != '-') return 'Selesai';
    if (jamDatang != '-') return 'Hadir';
    return 'Menunggu Absensi';
  }

  @override
  Widget build(BuildContext context) {
    final sudahDatang = jamDatang != '-';
    final sudahPulang = jamPulang != '-';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 14.5,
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
          const SizedBox(height: 6),
          const Text(
            'Ketuk tombol di bawah untuk langsung membuka kamera selfie dan mencatat kehadiran.',
            style: TextStyle(fontSize: 12, color: AppColors.muted, height: 1.35),
          ),
          if (fotoSelfieBytes != null || sudahDatang) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  if (fotoSelfieBytes != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        fotoSelfieBytes!,
                        width: 46,
                        height: 46,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ] else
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
                  if (fotoSelfieBytes == null) const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Datang: $jamDatang',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Pulang: $jamPulang',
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
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed:
                      (sudahDatang || sedangBukaKamera) ? null : onAbsenDatang,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  icon: Icon(
                    sudahDatang
                        ? Icons.check_circle_rounded
                        : Icons.camera_front_rounded,
                    size: 18,
                  ),
                  label: Text(
                    sudahDatang ? 'Datang: $jamDatang' : labelDatang,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: (!sudahDatang || sudahPulang || sedangBukaKamera)
                      ? null
                      : onAbsenPulang,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  icon: Icon(
                    sudahPulang
                        ? Icons.check_circle_rounded
                        : Icons.camera_front_rounded,
                    size: 18,
                  ),
                  label: Text(
                    sudahPulang ? 'Pulang: $jamPulang' : labelPulang,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
