import 'package:flutter/foundation.dart';

class TokenCbtItem {
  final String id;
  final String tingkat; // 'Kelas 10 (X)', 'Kelas 11 (XI)', 'Kelas 12 (XII)'
  final String kelas; // 'X MPLB 1', 'X AKL 1', 'XI AKL 1', 'XI ULP 1', 'XII KL 1', 'XII AKL 1'
  final String mapel; // Nama mata pelajaran
  final String kodeMapel; // Singkatan mapel (AKL, MPLB, ULP, KL, MTK, dll.)
  String token;
  int durasiMenit;
  bool aktif;

  TokenCbtItem({
    required this.id,
    required this.tingkat,
    required this.kelas,
    required this.mapel,
    required this.kodeMapel,
    required this.token,
    this.durasiMenit = 60,
    this.aktif = true,
  });
}

class TugasSiswaItem {
  final String id;
  final String judul;
  final String mapel;
  final String kelas;
  final String deskripsi;
  final String tenggat;
  String status;
  String? catatanPengumpulan;
  String? namaFilePdfPengumpulan;
  Uint8List? pdfBytesPengumpulan;

  TugasSiswaItem({
    required this.id,
    required this.judul,
    required this.mapel,
    required this.kelas,
    required this.deskripsi,
    required this.tenggat,
    required this.status,
    this.catatanPengumpulan,
    this.namaFilePdfPengumpulan,
    this.pdfBytesPengumpulan,
  });
}

class PersetujuanKepsekItem {
  final String id;
  final String jenis;
  final String pengaju;
  final String ringkasan;
  String status;

  PersetujuanKepsekItem({
    required this.id,
    required this.jenis,
    required this.pengaju,
    required this.ringkasan,
    required this.status,
  });
}

class SyncSiswaItem {
  final String nisn;
  final String nis;
  final String nama;
  final String kelas;
  final String jurusan;
  final String waliKelas;
  String statusKehadiran; // 'Hadir', 'Izin', 'Sakit', 'Alfa'
  String jamMasukPulang;
  double presensiPersen;
  double rataRataNilai;
  String tagihanSpp; // 'Lunas (November 2026)' atau 'Belum Lunas (Nov 2026 - Rp 150.000)'
  String saldoUangSaku;
  String tugasAktif;
  String catatanSikap;
  String statusDapodik;
  String metodeBelajar;

  SyncSiswaItem({
    required this.nisn,
    required this.nis,
    required this.nama,
    required this.kelas,
    required this.jurusan,
    required this.waliKelas,
    required this.statusKehadiran,
    required this.jamMasukPulang,
    required this.presensiPersen,
    required this.rataRataNilai,
    required this.tagihanSpp,
    required this.saldoUangSaku,
    required this.tugasAktif,
    required this.catatanSikap,
    this.statusDapodik = 'Tervalidasi Dapodik & LMS',
    this.metodeBelajar = 'Pembelajaran Hybrid & Persiapan PKL',
  });

  bool get isSppLunas => !tagihanSpp.toLowerCase().contains('belum');
}

class SyncPelanggaranItem {
  final String id;
  final String nisn;
  final String tanggal;
  final String jenis;
  final String kategori;
  final String pembinaan;
  String status;

  SyncPelanggaranItem({
    required this.id,
    required this.nisn,
    required this.tanggal,
    required this.jenis,
    required this.kategori,
    required this.pembinaan,
    required this.status,
  });

  Map<String, String> toMap() => {
    'id': id,
    'tanggal': tanggal,
    'jenis': jenis,
    'kategori': kategori,
    'pembinaan': pembinaan,
    'status': status,
  };
}

class SyncNilaiMapelItem {
  final String nis;
  final String kode;
  final String mapel;
  final String kategori;
  final int kkm;
  double tugas;
  double uts;
  double uas;
  double praktik;

  SyncNilaiMapelItem({
    required this.nis,
    required this.kode,
    required this.mapel,
    required this.kategori,
    required this.kkm,
    required this.tugas,
    required this.uts,
    required this.uas,
    required this.praktik,
  });

  double get nilaiAkhir =>
      (tugas * 0.20) + (uts * 0.25) + (uas * 0.35) + (praktik * 0.20);

  String get predikat {
    final na = nilaiAkhir;
    if (na >= 85) return 'A';
    if (na >= 75) return 'B';
    if (na >= 65) return 'C';
    return 'D';
  }

  Map<String, dynamic> toMap() => {
    'kode': kode,
    'mapel': mapel,
    'kategori': kategori,
    'kkm': kkm,
    'tugas': tugas.toInt(),
    'uts': uts.toInt(),
    'uas': uas.toInt(),
    'praktik': praktik.toInt(),
  };
}

class SyncGtkItem {
  final String nip;
  final String nama;
  final String tugas;
  final String digital;
  String status;

  SyncGtkItem({
    required this.nip,
    required this.nama,
    required this.tugas,
    required this.digital,
    required this.status,
  });

  Map<String, String> toMap() => {
    'nip': nip,
    'nama': nama,
    'tugas': tugas,
    'digital': digital,
    'status': status,
  };
}

class SyncJadwalItem {
  final String hari;
  final String jam;
  final String mapel;
  final String kelas;
  final String guru;
  final String ruang;

  SyncJadwalItem({
    required this.hari,
    required this.jam,
    required this.mapel,
    required this.kelas,
    required this.guru,
    required this.ruang,
  });
}

class SchoolDataStore extends ChangeNotifier {
  SchoolDataStore._();

  static final SchoolDataStore instance = SchoolDataStore._();

  // 1. Data Terpusat Seluruh Siswa Sekolah
  final List<SyncSiswaItem> daftarSiswa = [
    SyncSiswaItem(
      nisn: '0084129910',
      nis: '240108',
      nama: 'Ahmad Zeki Saputra',
      kelas: 'XI AKL 1',
      jurusan: 'Akuntansi Keuangan Lembaga (AKL)',
      waliKelas: 'Yogiswara, S.E., Gr.',
      statusKehadiran: 'Hadir',
      jamMasukPulang: 'Masuk 06:48 WIB • Pulang 15:10 WIB',
      presensiPersen: 96.0,
      rataRataNilai: 85.4,
      tagihanSpp: 'Lunas (November 2026)',
      saldoUangSaku: 'Rp 25.000 / hari (Batas: Rp 30.000)',
      tugasAktif: '2 Tugas Aktif (Laporan Neraca & Praktikum MYOB)',
      catatanSikap: 'Baik • Aktif praktik di Lab Akuntansi Digital AKL',
      statusDapodik: 'Tervalidasi Dapodik & LMS',
      metodeBelajar: 'Pembelajaran Hybrid & Persiapan PKL',
    ),
    SyncSiswaItem(
      nisn: '0091234567',
      nis: '250012',
      nama: 'Nadia Kusuma Wardani',
      kelas: 'X MPLB 1',
      jurusan: 'Manajemen Perkantoran & Layanan Bisnis (MPLB)',
      waliKelas: 'Rina Lestari, S.Pd.',
      statusKehadiran: 'Hadir',
      jamMasukPulang: 'Masuk 06:42 WIB • Pulang 15:05 WIB',
      presensiPersen: 98.0,
      rataRataNilai: 88.2,
      tagihanSpp: 'Lunas (November 2026)',
      saldoUangSaku: 'Rp 40.000 / hari (Batas: Rp 35.000)',
      tugasAktif: '1 Proyek (Tata Naskah & Kearsipan Digital)',
      catatanSikap: 'Sangat Baik • Juara 2 Lomba Kompetensi Administrasi',
      statusDapodik: 'Tervalidasi Dapodik & LMS',
      metodeBelajar: 'Proyek Layanan Perkantoran',
    ),
    SyncSiswaItem(
      nisn: '0079988776',
      nis: '230188',
      nama: 'Bima Saputra',
      kelas: 'XII KL 1',
      jurusan: 'Kuliner (KL)',
      waliKelas: 'Hendra Wijaya, S.Pd.',
      statusKehadiran: 'Izin',
      jamMasukPulang: 'Surat izin orang tua terverifikasi',
      presensiPersen: 88.0,
      rataRataNilai: 81.5,
      tagihanSpp: 'Belum Lunas (Nov 2026 - Rp 150.000)',
      saldoUangSaku: 'Rp 15.000 / hari (Batas: Rp 25.000)',
      tugasAktif: '3 Tugas (Menu Kontinental & Tata Hidang)',
      catatanSikap: 'Perlu perhatian • 1 catatan keterlambatan',
      statusDapodik: 'Perlu verifikasi berkas mutasi',
      metodeBelajar: 'Remedial & Konseling Digital',
    ),
    SyncSiswaItem(
      nisn: '0095128831',
      nis: '240109',
      nama: 'Dewi Lestari',
      kelas: 'XI ULP 1',
      jurusan: 'Usaha Layanan Pariwisata (ULP)',
      waliKelas: 'Lalitya Nindita Sahenda, S.Par.',
      statusKehadiran: 'Hadir',
      jamMasukPulang: 'Masuk 06:50 WIB • Pulang 15:10 WIB',
      presensiPersen: 95.0,
      rataRataNilai: 86.0,
      tagihanSpp: 'Lunas (November 2026)',
      saldoUangSaku: 'Rp 20.000 / hari (Batas: Rp 25.000)',
      tugasAktif: '2 Tugas Aktif (Itinerary Wisata & Ticketing)',
      catatanSikap: 'Baik • Jurnal PKL Biro Wisata Terisi',
      statusDapodik: 'Tervalidasi Dapodik & LMS',
      metodeBelajar: 'Aktif Praktik Industri (DUDI)',
    ),
  ];

  // 2. Data Terpusat Pelanggaran & Catatan Sikap
  final List<SyncPelanggaranItem> daftarPelanggaran = [
    SyncPelanggaranItem(
      id: 'plg-1',
      nisn: '0084129910',
      tanggal: '19 Nov 2026',
      jenis: 'Terlambat Apel Pagi (07:10 WIB)',
      kategori: 'Pelanggaran Ringan • 5 Poin',
      pembinaan: 'Pembinaan lisan oleh Wali Kelas XI AKL 1',
      status: 'Terverifikasi',
    ),
    SyncPelanggaranItem(
      id: 'plg-2',
      nisn: '0084129910',
      tanggal: '11 Nov 2026',
      jenis: 'Atribut Dasi Sekolah Tidak Dipakai',
      kategori: 'Pelanggaran Tata Tertib • 5 Poin',
      pembinaan: 'Pengarahan seragam oleh Guru BK',
      status: 'Terverifikasi',
    ),
    SyncPelanggaranItem(
      id: 'plg-3',
      nisn: '0079988776',
      tanggal: '14 Nov 2026',
      jenis: 'Tidak Mengumpulkan Laporan Praktik Dapur Tepat Waktu',
      kategori: 'Pelanggaran Akademik • 10 Poin',
      pembinaan: 'Bimbingan khusus guru produktif Kuliner & wali kelas',
      status: 'Terverifikasi',
    ),
    SyncPelanggaranItem(
      id: 'plg-4',
      nisn: '0079988776',
      tanggal: '08 Nov 2026',
      jenis: 'Terlambat Jam Masuk 15 Menit',
      kategori: 'Pelanggaran Ringan • 5 Poin',
      pembinaan: 'Pencatatan guru piket',
      status: 'Terverifikasi',
    ),
  ];

  // 3. Data Terpusat Nilai Mata Pelajaran Siswa
  final List<SyncNilaiMapelItem> daftarNilai = [
    SyncNilaiMapelItem(
      nis: '240108',
      kode: 'AKL-01',
      mapel: 'Akuntansi Keuangan',
      kategori: 'Muatan Peminatan Kejuruan',
      kkm: 75,
      tugas: 88,
      uts: 85,
      uas: 90,
      praktik: 86,
    ),
    SyncNilaiMapelItem(
      nis: '240108',
      kode: 'AKL-02',
      mapel: 'Praktikum Akuntansi Lembaga & Instansi Pemerintah',
      kategori: 'Muatan Peminatan Kejuruan',
      kkm: 75,
      tugas: 85,
      uts: 84,
      uas: 87,
      praktik: 88,
    ),
    SyncNilaiMapelItem(
      nis: '240108',
      kode: 'AKL-03',
      mapel: 'Komputer Akuntansi (MYOB & Accurate)',
      kategori: 'Muatan Peminatan Kejuruan',
      kkm: 75,
      tugas: 86,
      uts: 83,
      uas: 88,
      praktik: 87,
    ),
    SyncNilaiMapelItem(
      nis: '240108',
      kode: 'NAS-01',
      mapel: 'Pendidikan Agama dan Budi Pekerti',
      kategori: 'Muatan Nasional',
      kkm: 75,
      tugas: 88,
      uts: 86,
      uas: 90,
      praktik: 85,
    ),
    SyncNilaiMapelItem(
      nis: '240108',
      kode: 'NAS-02',
      mapel: 'Matematika',
      kategori: 'Muatan Nasional',
      kkm: 75,
      tugas: 82,
      uts: 79,
      uas: 84,
      praktik: 80,
    ),
  ];

  // 4. Data Terpusat GTK (Guru & Tendik)
  final List<SyncGtkItem> daftarGtk = [
    SyncGtkItem(
      nip: 'NIP 19850512 201001 1 004',
      nama: 'Yogiswara, S.E., Gr.',
      tugas: 'Guru Produktif AKL • Wali Kelas XI AKL 1 (24 JP/Pekan)',
      digital: 'Modul PDF, E-Rapor & Pembimbing PKL Terhubung',
      status: 'Aktif',
    ),
    SyncGtkItem(
      nip: 'NIP 19940312 202012 2 014',
      nama: 'Lalitya Nindita Sahenda, S.Par.',
      tugas: 'Guru Produktif ULP & Wali Kelas XI ULP 1 • Pembimbing PKL',
      digital: 'Validasi Logbook PKL & Bank Soal Digital Aktif',
      status: 'Aktif / Jurnal Terisi',
    ),
    SyncGtkItem(
      nip: 'NIP 19910817 201903 2 008',
      nama: 'Rina Lestari, S.Pd.',
      tugas: 'Guru Produktif MPLB • Wali Kelas X MPLB 1',
      digital: 'Sinkronisasi nilai proyek semester ganjil 86%',
      status: 'Berlangsung',
    ),
    SyncGtkItem(
      nip: 'NIP 19890211 201604 1 005',
      nama: 'Hendra Wijaya, S.Pd.',
      tugas: 'Guru Produktif Kuliner • Wali Kelas XII KL 1',
      digital: 'Melengkapi unggah kisi-kisi UAS di LMS',
      status: 'Menunggu Verifikasi TU',
    ),
  ];

  // 5. Data Terpusat Jadwal Pelajaran Sekolah
  final List<SyncJadwalItem> daftarJadwal = [
    SyncJadwalItem(
      hari: 'Senin',
      jam: '07.00 - 09.15 WIB',
      mapel: 'Akuntansi Keuangan',
      kelas: 'XI AKL 1',
      guru: 'Yogiswara, S.E., Gr.',
      ruang: 'Lab. Akuntansi Digital AKL',
    ),
    SyncJadwalItem(
      hari: 'Senin',
      jam: '09.30 - 11.45 WIB',
      mapel: 'Komputer Akuntansi (MYOB & Accurate)',
      kelas: 'XI AKL 1',
      guru: 'Yogiswara, S.E., Gr.',
      ruang: 'Lab. Akuntansi Digital AKL',
    ),
    SyncJadwalItem(
      hari: 'Selasa',
      jam: '07.00 - 10.15 WIB',
      mapel: 'Praktikum Akuntansi Lembaga & Instansi Pemerintah',
      kelas: 'XI AKL 1',
      guru: 'Siti Aminah, S.Ak.',
      ruang: 'Ruang Perbankan Mini AKL',
    ),
    SyncJadwalItem(
      hari: 'Selasa',
      jam: '10.30 - 12.00 WIB',
      mapel: 'Matematika Terapan Kejuruan',
      kelas: 'XI AKL 1',
      guru: 'Budi Santoso, S.Pd.',
      ruang: 'Ruang Teori XI AKL 1',
    ),
    SyncJadwalItem(
      hari: 'Rabu',
      jam: '07.00 - 11.00 WIB',
      mapel: 'Produk Kreatif dan Kewirausahaan (PKK)',
      kelas: 'XI AKL 1',
      guru: 'Lalitya Nindita Sahenda, S.Par.',
      ruang: 'Ruang Teori XI AKL 1',
    ),
    SyncJadwalItem(
      hari: 'Kamis',
      jam: '07.00 - 10.15 WIB',
      mapel: 'Administrasi Pajak & Perpajakan',
      kelas: 'XI AKL 1',
      guru: 'Yogiswara, S.E., Gr.',
      ruang: 'Lab. Akuntansi Digital AKL',
    ),
    SyncJadwalItem(
      hari: 'Jumat',
      jam: '07.00 - 09.30 WIB',
      mapel: 'Praktik Mandiri & Bimbingan Karir PKL',
      kelas: 'XI AKL 1',
      guru: 'Yogiswara, S.E., Gr. & Guru BK',
      ruang: 'Ruang Perbankan Mini AKL',
    ),
  ];

  // 6. Data Terpusat Tugas Siswa
  final List<TugasSiswaItem> daftarTugas = [
    TugasSiswaItem(
      id: 'tgs-1',
      judul: 'Penyusunan Laporan Laba Rugi & Neraca Saldo',
      mapel: 'Akuntansi Keuangan',
      kelas: 'XI AKL 1',
      deskripsi:
          'Susun jurnal penyesuaian dan neraca lajur perusahaan dagang lalu unggah file PDF.',
      tenggat: 'Jumat, 27 Nov 2026',
      status: 'Sedang Dikerjakan',
    ),
    TugasSiswaItem(
      id: 'tgs-2',
      judul: 'Praktikum Input Transaksi Kas Masuk pada Accurate',
      mapel: 'Komputer Akuntansi (MYOB & Accurate)',
      kelas: 'XI AKL 1',
      deskripsi:
          'Ekspor rekap buku besar dan bukti transaksi periode November ke format PDF.',
      tenggat: 'Senin, 30 Nov 2026',
      status: 'Selesai',
      catatanPengumpulan: 'Dikumpulkan via LMS • Nilai 90',
    ),
  ];

  // 7. Data Terpusat Laporan Persetujuan Kepsek
  final List<PersetujuanKepsekItem> daftarPersetujuan = [
    PersetujuanKepsekItem(
      id: 'app-1',
      jenis: 'Penerbitan E-Rapor Semester Ganjil XI AKL 1',
      pengaju: 'Yogiswara, S.E., Gr. (Wali Kelas)',
      ringkasan: '34 murid selesai input nilai & capaian KKTP tuntas 94%.',
      status: 'Menunggu Verifikasi TU',
    ),
    PersetujuanKepsekItem(
      id: 'app-2',
      jenis: 'Pengajuan Surat Pengantar PKL Gelombang 2',
      pengaju: 'Tata Usaha & Pokja PKL',
      ringkasan: '18 murid penempatan mitra industri Jember & Banyuwangi.',
      status: 'Menunggu Verifikasi TU',
    ),
    PersetujuanKepsekItem(
      id: 'app-3',
      jenis: 'Pengadaan Bahan Praktik Dapur Kuliner & Perangkat Lab AKL',
      pengaju: 'Ketua Kompetensi Keahlian KL & AKL',
      ringkasan: 'Pengadaan bahan uji kompetensi pastry dan lisensi software akuntansi.',
      status: 'Disetujui',
    ),
  ];

  // Lookup data siswa, pelanggaran, dan nilai
  SyncSiswaItem? getSiswaByNisn(String nisn) {
    try {
      return daftarSiswa.firstWhere((s) => s.nisn == nisn);
    } catch (_) {
      return null;
    }
  }

  SyncSiswaItem? getSiswaByNis(String nis) {
    try {
      return daftarSiswa.firstWhere((s) => s.nis == nis);
    } catch (_) {
      return null;
    }
  }

  List<SyncPelanggaranItem> getPelanggaranByNisn(String nisn) {
    return daftarPelanggaran.where((p) => p.nisn == nisn).toList();
  }

  List<SyncNilaiMapelItem> getNilaiByNis(String nis) {
    return daftarNilai.where((n) => n.nis == nis).toList();
  }

  // Aksi pembaruan data tersinkron lintas peran
  /// 1. Sinkronisasi Presensi Siswa (Diinput Guru/Siswa -> Tersinkron ke Wali Murid, TU, Kepsek)
  void updatePresensi(String nis, String status, {String? jam}) {
    final idx = daftarSiswa.indexWhere((s) => s.nis == nis);
    if (idx != -1) {
      final s = daftarSiswa[idx];
      s.statusKehadiran = status;
      if (jam != null) {
        s.jamMasukPulang = jam;
      } else {
        if (status == 'Hadir') {
          s.jamMasukPulang = 'Masuk 06:48 WIB • Pulang 15:10 WIB';
        } else if (status == 'Izin') {
          s.jamMasukPulang = 'Surat izin terverifikasi wali kelas';
        } else if (status == 'Sakit') {
          s.jamMasukPulang = 'Keterangan medis/wali murid terkonfirmasi';
        } else {
          s.jamMasukPulang = 'Tanpa keterangan apel pagi';
        }
      }

      // Hitung ulang persentase presensi simulasi
      if (status == 'Hadir') {
        s.presensiPersen = (s.presensiPersen + 0.5).clamp(80.0, 100.0);
      } else if (status == 'Alfa') {
        s.presensiPersen = (s.presensiPersen - 1.5).clamp(60.0, 100.0);
      }
      notifyListeners();
    }
  }

  /// 2. Sinkronisasi Pembayaran SPP (Dikonfirmasi Wali Murid / TU -> Tersinkron ke Siswa & Kepsek)
  void bayarSpp(String nisn) {
    final idx = daftarSiswa.indexWhere((s) => s.nisn == nisn);
    if (idx != -1) {
      daftarSiswa[idx].tagihanSpp = 'Lunas (November 2026)';
      notifyListeners();
    }
  }

  /// 3. Sinkronisasi Nilai Rapor (Diinput Guru -> Tersinkron ke Siswa, Wali Murid, TU & Kepsek)
  void updateNilai(
    String nis,
    String mapel,
    double tugas,
    double uts,
    double uas,
    double praktik,
  ) {
    final idx = daftarNilai.indexWhere(
        (n) => n.nis == nis && n.mapel.toLowerCase() == mapel.toLowerCase());
    if (idx != -1) {
      daftarNilai[idx].tugas = tugas;
      daftarNilai[idx].uts = uts;
      daftarNilai[idx].uas = uas;
      daftarNilai[idx].praktik = praktik;
    } else {
      daftarNilai.add(
        SyncNilaiMapelItem(
          nis: nis,
          kode: 'AKL-NEW',
          mapel: mapel,
          kategori: 'Muatan Peminatan Kejuruan',
          kkm: 75,
          tugas: tugas,
          uts: uts,
          uas: uas,
          praktik: praktik,
        ),
      );
    }

    // Hitung ulang rata-rata nilai siswa
    final siswaNilaiList = getNilaiByNis(nis);
    if (siswaNilaiList.isNotEmpty) {
      final total = siswaNilaiList.fold(0.0, (sum, n) => sum + n.nilaiAkhir);
      final sIdx = daftarSiswa.indexWhere((s) => s.nis == nis);
      if (sIdx != -1) {
        daftarSiswa[sIdx].rataRataNilai =
            double.parse((total / siswaNilaiList.length).toStringAsFixed(1));
      }
    }
    notifyListeners();
  }

  /// 4. Sinkronisasi Catatan Pelanggaran Siswa (Dicatat Guru/BK -> Tersinkron ke Wali Murid, Siswa & Kepsek)
  void catatPelanggaran(
    String nisn, {
    required String jenis,
    required String kategori,
    required String pembinaan,
  }) {
    final now = DateTime.now();
    final tanggalStr = '${now.day} Nov ${now.year}';
    daftarPelanggaran.insert(
      0,
      SyncPelanggaranItem(
        id: 'plg-${DateTime.now().millisecondsSinceEpoch}',
        nisn: nisn,
        tanggal: tanggalStr,
        jenis: jenis,
        kategori: kategori,
        pembinaan: pembinaan,
        status: 'Terverifikasi',
      ),
    );

    // Update catatan sikap pada siswa
    final sIdx = daftarSiswa.indexWhere((s) => s.nisn == nisn);
    if (sIdx != -1) {
      daftarSiswa[sIdx].catatanSikap = 'Peringatan: $jenis ($pembinaan)';
    }
    notifyListeners();
  }

  /// 5. Sinkronisasi Tugas Siswa
  void tambahTugas({
    required String judul,
    required String mapel,
    required String kelas,
    required String deskripsi,
    String tenggat = 'Jumat Pekan Ini',
  }) {
    daftarTugas.insert(
      0,
      TugasSiswaItem(
        id: 'tgs-${DateTime.now().millisecondsSinceEpoch}',
        judul: judul,
        mapel: mapel,
        kelas: kelas,
        deskripsi: deskripsi,
        tenggat: tenggat,
        status: 'Sedang Dikerjakan',
      ),
    );
    notifyListeners();
  }

  void kumpulkanTugas(
    String id,
    String catatan, {
    String? namaFilePdf,
    Uint8List? pdfBytes,
  }) {
    final idx = daftarTugas.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    daftarTugas[idx].status = 'Selesai';
    daftarTugas[idx].catatanPengumpulan = catatan;
    if (namaFilePdf != null) {
      daftarTugas[idx].namaFilePdfPengumpulan = namaFilePdf;
      daftarTugas[idx].pdfBytesPengumpulan = pdfBytes;
    }
    notifyListeners();
  }

  /// 6. Sinkronisasi Persetujuan Kepsek
  void ubahStatusPersetujuan(String id, String statusBaru) {
    final idx = daftarPersetujuan.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    daftarPersetujuan[idx].status = statusBaru;
    notifyListeners();
  }

  // 7. Pengaturan Sistem Terpusat (CBT, Batas Pelanggaran & Presensi GPS)
  int cbtDurasiMenitDefault = 60;
  String cbtTokenAktif = 'AKL-XIAKL1-26';
  int cbtBatasPelanggaran = 3;
  int batasPoinPelanggaranSp = 100;
  double radiusPresensiMeter = 100.0;
  String jamMasukMaksimal = '07:00 WIB';
  String jamPulangMinimal = '15:00 WIB';
  bool geofencingWajibAktif = true;
  bool validasiSelfieAktif = true;

  // Pemetaan Token CBT Khusus Per Kelas
  final Map<String, String> tokenCbtPerKelas = {
    'XI AKL 1': 'AKL-XIAKL1-26',
    'X MPLB 1': 'MPLB-XMPLB1-26',
    'XI ULP 1': 'ULP-XIULP1-26',
    'XII KL 1': 'KL-XIIKL1-26',
  };

  final List<String> daftarTingkat = const [
    'Kelas 10 (X)',
    'Kelas 11 (XI)',
    'Kelas 12 (XII)',
  ];

  final List<String> daftarPilihanKelas = const [
    'X AKL 1',
    'X MPLB 1',
    'X ULP 1',
    'X KL 1',
    'XI AKL 1',
    'XI MPLB 1',
    'XI ULP 1',
    'XI KL 1',
    'XII AKL 1',
    'XII MPLB 1',
    'XII ULP 1',
    'XII KL 1',
  ];

  final Map<String, List<String>> mapelPerTingkat = const {
    'Kelas 10 (X)': [
      'Dasar-Dasar Akuntansi & Keuangan Lembaga',
      'Dasar Manajemen Perkantoran & Layanan Bisnis',
      'Dasar-Dasar Usaha Layanan Pariwisata',
      'Dasar-Dasar Kuliner & Pengolahan Pangan',
      'Matematika Umum Kelas 10',
      'Bahasa Indonesia Kelas 10',
      'Pendidikan Agama & Budi Pekerti',
    ],
    'Kelas 11 (XI)': [
      'Akuntansi Keuangan',
      'Praktikum Akuntansi Lembaga & Instansi Pemerintah',
      'Komputer Akuntansi (MYOB & Accurate)',
      'Teknologi Perkantoran & Kearsipan Digital',
      'Perencanaan & Pengelolaan Perjalanan Wisata',
      'Pengolahan & Penyajian Makanan Kontinental',
      'Matematika Terapan Kejuruan',
      'Bahasa Inggris Komunikasi Bisnis',
    ],
    'Kelas 12 (XII)': [
      'Administrasi Pajak & Perpajakan',
      'Otomatisasi Tata Kelola Kepegawaian & Layanan Bisnis',
      'Pemanduan Wisata (Tour Guiding) & MICE',
      'Pengolahan Kue, Roti & Pastry Bakery',
      'Produk Kreatif & Kewirausahaan (PKK)',
      'Simulasi Asesmen Standar Kompetensi Akhir',
    ],
  };

  // DAFTAR LENGKAP TOKEN CBT PER MATA PELAJARAN & KELAS (10-12)
  final List<TokenCbtItem> daftarTokenCbt = [
    // Kelas 11 (XI)
    TokenCbtItem(
      id: 'tok-1',
      tingkat: 'Kelas 11 (XI)',
      kelas: 'XI AKL 1',
      mapel: 'Akuntansi Keuangan',
      kodeMapel: 'AKL',
      token: 'AKL-XIAKL1-26',
      durasiMenit: 45,
    ),
    TokenCbtItem(
      id: 'tok-2',
      tingkat: 'Kelas 11 (XI)',
      kelas: 'XI AKL 1',
      mapel: 'Praktikum Akuntansi Lembaga & Instansi Pemerintah',
      kodeMapel: 'PAL',
      token: 'PAL-XIAKL1-26',
      durasiMenit: 60,
    ),
    TokenCbtItem(
      id: 'tok-3',
      tingkat: 'Kelas 11 (XI)',
      kelas: 'XI AKL 1',
      mapel: 'Komputer Akuntansi (MYOB & Accurate)',
      kodeMapel: 'KOM',
      token: 'KOM-XIAKL1-26',
      durasiMenit: 60,
    ),
    TokenCbtItem(
      id: 'tok-4',
      tingkat: 'Kelas 11 (XI)',
      kelas: 'XI AKL 1',
      mapel: 'Matematika Terapan Kejuruan',
      kodeMapel: 'MTK',
      token: 'MTK-XIAKL1-26',
      durasiMenit: 90,
    ),
    TokenCbtItem(
      id: 'tok-5',
      tingkat: 'Kelas 11 (XI)',
      kelas: 'XI ULP 1',
      mapel: 'Perencanaan & Pengelolaan Perjalanan Wisata',
      kodeMapel: 'ULP',
      token: 'ULP-XIULP1-26',
      durasiMenit: 60,
    ),

    // Kelas 10 (X)
    TokenCbtItem(
      id: 'tok-6',
      tingkat: 'Kelas 10 (X)',
      kelas: 'X MPLB 1',
      mapel: 'Dasar Manajemen Perkantoran & Layanan Bisnis',
      kodeMapel: 'MPLB',
      token: 'MPLB-XMPLB1-26',
      durasiMenit: 60,
    ),
    TokenCbtItem(
      id: 'tok-7',
      tingkat: 'Kelas 10 (X)',
      kelas: 'X MPLB 1',
      mapel: 'Matematika Umum Kelas 10',
      kodeMapel: 'MTK',
      token: 'MTK-XMPLB1-26',
      durasiMenit: 90,
    ),
    TokenCbtItem(
      id: 'tok-8',
      tingkat: 'Kelas 10 (X)',
      kelas: 'X AKL 1',
      mapel: 'Dasar-Dasar Akuntansi & Keuangan Lembaga',
      kodeMapel: 'AKL',
      token: 'AKL-XAKL1-26',
      durasiMenit: 45,
    ),

    // Kelas 12 (XII)
    TokenCbtItem(
      id: 'tok-9',
      tingkat: 'Kelas 12 (XII)',
      kelas: 'XII KL 1',
      mapel: 'Pengolahan Kue, Roti & Pastry Bakery',
      kodeMapel: 'KL',
      token: 'KL-XIIKL1-26',
      durasiMenit: 60,
    ),
    TokenCbtItem(
      id: 'tok-10',
      tingkat: 'Kelas 12 (XII)',
      kelas: 'XII MPLB 1',
      mapel: 'Otomatisasi Tata Kelola Kepegawaian & Layanan Bisnis',
      kodeMapel: 'MPLB',
      token: 'MPLB-XIIMPLB1-26',
      durasiMenit: 60,
    ),
    TokenCbtItem(
      id: 'tok-11',
      tingkat: 'Kelas 12 (XII)',
      kelas: 'XII AKL 1',
      mapel: 'Administrasi Pajak & Perpajakan',
      kodeMapel: 'AKL',
      token: 'AKL-XIIAKL1-26',
      durasiMenit: 90,
    ),
    TokenCbtItem(
      id: 'tok-12',
      tingkat: 'Kelas 12 (XII)',
      kelas: 'XII ULP 1',
      mapel: 'Pemanduan Wisata (Tour Guiding) & MICE',
      kodeMapel: 'ULP',
      token: 'ULP-XIIULP1-26',
      durasiMenit: 90,
    ),
  ];

  String getTokenCbtKelas(String kelas) {
    return tokenCbtPerKelas[kelas] ?? cbtTokenAktif;
  }

  String getTokenCbt({required String mapel, required String kelas}) {
    final cleanMapel = mapel.toLowerCase().trim();
    final cleanKelas = kelas.toLowerCase().trim();

    // 1. Pencocokan langsung kelas & mapel
    for (final t in daftarTokenCbt) {
      if (t.kelas.toLowerCase().trim() == cleanKelas &&
          t.mapel.toLowerCase().trim() == cleanMapel) {
        return t.token;
      }
    }

    // 2. Pencocokan parsial kode/nama mapel pada kelas yang sama
    for (final t in daftarTokenCbt) {
      if (t.kelas.toLowerCase().trim() == cleanKelas &&
          (cleanMapel.contains(t.kodeMapel.toLowerCase()) ||
              cleanMapel.contains(t.mapel.toLowerCase()) ||
              t.mapel.toLowerCase().contains(cleanMapel))) {
        return t.token;
      }
    }

    // 3. Fallback ke token per kelas
    return tokenCbtPerKelas[kelas] ?? cbtTokenAktif;
  }

  void simpanTokenCbtMapel({
    required String tingkat,
    required String kelas,
    required String mapel,
    required String kodeMapel,
    required String token,
    int durasiMenit = 60,
  }) {
    final clean = token.trim().toUpperCase();
    final idx = daftarTokenCbt.indexWhere(
      (t) => t.kelas == kelas && t.mapel == mapel,
    );
    if (idx != -1) {
      daftarTokenCbt[idx].token = clean;
      daftarTokenCbt[idx].durasiMenit = durasiMenit;
    } else {
      daftarTokenCbt.insert(
        0,
        TokenCbtItem(
          id: 'tok-${DateTime.now().millisecondsSinceEpoch}',
          tingkat: tingkat,
          kelas: kelas,
          mapel: mapel,
          kodeMapel: kodeMapel,
          token: clean,
          durasiMenit: durasiMenit,
        ),
      );
    }

    tokenCbtPerKelas[kelas] = clean;
    if (kelas == 'XI AKL 1') cbtTokenAktif = clean;

    notifyListeners();
  }

  void updateTokenCbtKelas(String kelas, String token) {
    final clean = token.trim().toUpperCase();
    tokenCbtPerKelas[kelas] = clean;
    if (kelas == 'XI AKL 1') {
      cbtTokenAktif = clean;
    }
    notifyListeners();
  }

  void updatePengaturanSistem({
    int? cbtDurasiMenit,
    String? cbtToken,
    String? kelasKhusus,
    int? cbtBatasPelanggaran,
    int? batasPoinPelanggaranSp,
    double? radiusPresensiMeter,
    String? jamMasukMaksimal,
    String? jamPulangMinimal,
    bool? geofencingWajibAktif,
    bool? validasiSelfieAktif,
  }) {
    if (cbtDurasiMenit != null && cbtDurasiMenit > 0) {
      cbtDurasiMenitDefault = cbtDurasiMenit;
    }
    if (cbtToken != null && cbtToken.trim().isNotEmpty) {
      final clean = cbtToken.trim().toUpperCase();
      cbtTokenAktif = clean;
      if (kelasKhusus != null && tokenCbtPerKelas.containsKey(kelasKhusus)) {
        tokenCbtPerKelas[kelasKhusus] = clean;
      }
    }
    if (cbtBatasPelanggaran != null && cbtBatasPelanggaran > 0) {
      this.cbtBatasPelanggaran = cbtBatasPelanggaran;
    }
    if (batasPoinPelanggaranSp != null && batasPoinPelanggaranSp > 0) {
      this.batasPoinPelanggaranSp = batasPoinPelanggaranSp;
    }
    if (radiusPresensiMeter != null && radiusPresensiMeter > 0) {
      this.radiusPresensiMeter = radiusPresensiMeter;
    }
    if (jamMasukMaksimal != null) {
      this.jamMasukMaksimal = jamMasukMaksimal;
    }
    if (jamPulangMinimal != null) {
      this.jamPulangMinimal = jamPulangMinimal;
    }
    if (geofencingWajibAktif != null) {
      this.geofencingWajibAktif = geofencingWajibAktif;
    }
    if (validasiSelfieAktif != null) {
      this.validasiSelfieAktif = validasiSelfieAktif;
    }
    notifyListeners();
  }
}
