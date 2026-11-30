import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';
import '../auth/login_page.dart';
import '../siswa/ganti_sandi_page.dart';
import 'data_guru_page.dart';
import 'data_siswa_page.dart';
import 'jadwal_page.dart';
import 'layanan_tu_page.dart';
import 'manajemen_pengguna_page.dart';
import 'master_akademik_tu_page.dart';
import 'pengaturan_page.dart';

class TuDashboard extends StatefulWidget {
  const TuDashboard({super.key});

  @override
  State<TuDashboard> createState() => _TuDashboardState();
}

class _TuDashboardState extends State<TuDashboard> {
  int _selectedIndex = 0;
  int _layananInitialTab = 0;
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
    if (!_scrollController.hasClients) return;
    if (!_isBottomNavVisible) {
      setState(() => _isBottomNavVisible = true);
    }
  }

  String get _pageTitle {
    switch (_selectedIndex) {
      case 1:
        return 'Persuratan & Verifikasi SPP';
      case 2:
        return 'Data Induk Siswa & Mutasi';
      case 3:
        return 'Jadwal Pelajaran Sekolah';
      default:
        return 'Dashboard Tata Usaha';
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

  Widget _buildHome() {
    final adminItems = [
      AcademicQuickMenuItem(
        title: 'Persuratan & Arsip',
        meta: '2 Surat Diproses',
        icon: Icons.mark_email_read_outlined,
        onTap: () => setState(() {
          _layananInitialTab = 0;
          _selectedIndex = 1;
        }),
      ),
      AcademicQuickMenuItem(
        title: 'Verifikasi SPP & Berkas',
        meta: '2 Menunggu Cek',
        icon: Icons.receipt_long_rounded,
        onTap: () => setState(() {
          _layananInitialTab = 1;
          _selectedIndex = 1;
        }),
      ),
      AcademicQuickMenuItem(
        title: 'Data Induk Siswa',
        meta: '1.042 Siswa',
        icon: Icons.school_rounded,
        onTap: () => setState(() => _selectedIndex = 2),
      ),
      AcademicQuickMenuItem(
        title: 'Kelas, Jurusan & Mapel',
        meta: '4 Jurusan • 32 Kelas',
        icon: Icons.folder_copy_outlined,
        onTap: () => _openSubPage(
          'Kelas, Jurusan, Mapel & Dokumen',
          const MasterAkademikTuPage(),
        ),
      ),
      AcademicQuickMenuItem(
        title: 'Data Guru & GTK',
        meta: '64 GTK Aktif',
        icon: Icons.cast_for_education_rounded,
        onTap: () => _openSubPage('Data Guru & GTK', const DataGuruPage()),
      ),
      AcademicQuickMenuItem(
        title: 'Jadwal Pelajaran',
        meta: '32 Rombel Terjadwal',
        icon: Icons.calendar_month_rounded,
        onTap: () => setState(() => _selectedIndex = 3),
      ),
    ];

    final sistemItems = [
      AcademicQuickMenuItem(
        title: 'Akun & Reset Sandi',
        meta: '98% Akun Aktif',
        icon: Icons.manage_accounts_rounded,
        onTap: () => _openSubPage(
          'Manajemen Akun Pengguna',
          const ManajemenPenggunaPage(),
        ),
      ),
      AcademicQuickMenuItem(
        title: 'Pengaturan Token CBT',
        meta: '${SchoolDataStore.instance.daftarTokenCbt.length} Token Mapel',
        icon: Icons.vpn_key_rounded,
        onTap: () => _openSubPage(
          'Pengaturan Token & Ujian CBT',
          const PengaturanPage(initialSection: PengaturanSection.cbt),
        ),
      ),
      AcademicQuickMenuItem(
        title: 'Batas Poin & SP Siswa',
        meta: 'Ambang ${SchoolDataStore.instance.batasPoinPelanggaranSp} Poin',
        icon: Icons.gavel_rounded,
        onTap: () => _openSubPage(
          'Batas Poin Pelanggaran & SP',
          const PengaturanPage(initialSection: PengaturanSection.disiplin),
        ),
      ),
      AcademicQuickMenuItem(
        title: 'Radius GPS & Presensi',
        meta: '${SchoolDataStore.instance.radiusPresensiMeter.toInt()}m Radius',
        icon: Icons.location_on_rounded,
        onTap: () => _openSubPage(
          'Radius GPS & Jam Presensi',
          const PengaturanPage(initialSection: PengaturanSection.presensi),
        ),
      ),
    ];

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1020),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AcademicHeroBanner(
                  roleBadge: 'Tata Usaha',
                  title: 'SMKS PUGER JEMBER',
                  subtitle:
                      'Pelayanan Administrasi Sekolah, Persuratan, Keuangan & Data Induk',
                  personName: 'Rina Kusuma, S.Kom.',
                  highlightText:
                      'Kepala Urusan Tata Usaha • Semester Ganjil 2026/2027',
                  fallbackIcon: Icons.admin_panel_settings_rounded,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Administrasi & Data Akademik',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 10),
                AcademicQuickMenuGrid(items: adminItems),
                const SizedBox(height: 18),
                const Text(
                  'Akun & Konfigurasi Sistem',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 10),
                AcademicQuickMenuGrid(items: sistemItems),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AcademicRoleShell(
      roleBadge: 'Tata Usaha Aktif',
      pageTitle: _pageTitle,
      roleIcon: Icons.admin_panel_settings_rounded,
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
        AcademicShellTab(
          label: 'Surat & SPP',
          icon: Icons.mark_email_read_outlined,
          body: LayananTuPage(
            key: ValueKey('layanan_tu_$_layananInitialTab'),
            initialTab: _layananInitialTab,
          ),
        ),
        const AcademicShellTab(
          label: 'Data Siswa',
          icon: Icons.school_outlined,
          body: DataSiswaPage(),
        ),
        const AcademicShellTab(
          label: 'Jadwal',
          icon: Icons.calendar_month_outlined,
          body: JadwalPage(),
        ),
      ],
      secondaryActions: [
        AcademicShellAction(
          title: 'Data Kelas, Jurusan & Mapel',
          icon: Icons.folder_copy_outlined,
          onTap: () => _openSubPage(
            'Kelas, Jurusan, Mapel & Dokumen',
            const MasterAkademikTuPage(),
          ),
        ),
        AcademicShellAction(
          title: 'Data Guru & Kepegawaian (GTK)',
          icon: Icons.cast_for_education_rounded,
          onTap: () => _openSubPage('Data Guru & GTK', const DataGuruPage()),
        ),
        AcademicShellAction(
          title: 'Manajemen Akun Pengguna',
          icon: Icons.manage_accounts_rounded,
          onTap: () => _openSubPage(
            'Manajemen Akun Pengguna',
            const ManajemenPenggunaPage(),
          ),
        ),
        AcademicShellAction(
          title: 'Pengaturan Token & Ujian CBT',
          icon: Icons.vpn_key_rounded,
          onTap: () => _openSubPage(
            'Pengaturan Token & Ujian CBT',
            const PengaturanPage(initialSection: PengaturanSection.cbt),
          ),
        ),
        AcademicShellAction(
          title: 'Batas Poin & SP Siswa',
          icon: Icons.gavel_rounded,
          onTap: () => _openSubPage(
            'Batas Poin Pelanggaran & SP',
            const PengaturanPage(initialSection: PengaturanSection.disiplin),
          ),
        ),
        AcademicShellAction(
          title: 'Radius GPS & Jam Presensi',
          icon: Icons.location_on_rounded,
          onTap: () => _openSubPage(
            'Radius GPS & Jam Presensi',
            const PengaturanPage(initialSection: PengaturanSection.presensi),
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
