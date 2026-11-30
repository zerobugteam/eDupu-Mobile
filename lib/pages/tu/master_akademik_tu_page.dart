import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/academic_widgets.dart';

class MasterAkademikTuPage extends StatefulWidget {
  const MasterAkademikTuPage({super.key});

  @override
  State<MasterAkademikTuPage> createState() => _MasterAkademikTuPageState();
}

class _MasterAkademikTuPageState extends State<MasterAkademikTuPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final daftarKelas = [
      ('X MPLB 1', 'Manajemen Perkantoran & Layanan Bisnis', 'Rina Lestari, S.Pd.', '36 Siswa', 'Aktif'),
      ('XI AKL 1', 'Akuntansi Keuangan Lembaga', 'Yogiswara, S.E., Gr.', '34 Siswa', 'Aktif'),
      ('XI ULP 1', 'Usaha Layanan Pariwisata', 'Lalitya Nindita Sahenda, S.Par.', '32 Siswa', 'Aktif'),
      ('XII KL 1', 'Kuliner', 'Hendra Wijaya, S.Pd.', '35 Siswa', 'Aktif'),
    ];

    final daftarJurusan = [
      ('AKL', 'Akuntansi Keuangan Lembaga (AKL)', '8 Rombel • Lab. Akuntansi Digital & Bank Mini', 'Terakreditasi A'),
      ('MPLB', 'Manajemen Perkantoran & Layanan Bisnis (MPLB)', '8 Rombel • Lab. Perkantoran Modern & Kearsipan', 'Terakreditasi A'),
      ('ULP', 'Usaha Layanan Pariwisata (ULP)', '8 Rombel • Lab. Ticketing & Simulasi Tour Guiding', 'Terakreditasi A'),
      ('KL', 'Kuliner (KL)', '8 Rombel • Dapur Praktik Kuliner & Pastry Bakery', 'Terakreditasi A'),
    ];

    final daftarMapel = [
      ('AKL-XI', 'Akuntansi Keuangan', 'Produktif AKL • 6 JP/Pekan', 'Aktif'),
      ('MPLB-XI', 'Teknologi Perkantoran & Kearsipan Digital', 'Produktif MPLB • 6 JP/Pekan', 'Aktif'),
      ('ULP-XI', 'Perencanaan & Pengelolaan Perjalanan Wisata', 'Produktif ULP • 6 JP/Pekan', 'Aktif'),
      ('KL-XI', 'Pengolahan & Penyajian Makanan Kontinental', 'Produktif KL • 6 JP/Pekan', 'Aktif'),
      ('NAS-MTK', 'Matematika Terapan', 'Muatan Nasional • 4 JP/Pekan', 'Aktif'),
    ];

    final daftarDokumen = [
      ('SK Pembagian Tugas Mengajar Ganjil 2026/2027', 'Nomor: 800/042/SMKS-PGR/2026', 'Terverifikasi'),
      ('Kalender Pendidikan & Jadwal CBT Semester 1', 'Berlaku Juli – Desember 2026', 'Aktif'),
      ('Dokumen Kurikulum Satuan Pendidikan (KSP)', 'Kurikulum Merdeka • SMK Pusat Keunggulan', 'Lengkap'),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.muted,
                    indicatorColor: AppColors.primary,
                    tabs: const [
                      Tab(text: 'Data Kelas'),
                      Tab(text: 'Jurusan'),
                      Tab(text: 'Mata Pelajaran'),
                      Tab(text: 'Tahun Ajaran & Dokumen'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 520,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // TAB 1: DATA KELAS
                      SingleChildScrollView(
                        child: AcademicSectionCard(
                          title: 'Data Rombongan Belajar (Kelas)',
                          subtitle: 'Daftar kelas aktif beserta wali kelas dan jumlah murid.',
                          icon: Icons.meeting_room_outlined,
                          children: [
                            for (final k in daftarKelas)
                              _rowCard(
                                k.$1,
                                '${k.$2} • Wali: ${k.$3}',
                                k.$4,
                                k.$5,
                              ),
                          ],
                        ),
                      ),
                      // TAB 2: JURUSAN
                      SingleChildScrollView(
                        child: AcademicSectionCard(
                          title: 'Konsentrasi Keahlian / Jurusan',
                          subtitle: 'Kompetensi keahlian di SMKS Puger Jember.',
                          icon: Icons.engineering_outlined,
                          children: [
                            for (final j in daftarJurusan)
                              _rowCard(
                                '${j.$1}: ${j.$2}',
                                j.$3,
                                j.$4,
                                'Aktif',
                              ),
                          ],
                        ),
                      ),
                      // TAB 3: MATA PELAJARAN
                      SingleChildScrollView(
                        child: AcademicSectionCard(
                          title: 'Daftar Mata Pelajaran Kurikulum',
                          subtitle: 'Kode mapel, kelompok muatan, dan alokasi jam pelajaran.',
                          icon: Icons.menu_book_rounded,
                          children: [
                            for (final m in daftarMapel)
                              _rowCard(
                                m.$2,
                                m.$3,
                                m.$1,
                                m.$4,
                              ),
                          ],
                        ),
                      ),
                      // TAB 4: TAHUN AJARAN & DOKUMEN SEKOLAH
                      SingleChildScrollView(
                        child: Column(
                          children: [
                            AcademicSectionCard(
                              title: 'Tahun Ajaran & Semester',
                              subtitle: 'Periode akademik yang dikelola Tata Usaha.',
                              icon: Icons.date_range_rounded,
                              children: [
                                _rowCard(
                                  'Tahun Ajaran 2026/2027 (Semester Ganjil)',
                                  'Periode berjalan • E-Rapor & CBT Aktif',
                                  'Semester 1',
                                  'Aktif',
                                ),
                                _rowCard(
                                  'Tahun Ajaran 2025/2026 (Semester Genap)',
                                  'Arsip nilai, kenaikan kelas & kelulusan',
                                  'Semester 2',
                                  'Selesai',
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            AcademicSectionCard(
                              title: 'Arsip Dokumen Sekolah',
                              subtitle: 'Dokumen resmi operasional & administrasi sekolah.',
                              icon: Icons.folder_copy_outlined,
                              children: [
                                for (final d in daftarDokumen)
                                  _rowCard(d.$1, d.$2, 'Arsip Digital', d.$3),
                              ],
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

  Widget _rowCard(String title, String subtitle, String meta, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: AppColors.text,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AcademicStatusBadge(status: status, compact: true),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          Text(
            meta,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
        ],
      ),
    );
  }
}
