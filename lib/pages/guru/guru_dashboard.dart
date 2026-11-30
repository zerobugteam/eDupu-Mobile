import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';
import '../auth/login_page.dart';
import '../siswa/ganti_sandi_page.dart';
import 'absensi_guru_page.dart';
import 'absensi_siswa_page.dart';
import 'input_modul_pdf_page.dart';
import 'input_nilai_page.dart';
import 'jadwal_mengajar_page.dart';
import 'kelas_saya_page.dart';
import 'monitoring_pkl_page.dart';
import 'tugas_materi_page.dart';

typedef InfoEntry = MapEntry<String, String>;

class GuruDashboard extends StatefulWidget {
  const GuruDashboard({super.key});

  @override
  State<GuruDashboard> createState() => _GuruDashboardState();
}

class _GuruDashboardState extends State<GuruDashboard> {
  int _selectedIndex = 0;
  late final ScrollController _scrollController;
  bool _isBottomNavVisible = true;

  @override
  void initState() {
    super.initState();
    SchoolDataStore.instance.addListener(_onStoreChanged);
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    SchoolDataStore.instance.removeListener(_onStoreChanged);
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

  static const List<InfoEntry> _dataKepegawaian = [
    MapEntry('NIP / ID Guru', '19850512 201001 1 004'),
    MapEntry('Jabatan', 'Guru Produktif AKL'),
    MapEntry('Konsentrasi Keahlian', 'Akuntansi Keuangan Lembaga (AKL)'),
    MapEntry('No. Telepon / WA', '081234567890'),
    MapEntry('Email Kedinasan', 'yogiswara@smk-puger.sch.id'),
    MapEntry('Alamat Domisili', 'Jember, Jawa Timur'),
  ];

  static const List<InfoEntry> _dataMengajar = [
    MapEntry('Kelas Diampu', 'XI AKL 1, XII AKL 1'),
    MapEntry('Mata Pelajaran', 'Akuntansi Keuangan, Komputer Akuntansi (MYOB)'),
    MapEntry('Total Jam Mengajar', '24 Jam / Pekan'),
    MapEntry('Status Keaktifan', 'Aktif / Semester Ganjil 2026/2027'),
  ];

  String get _pageTitle {
    switch (_selectedIndex) {
      case 1:
        return 'Jadwal, Soal CBT & PKL';
      case 2:
        return 'Kelas Binaan & E-Rapor';
      case 3:
        return 'Absensi Kehadiran Guru';
      default:
        return 'Dashboard Guru';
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
      'Profil Guru',
      const AcademicProfilePage(
        firstTitle: 'Data Kepegawaian',
        firstEntries: _dataKepegawaian,
        secondTitle: 'Informasi Mengajar',
        secondEntries: _dataMengajar,
      ),
    );
  }

  Widget _buildHome() {
    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.zero,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1020),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AcademicHeroBanner(
                    roleBadge: 'Guru Aktif',
                    title: 'SMKS PUGER JEMBER',
                    subtitle: 'Portal Akademik, Jadwal CBT & Penilaian Pendidik',
                    personName: 'Yogiswara, S.E., Gr.',
                    highlightText: 'Guru Produktif AKL  •  Kelas XI & XII AKL 1',
                    fallbackIcon: Icons.cast_for_education_rounded,
                    quickStats: [
                      const AcademicHeroStatChip(
                        icon: Icons.schedule_rounded,
                        label: 'Beban Mengajar',
                        value: '24 JP / Pekan',
                      ),
                      const AcademicHeroStatChip(
                        icon: Icons.grading_rounded,
                        label: 'Input E-Rapor',
                        value: 'Berlangsung 84%',
                      ),
                      AcademicHeroStatChip(
                        icon: Icons.vpn_key_rounded,
                        label: 'Token CBT Aktif',
                        value: SchoolDataStore.instance.getTokenCbt(
                          mapel: 'Akuntansi Keuangan',
                          kelas: 'XI AKL 1',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Menu Cepat Mengajar',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 10),
                  AcademicQuickMenuGrid(
                    items: [
                      AcademicQuickMenuItem(
                        title: 'Jadwal & CBT',
                        meta: 'Atur Jadwal & Token',
                        icon: Icons.calendar_month_rounded,
                        onTap: () => setState(() => _selectedIndex = 1),
                      ),
                      AcademicQuickMenuItem(
                        title: 'Kelas & Rapor',
                        meta: 'Pantau Rombel',
                        icon: Icons.groups_rounded,
                        onTap: () => setState(() => _selectedIndex = 2),
                      ),
                      AcademicQuickMenuItem(
                        title: 'Absensi Guru',
                        meta: 'Presensi Harian',
                        icon: Icons.location_on_rounded,
                        onTap: () => setState(() => _selectedIndex = 3),
                      ),
                      AcademicQuickMenuItem(
                        title: 'Input Nilai Siswa',
                        meta: 'Tugas, UTS & UAS',
                        icon: Icons.grading_rounded,
                        onTap: () => _openSubPage(
                          'Input Nilai Siswa',
                          const InputNilaiPage(),
                        ),
                      ),
                      AcademicQuickMenuItem(
                        title: 'Modul & Soal PDF',
                        meta: 'Unggah Materi',
                        icon: Icons.picture_as_pdf_rounded,
                        onTap: () => _openSubPage(
                          'Modul Ajar & Bank Soal PDF',
                          const InputModulPdfPage(),
                        ),
                      ),
                      AcademicQuickMenuItem(
                        title: 'Profil Guru',
                        meta: 'Data Kepegawaian',
                        icon: Icons.badge_outlined,
                        onTap: _bukaProfilSaya,
                      ),
                    ],
                  ),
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
      roleBadge: 'Guru Aktif',
      pageTitle: _pageTitle,
      roleIcon: Icons.cast_for_education_rounded,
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
          label: 'Jadwal & CBT',
          icon: Icons.calendar_month_outlined,
          body: JadwalMengajarPage(),
        ),
        const AcademicShellTab(
          label: 'Kelas & Rapor',
          icon: Icons.groups_outlined,
          body: KelasSayaPage(),
        ),
        const AcademicShellTab(
          label: 'Absensi Guru',
          icon: Icons.location_on_outlined,
          body: AbsensiGuruPage(),
        ),
      ],
      secondaryActions: [
        AcademicShellAction(
          title: 'Profil Saya (Data Kepegawaian)',
          icon: Icons.badge_outlined,
          onTap: _bukaProfilSaya,
        ),
        AcademicShellAction(
          title: 'Unggah Modul Ajar & Soal PDF Siswa',
          icon: Icons.picture_as_pdf_rounded,
          onTap: () => _openSubPage(
            'Modul Ajar & Bank Soal PDF',
            const InputModulPdfPage(),
          ),
        ),
        AcademicShellAction(
          title: 'Buat Tugas & Pantau Pengumpulan',
          icon: Icons.assignment_add,
          onTap: () => _openSubPage('Tugas Siswa', const TugasMateriPage()),
        ),
        AcademicShellAction(
          title: 'Input Nilai Tugas, UTS, UAS & Praktik',
          icon: Icons.grading_rounded,
          onTap: () => _openSubPage('Input Nilai Siswa', const InputNilaiPage()),
        ),
        AcademicShellAction(
          title: 'Absensi Siswa per Rombel',
          icon: Icons.how_to_reg_outlined,
          onTap: () =>
              _openSubPage('Absensi Siswa', const AbsensiSiswaPage()),
        ),
        AcademicShellAction(
          title: 'Monitoring PKL / Magang Siswa',
          icon: Icons.work_outline_rounded,
          onTap: () =>
              _openSubPage('Monitoring PKL', const MonitoringPklPage()),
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
