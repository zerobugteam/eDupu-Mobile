import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';
import '../auth/login_page.dart';
import 'absensi_siswa_page.dart';
import 'cbt_siswa_page.dart';
import 'daftar_ulang_page.dart';
import 'ganti_sandi_page.dart';
import 'magang_siswa_page.dart';
import 'nilai_siswa_page.dart';
import 'panduan_siswa_page.dart';

typedef InfoEntry = MapEntry<String, String>;

class SiswaDashboard extends StatefulWidget {
  const SiswaDashboard({super.key});

  @override
  State<SiswaDashboard> createState() => _SiswaDashboardState();
}

class _SiswaDashboardState extends State<SiswaDashboard> {
  int _selectedIndex = 0;
  late final ScrollController _scrollController;
  bool _isBottomNavVisible = true;

  final SchoolDataStore _schoolStore = SchoolDataStore.instance;

  @override
  void initState() {
    super.initState();
    _schoolStore.addListener(_onStoreChanged);
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _schoolStore.removeListener(_onStoreChanged);
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  void _scrollListener() {
    // Navigasi menu bawah selalu tetap tampil sesuai permintaan
    if (!_isBottomNavVisible) setState(() => _isBottomNavVisible = true);
  }

  static const List<InfoEntry> _dataPribadi = [
    MapEntry('NIK', '3509081405090004'),
    MapEntry('Tempat, Tanggal Lahir', 'JEMBER, 14-05-2009'),
    MapEntry('Jenis Kelamin', 'Laki-Laki'),
    MapEntry('No. Telepon / WA', '081229523471'),
    MapEntry('Email Sekolah', '20240108@smk-puger.sch.id'),
    MapEntry('Alamat Domisili',
        'Desa Puger Kulon, Dusun Gedangan, Kec. Puger / 68164'),
  ];

  static const List<InfoEntry> _dataAkademik = [
    MapEntry('NIS / NISN', '240108 / 0084129910'),
    MapEntry('Konsentrasi Keahlian', 'Akuntansi Keuangan Lembaga (AKL)'),
    MapEntry('Kelas / Semester', 'XI AKL 1  •  Semester 1 (Ganjil)'),
    MapEntry('Wali Kelas', 'Yogiswara, S.E., Gr.'),
    MapEntry('Pembimbing PKL', 'Lalitya Nindita Sahenda, S.Par.'),
    MapEntry('Tempat PKL / Prakerin', 'Koperasi Jasa Keuangan & BPR Puger'),
  ];

  String get _pageTitle {
    switch (_selectedIndex) {
      case 1:
        return 'Absensi Kehadiran';
      case 2:
        return 'Nilai & E-Rapor Semester';
      case 3:
        return 'Jadwal Pembelajaran & Ujian CBT';
      default:
        return 'Dashboard Murid';
    }
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _openSubPage(String title, Widget body) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AcademicSubPageScaffold(
          title: title,
          body: body,
          onGoHome: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
            if (mounted) setState(() => _selectedIndex = 0);
          },
        ),
      ),
    );
  }

  void _bukaProfilSaya() {
    _openSubPage(
      'Profil Saya',
      const AcademicProfilePage(
        firstTitle: 'Data Pribadi',
        firstEntries: _dataPribadi,
        secondTitle: 'Data Akademik & PKL',
        secondEntries: _dataAkademik,
      ),
    );
  }

  Widget _buildHome() {
    final siswa = _schoolStore.getSiswaByNis('240108') ?? _schoolStore.daftarSiswa.first;
    final menuCepat = [
      AcademicQuickMenuItem(
        title: 'Absensi Kehadiran',
        meta: '${siswa.statusKehadiran} ${siswa.presensiPersen.toInt()}%',
        icon: Icons.location_on_outlined,
        onTap: () => setState(() => _selectedIndex = 1),
      ),
      AcademicQuickMenuItem(
        title: 'Nilai & E-Rapor',
        meta: 'Rata-rata ${siswa.rataRataNilai}',
        icon: Icons.grade_outlined,
        onTap: () => setState(() => _selectedIndex = 2),
      ),
      AcademicQuickMenuItem(
        title: 'Jadwal & Ujian CBT',
        meta: 'Materi, Tugas & Ujian',
        icon: Icons.laptop_chromebook_rounded,
        onTap: () => setState(() => _selectedIndex = 3),
      ),
      AcademicQuickMenuItem(
        title: 'Magang / PKL',
        meta: 'Pelaksanaan & Daftar',
        icon: Icons.work_outline_rounded,
        onTap: () => _openSubPage('Magang / PKL', const MagangPage()),
      ),
      AcademicQuickMenuItem(
        title: 'SPP & Daftar Ulang',
        meta: siswa.isSppLunas ? 'SPP Lunas' : 'Perlu Pembayaran',
        icon: Icons.payments_outlined,
        onTap: () => _openSubPage(
          'SPP & Daftar Ulang',
          const DaftarUlangPage(initialTab: 0),
        ),
      ),
      AcademicQuickMenuItem(
        title: 'Panduan Siswa',
        meta: 'Peraturan & SOP',
        icon: Icons.menu_book_outlined,
        onTap: () => _openSubPage(
          'Panduan & Peraturan Siswa',
          const PanduanSiswaPage(),
        ),
      ),
    ];

    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.zero,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1020),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AcademicHeroBanner(
                    roleBadge: 'Murid Aktif',
                    title: 'SMKS PUGER JEMBER',
                    subtitle: 'Portal Akademik & Evaluasi CBT Murid',
                    personName: siswa.nama,
                    quickStats: [
                      AcademicHeroStatChip(
                        icon: Icons.fact_check_rounded,
                        label: 'Presensi Digital',
                        value: '${siswa.statusKehadiran} ${siswa.presensiPersen.toInt()}%',
                      ),
                      AcademicHeroStatChip(
                        icon: Icons.workspace_premium_rounded,
                        label: 'E-Rapor Semester',
                        value: 'Rata-rata ${siswa.rataRataNilai}',
                      ),
                      AcademicHeroStatChip(
                        icon: Icons.account_balance_wallet_rounded,
                        label: 'Status SPP',
                        value: siswa.isSppLunas ? 'Lunas' : 'Belum Lunas',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Menu Cepat Belajar',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 10),
                  AcademicQuickMenuGrid(items: menuCepat),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AcademicRoleShell(
      roleBadge: 'Murid Aktif',
      pageTitle: _pageTitle,
      roleIcon: Icons.school_rounded,
      selectedIndex: _selectedIndex,
      onTabSelected: (i) => setState(() => _selectedIndex = i),
      isBottomNavVisible: _isBottomNavVisible,
      onLogout: _logout,
      primaryTabs: [
        AcademicShellTab(
          label: 'Beranda',
          icon: Icons.dashboard_rounded,
          body: _buildHome(),
        ),
        const AcademicShellTab(
          label: 'Absensi',
          icon: Icons.location_on_outlined,
          body: AbsensiPage(),
        ),
        const AcademicShellTab(
          label: 'Nilai & Rapor',
          icon: Icons.grade_outlined,
          body: NilaiSemesterPage(),
        ),
        const AcademicShellTab(
          label: 'Jadwal & CBT',
          icon: Icons.laptop_chromebook_rounded,
          body: CbtSiswaPage(),
        ),
      ],
      secondaryActions: [
        AcademicShellAction(
          title: 'Profil Saya (Data Pribadi & Akademik)',
          icon: Icons.badge_outlined,
          onTap: _bukaProfilSaya,
        ),
        AcademicShellAction(
          title: 'Magang / PKL',
          icon: Icons.work_outline_rounded,
          onTap: () => _openSubPage('Magang / PKL', const MagangPage()),
        ),
        AcademicShellAction(
          title: 'SPP & Daftar Ulang',
          icon: Icons.payments_outlined,
          onTap: () => _openSubPage(
            'SPP & Daftar Ulang',
            const DaftarUlangPage(initialTab: 0),
          ),
        ),
        AcademicShellAction(
          title: 'Panduan & Peraturan Siswa',
          icon: Icons.menu_book_outlined,
          onTap: () => _openSubPage(
            'Panduan & Peraturan Siswa',
            const PanduanSiswaPage(),
          ),
        ),
        AcademicShellAction(
          title: 'Ganti Kata Sandi',
          icon: Icons.lock_reset_rounded,
          onTap: () => _openSubPage('Ganti Kata Sandi', const GantiSandiPage()),
        ),
      ],
    );
  }
}
