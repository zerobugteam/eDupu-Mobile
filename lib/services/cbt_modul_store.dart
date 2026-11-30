import 'package:flutter/foundation.dart';

import 'school_data_store.dart';

class CbtQuestion {
  final String pertanyaan;
  final List<String> pilihan;
  final int indeksBenar;

  const CbtQuestion({
    required this.pertanyaan,
    required this.pilihan,
    required this.indeksBenar,
  });
}

class CbtExamPacket {
  final String id;
  final String judul;
  final String jenis;
  final String mapel;
  final String kelas;
  String tokenWaliKelas;
  int durasiMenit;
  final bool acakSoal;
  String statusSoal;
  String? namaFilePdf;
  Uint8List? pdfBytes;
  final List<CbtQuestion> daftarSoal;
  int pelanggaran;
  int? nilaiTerakhir;
  bool selesai;
  bool terkunci;

  CbtExamPacket({
    required this.id,
    required this.judul,
    required this.jenis,
    required this.mapel,
    required this.kelas,
    required this.tokenWaliKelas,
    this.durasiMenit = 45,
    this.acakSoal = true,
    required this.statusSoal,
    this.namaFilePdf,
    this.pdfBytes,
    required this.daftarSoal,
    this.pelanggaran = 0,
    this.nilaiTerakhir,
    this.selesai = false,
    this.terkunci = false,
  });

  int get maxPelanggaran => SchoolDataStore.instance.cbtBatasPelanggaran;
  int get sisaKesempatan =>
      (maxPelanggaran - pelanggaran).clamp(0, maxPelanggaran);
}

class ModulBelajarItem {
  final String id;
  final String judul;
  final String kategori;
  final String mataPelajaran;
  final String kelas;
  final String namaFile;
  final String tanggalUpload;
  final String ringkasanIsi;
  final Uint8List? pdfBytes;
  String? namaFilePengumpulan;
  Uint8List? pdfBytesPengumpulan;
  String? waktuPengumpulan;

  ModulBelajarItem({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.mataPelajaran,
    required this.kelas,
    required this.namaFile,
    required this.tanggalUpload,
    required this.ringkasanIsi,
    this.pdfBytes,
    this.namaFilePengumpulan,
    this.pdfBytesPengumpulan,
    this.waktuPengumpulan,
  });
}

class CbtModulStore extends ChangeNotifier {
  CbtModulStore._();

  static final CbtModulStore instance = CbtModulStore._();

  final List<CbtExamPacket> daftarCbt = [
    CbtExamPacket(
      id: 'cbt-1',
      judul: 'Asesmen CBT Akuntansi Keuangan (AKL)',
      jenis: 'Soal Pembelajaran / Kuis CBT',
      mapel: 'Akuntansi Keuangan',
      kelas: 'XI AKL 1',
      tokenWaliKelas: 'AKL-XIAKL1-26',
      durasiMenit: 45,
      statusSoal: 'Aktif',
      namaFilePdf: 'Kuis_Akuntansi_Keuangan_CBT.pdf',
      daftarSoal: const [
        CbtQuestion(
          pertanyaan:
              'Akun kas kecil dengan metode dana tetap (imprest fund) akan dijurnal saat...',
          pilihan: [
            'Pengisian kembali dana kas kecil',
            'Setiap kali pembelian alat tulis harian',
            'Penerimaan surat masuk perusahaan',
            'Penghitungan stok bahan dapur',
          ],
          indeksBenar: 0,
        ),
        CbtQuestion(
          pertanyaan:
              'Laporan keuangan yang menggambarkan posisi aset, liabilitas, dan ekuitas pada tanggal tertentu adalah...',
          pilihan: [
            'Laporan Perubahan Modal',
            'Laporan Arus Kas',
            'Laporan Posisi Keuangan (Neraca)',
            'Rekonsiliasi Bank',
          ],
          indeksBenar: 2,
        ),
        CbtQuestion(
          pertanyaan:
              'Bukti transaksi pembelian barang dagang secara kredit yang diterbitkan penjual disebut...',
          pilihan: ['Kuitansi', 'Faktur (Invoice)', 'Nota Kontan', 'Cek'],
          indeksBenar: 1,
        ),
        CbtQuestion(
          pertanyaan:
              'Fungsi utama jurnal penyesuaian pada akhir periode akuntansi adalah...',
          pilihan: [
            'Menyesuaikan saldo akun agar mencerminkan nilai sebenarnya',
            'Menghapus seluruh transaksi bulan sebelumnya',
            'Menutup rekening bank perusahaan',
            'Mengubah kode akun menjadi huruf',
          ],
          indeksBenar: 0,
        ),
      ],
    ),
    CbtExamPacket(
      id: 'cbt-2',
      judul: 'Evaluasi Tengah Semester (UTS) Komputer Akuntansi',
      jenis: 'Pembuatan Soal UTS CBT',
      mapel: 'Komputer Akuntansi (MYOB & Accurate)',
      kelas: 'XI AKL 1',
      tokenWaliKelas: 'KOM-XIAKL1-26',
      durasiMenit: 60,
      statusSoal: 'Draft Siap Uji',
      daftarSoal: const [
        CbtQuestion(
          pertanyaan:
              'Menu pada software akuntansi MYOB untuk mencatat faktur penjualan barang secara kredit adalah...',
          pilihan: ['Sales -> Enter Sales', 'Banking -> Spend Money', 'Purchases -> Pay Bills', 'Accounts -> Record Journal'],
          indeksBenar: 0,
        ),
        CbtQuestion(
          pertanyaan:
              'Tarif Pajak Pertambahan Nilai (PPN) standar yang umumnya diatur pada tax code barang kena pajak adalah...',
          pilihan: ['2%', '5%', '10%', '11%'],
          indeksBenar: 3,
        ),
        CbtQuestion(
          pertanyaan:
              'Fitur pada software akuntansi untuk mencocokkan saldo kas di catatan pembukuan dengan rekening koran adalah...',
          pilihan: ['Reconcile Accounts', 'Backup Data', 'Item List', 'Payroll'],
          indeksBenar: 0,
        ),
      ],
    ),
    CbtExamPacket(
      id: 'cbt-3',
      judul: 'Kuis Manajemen Perkantoran & Tata Naskah (Kelas 10)',
      jenis: 'Kuis Produktif MPLB',
      mapel: 'Dasar Manajemen Perkantoran & Layanan Bisnis',
      kelas: 'X MPLB 1',
      tokenWaliKelas: 'MPLB-XMPLB1-26',
      durasiMenit: 60,
      statusSoal: 'Aktif',
      daftarSoal: const [
        CbtQuestion(
          pertanyaan: 'Sistem penyimpanan arsip berdasarkan urutan abjad nama instansi atau orang disebut...',
          pilihan: ['Sistem Abjad', 'Sistem Wilayah', 'Sistem Nomor', 'Sistem Kronologis'],
          indeksBenar: 0,
        ),
        CbtQuestion(
          pertanyaan: 'Buku yang digunakan untuk mencatat surat masuk dan surat keluar secara berurutan disebut...',
          pilihan: ['Kartu Kendali', 'Buku Agenda', 'Buku Ekspedisi', 'Lembar Disposisi'],
          indeksBenar: 1,
        ),
      ],
    ),
    CbtExamPacket(
      id: 'cbt-4',
      judul: 'Ujian Kejuruan Kuliner: Pastry & Bakery (Kelas 12)',
      jenis: 'Ujian Asesmen Kejuruan',
      mapel: 'Pengolahan Kue, Roti & Pastry Bakery',
      kelas: 'XII KL 1',
      tokenWaliKelas: 'KL-XIIKL1-26',
      durasiMenit: 60,
      statusSoal: 'Aktif',
      daftarSoal: const [
        CbtQuestion(
          pertanyaan: 'Bahan pengembang biologis utama dalam pembuatan adonan roti (yeast bread) adalah...',
          pilihan: ['Ragi instan (Saccharomyces cerevisiae)', 'Baking soda', 'Garam dapur', 'Gula halus'],
          indeksBenar: 0,
        ),
        CbtQuestion(
          pertanyaan: 'Teknik melipat lemak (roll-in fat) berulang ke dalam adonan dasar untuk membuat croissant disebut...',
          pilihan: ['Blanching', 'Laminating', 'Bain-marie', 'Caramelizing'],
          indeksBenar: 1,
        ),
      ],
    ),
  ];

  final List<ModulBelajarItem> daftarModul = [
    ModulBelajarItem(
      id: 'mod-1',
      judul: 'Modul 1: Siklus Akuntansi Perusahaan Dagang',
      kategori: 'Modul Ajar PDF',
      mataPelajaran: 'Akuntansi Keuangan',
      kelas: 'XI AKL 1',
      namaFile: 'Modul_Akuntansi_Keuangan_XI_AKL.pdf',
      tanggalUpload: '13 Nov 2026',
      ringkasanIsi:
          'Materi lengkap jurnal khusus perusahaan dagang, kartu persediaan FIFO/Average, dan penyusunan laporan keuangan di Lab AKL.',
    ),
    ModulBelajarItem(
      id: 'mod-2',
      judul: 'Kumpulan Soal Latihan & Pembahasan Praktikum Lembaga + MYOB',
      kategori: 'Bank Soal Latihan PDF',
      mataPelajaran: 'Praktikum Akuntansi Lembaga & Instansi Pemerintah',
      kelas: 'XI AKL 1',
      namaFile: 'Bank_Soal_Praktikum_AKL.pdf',
      tanggalUpload: '18 Nov 2026',
      ringkasanIsi:
          'Berisi 25 soal latihan berbasis kompetensi kejuruan AKL beserta studi kasus pembukuan kas bendahara dan setup database MYOB.',
    ),
  ];

  void unggahPdfCbt({
    required String cbtId,
    required String namaFilePdf,
    Uint8List? bytes,
  }) {
    final idx = daftarCbt.indexWhere((e) => e.id == cbtId);
    if (idx == -1) return;
    daftarCbt[idx].namaFilePdf = namaFilePdf;
    daftarCbt[idx].pdfBytes = bytes;
    daftarCbt[idx].statusSoal = 'Sudah Diunggah';
    notifyListeners();
  }

  CbtExamPacket buatPaketCbtBaru({
    required String judul,
    required String jenis,
    required String mapel,
    required String kelas,
    required String tokenWaliKelas,
    String? namaFilePdf,
    Uint8List? pdfBytes,
  }) {
    final packet = CbtExamPacket(
      id: 'cbt-${DateTime.now().millisecondsSinceEpoch}',
      judul: judul,
      jenis: jenis,
      mapel: mapel,
      kelas: kelas,
      tokenWaliKelas: tokenWaliKelas.trim().toUpperCase(),
      durasiMenit: 45,
      statusSoal: namaFilePdf != null ? 'Sudah Diunggah' : 'Aktif',
      namaFilePdf: namaFilePdf,
      pdfBytes: pdfBytes,
      daftarSoal: const [
        CbtQuestion(
          pertanyaan:
              'Soal 1 (Mengacu naskah PDF CBT Guru): Manakah langkah awal praktik sesuai prosedur K3 & SOP kejuruan?',
          pilihan: [
            'Memeriksa kelengkapan alat, bahan, dan standar keselamatan kerja',
            'Memulai praktik tanpa instruksi dan daftar periksa',
            'Mengabaikan pencatatan dokumen kerja siswa',
            'Meninggalkan area praktik sebelum pemeriksaan akhir',
          ],
          indeksBenar: 0,
        ),
        CbtQuestion(
          pertanyaan:
              'Soal 2 (Mengacu naskah PDF CBT Guru): Evaluasi akhir hasil praktik dinyatakan tuntas apabila...',
          pilihan: [
            'Hasil kerja rapi, akurat, dan memenuhi rubrik standar kompetensi',
            'Dokumen kerja tidak sesuai format yang ditetapkan',
            'Proses kerja tidak dapat diverifikasi ulang',
            'Tahapan pemeriksaan mutu dilewati',
          ],
          indeksBenar: 0,
        ),
        CbtQuestion(
          pertanyaan:
              'Soal 3 (Mengacu naskah PDF CBT Guru): Dokumentasi hasil kerja siswa pada pembelajaran digital wajib...',
          pilihan: [
            'Disimpan rapi dan diverifikasi guru pengampu',
            'Dihapus sebelum penilaian selesai',
            'Diserahkan tanpa identitas kelas',
            'Diabaikan pada akhir semester',
          ],
          indeksBenar: 0,
        ),
      ],
    );
    daftarCbt.insert(0, packet);
    notifyListeners();
    return packet;
  }

  void tambahModul({
    required String judul,
    required String kategori,
    required String mapel,
    required String kelas,
    required String namaFile,
    Uint8List? pdfBytes,
  }) {
    daftarModul.insert(
      0,
      ModulBelajarItem(
        id: 'mod-${DateTime.now().millisecondsSinceEpoch}',
        judul: judul,
        kategori: kategori,
        mataPelajaran: mapel,
        kelas: kelas,
        namaFile: namaFile,
        tanggalUpload: 'Hari Ini',
        ringkasanIsi:
            'Dokumen $kategori untuk kelas $kelas pada mata pelajaran $mapel. Siap dipelajari siswa.',
        pdfBytes: pdfBytes,
      ),
    );
    notifyListeners();
  }

  void hapusModul(String id) {
    daftarModul.removeWhere((m) => m.id == id);
    notifyListeners();
  }

  void kumpulkanPdfModul({
    required String modulId,
    required String namaFile,
    Uint8List? bytes,
  }) {
    final idx = daftarModul.indexWhere((m) => m.id == modulId);
    if (idx == -1) return;
    daftarModul[idx].namaFilePengumpulan = namaFile;
    daftarModul[idx].pdfBytesPengumpulan = bytes;
    daftarModul[idx].waktuPengumpulan = 'Baru saja diunggah';
    notifyListeners();
  }

  bool catatPelanggaranCbt(String cbtId) {
    final idx = daftarCbt.indexWhere((e) => e.id == cbtId);
    if (idx == -1) return false;
    final packet = daftarCbt[idx];
    packet.pelanggaran += 1;
    final batas = SchoolDataStore.instance.cbtBatasPelanggaran;
    if (packet.pelanggaran >= batas) {
      packet.terkunci = true;
      packet.selesai = true;
      packet.statusSoal = 'Terkunci (${batas}x Pelanggaran)';
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  void selesaikanCbt(String cbtId, int skor, {bool karenaPelanggaran = false}) {
    final idx = daftarCbt.indexWhere((e) => e.id == cbtId);
    if (idx == -1) return;
    final packet = daftarCbt[idx];
    packet.nilaiTerakhir = skor;
    packet.selesai = true;
    packet.terkunci = karenaPelanggaran;
    final batas = SchoolDataStore.instance.cbtBatasPelanggaran;
    packet.statusSoal =
        karenaPelanggaran ? 'Terkunci (${batas}x Pelanggaran)' : 'Selesai';
    notifyListeners();
  }

  void sesuaikanDenganPengaturanSekolah({
    int? durasiMenit,
  }) {
    for (final packet in daftarCbt) {
      packet.tokenWaliKelas = SchoolDataStore.instance.getTokenCbt(
        mapel: packet.mapel,
        kelas: packet.kelas,
      );
      if (durasiMenit != null && durasiMenit > 0) {
        packet.durasiMenit = durasiMenit;
      }
    }
    notifyListeners();
  }
}
