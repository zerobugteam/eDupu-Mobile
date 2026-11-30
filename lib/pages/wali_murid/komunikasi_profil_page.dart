import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/academic_widgets.dart';

class KomunikasiProfilPage extends StatelessWidget {
  final String namaAnak;
  final String nisnAnak;
  final String kelasAnak;
  final String jurusanAnak;
  final String waliKelas;

  const KomunikasiProfilPage({
    super.key,
    required this.namaAnak,
    required this.nisnAnak,
    required this.kelasAnak,
    required this.jurusanAnak,
    required this.waliKelas,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AcademicSectionCard(
                  title: 'Profil Anak & Buku Induk Digital',
                  subtitle:
                      'Data peserta didik yang terhubung langsung dengan akun Wali Murid.',
                  icon: Icons.badge_outlined,
                  trailing: const AcademicStatusBadge(
                    status: 'Terverifikasi',
                    compact: true,
                  ),
                  children: [
                    _profilRow('Nama Lengkap Siswa', namaAnak),
                    _profilRow('NISN Terdaftar', nisnAnak),
                    _profilRow('Kelas & Jurusan', '$kelasAnak • $jurusanAnak'),
                    _profilRow('Wali Kelas Pengampu', waliKelas),
                    _profilRow(
                      'Status Buku Induk',
                      'Terhubung resmi dengan Dapodik & E-Rapor sekolah',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _profilRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
