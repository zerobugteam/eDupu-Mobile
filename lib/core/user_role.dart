import 'package:flutter/material.dart';

enum UserRole { siswa, guru, kepalaSekolah, tu, waliMurid }

extension UserRoleInfo on UserRole {
  String get label {
    switch (this) {
      case UserRole.siswa:
        return 'Murid';
      case UserRole.guru:
        return 'Guru / Pendidik';
      case UserRole.kepalaSekolah:
        return 'Kepala Sekolah';
      case UserRole.tu:
        return 'Tata Usaha (TU)';
      case UserRole.waliMurid:
        return 'Wali Murid';
    }
  }

  String get digitalMethodDescription {
    switch (this) {
      case UserRole.siswa:
        return 'Mengakses jadwal & ujian CBT, materi, tugas, absensi, nilai E-Rapor, dan layanan PKL.';
      case UserRole.guru:
        return 'Mengelola jadwal mengajar & soal CBT, materi PDF, tugas, kelas binaan, token ujian, absensi, dan E-Rapor.';
      case UserRole.kepalaSekolah:
        return 'Monitoring statistik sekolah, akademik, absensi, laporan CBT, evaluasi guru & persetujuan.';
      case UserRole.tu:
        return 'Mengelola persuratan, verifikasi SPP, data siswa, guru, kelas, jurusan, mapel & akun.';
      case UserRole.waliMurid:
        return 'Memantau profil anak, jadwal, tugas, nilai rapor, absensi, catatan pelanggaran, izin & SPP.';
    }
  }

  String get activeStatusLabel {
    switch (this) {
      case UserRole.siswa:
        return 'Hak Akses: Pembelajaran Pribadi';
      case UserRole.guru:
        return 'Hak Akses: Pendidik & Pembina Kelas';
      case UserRole.kepalaSekolah:
        return 'Hak Akses: Monitoring & Persetujuan';
      case UserRole.tu:
        return 'Hak Akses: Administrasi & Data Induk';
      case UserRole.waliMurid:
        return 'Hak Akses: Pemantauan Anak Terhubung';
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.siswa:
        return Icons.school_rounded;
      case UserRole.guru:
        return Icons.cast_for_education_rounded;
      case UserRole.kepalaSekolah:
        return Icons.account_balance_rounded;
      case UserRole.tu:
        return Icons.admin_panel_settings_rounded;
      case UserRole.waliMurid:
        return Icons.family_restroom_rounded;
    }
  }
}
