import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';
import '../auth/login_page.dart';
import '../siswa/ganti_sandi_page.dart';
import '../tu/data_guru_page.dart';
import '../tu/data_siswa_page.dart';
import 'akademik_pembelajaran_page.dart';
import 'keuangan_layanan_page.dart';
import 'kinerja_gtk_admin_page.dart';
import 'laporan_persetujuan_page.dart';
import 'ringkasan_kehadiran_page.dart';

class KepsekDashboard extends StatefulWidget {
  const KepsekDashboard({super.key});

  @override
  State<KepsekDashboard> createState() => _KepsekDashboardState();
}

class _KepsekDashboardState extends State<KepsekDashboard> {
  int _selectedIndex = 0;
  late final ScrollController _scrollController;
  bool _isBottomNavVisible = true;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedPeriode = 'Semester Ganjil 2026/2027';
  String _selectedRombel = 'Semua Rombel';

  final List<String> _periodeList = const [
    'Semester Ganjil 2026/2027',
    'Bulan November 2026',
    'Minggu Ini',
  ];

  final List<String> _rombelList = const [
    'Semua Rombel',
    'X MPLB 1',
    'XI AKL 1',
    'XI ULP 1',
    'XII KL 1',
    'XII AKL 1',
  ];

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
    _searchController.dispose();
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

  static const List<_MenuCepatItem> _menuGrafik = [
    _MenuCepatItem(
      judul: 'Ringkasan Kehadiran',
      kataKunci: 'kehadiran hadir absen rombel guru tendik',
      ringkasan: 'Hadir murid 95,4% • Ketepatan guru & tendik 96,8%',
      nilai: '95,4%',
      status: 'Optimal',
      metode: 'Presensi Geofencing & Biometrik',
      persen: 0.954,
      tren: [0.91, 0.93, 0.925, 0.95, 0.954],
      indexMenu: 2,
    ),
    _MenuCepatItem(
      judul: 'Akademik & Pembelajaran',
      kataKunci: 'akademik nilai kelas perhatian khusus',
      ringkasan: 'Isi nilai 84% • Rata-rata 82,6 • 14 murid perhatian',
      nilai: '84%',
      status: 'Berlangsung',
      metode: 'E-Rapor & LMS Kurikulum Merdeka',
      persen: 0.84,
      tren: [0.58, 0.66, 0.74, 0.80, 0.84],
      indexMenu: 1,
    ),
    _MenuCepatItem(
      judul: 'Keuangan & Layanan BK',
      kataKunci: 'keuangan tagihan anggaran bk orang tua',
      ringkasan: 'Serapan/tagihan 78% • BK 12/14 selesai',
      nilai: '78%',
      status: 'Dalam Proses',
      metode: 'VA Sekolah & Layanan BK',
      persen: 0.78,
      tren: [0.48, 0.57, 0.66, 0.73, 0.78],
      indexMenu: 3,
    ),
  ];

  List<_MenuCepatItem> get _menuTersaring {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _menuGrafik;
    return _menuGrafik.where((m) {
      return m.judul.toLowerCase().contains(q) ||
          m.kataKunci.toLowerCase().contains(q) ||
          m.ringkasan.toLowerCase().contains(q);
    }).toList();
  }

  String get _pageTitle {
    switch (_selectedIndex) {
      case 1:
        return 'Akademik & Pembelajaran';
      case 2:
        return 'Ringkasan Kehadiran';
      case 3:
        return 'Keuangan & Layanan';
      default:
        return 'Dashboard Kepala Sekolah';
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
    final items = _menuTersaring;
    final totalSiswa = _schoolStore.daftarSiswa.length;
    final totalHadir = _schoolStore.daftarSiswa.where((s) => s.statusKehadiran == 'Hadir').length;
    final persenKehadiran = totalSiswa > 0 ? (totalHadir / totalSiswa * 100).toStringAsFixed(1) : '95.4';
    final totalLunas = _schoolStore.daftarSiswa.where((s) => s.isSppLunas).length;
    final persenSpp = totalSiswa > 0 ? ((totalLunas / totalSiswa) * 100).toInt() : 75;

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
                    roleBadge: 'Kepala Sekolah',
                    title: 'SMKS PUGER JEMBER',
                    subtitle: 'Ringkasan Eksekutif Pendidikan Digital',
                    personName: 'Drs. H. Kepala Sekolah, M.Pd.',
                    highlightText: '$_selectedPeriode  •  $_selectedRombel',
                    fallbackIcon: Icons.account_balance_rounded,
                    quickStats: [
                      AcademicHeroStatChip(
                        icon: Icons.fact_check_rounded,
                        label: 'Kehadiran Murid',
                        value: '$persenKehadiran% Optimal',
                      ),
                      AcademicHeroStatChip(
                        icon: Icons.auto_graph_rounded,
                        label: 'Progres E-Rapor',
                        value: '84% Terisi',
                      ),
                      AcademicHeroStatChip(
                        icon: Icons.account_balance_wallet_rounded,
                        label: 'Serapan SPP',
                        value: '$persenSpp% Terbayar',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.surface,
                      hintText:
                          'Cari ringkasan: kehadiran, nilai, bk, keuangan...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 240,
                        child: DropdownButton<String>(
                          value: _selectedPeriode,
                          isExpanded: true,
                          isDense: true,
                          items: _periodeList
                              .map((p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p,
                                      overflow: TextOverflow.ellipsis)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedPeriode = val);
                            }
                          },
                        ),
                      ),
                      SizedBox(
                        width: 170,
                        child: DropdownButton<String>(
                          value: _selectedRombel,
                          isExpanded: true,
                          isDense: true,
                          items: _rombelList
                              .map((r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(r,
                                      overflow: TextOverflow.ellipsis)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedRombel = val);
                            }
                          },
                        ),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.approval_rounded, size: 16),
                        label: const Text('Persetujuan & Laporan CBT'),
                        onPressed: () => _openSubPage(
                          'Laporan CBT & Persetujuan',
                          const LaporanPersetujuanPage(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text('Grafik tidak ditemukan.')),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          for (int k = 0; k < items.length; k++) ...[
                            () {
                              final item = items[k];
                              return InkWell(
                                onTap: () => setState(
                                    () => _selectedIndex = item.indexMenu),
                                borderRadius: BorderRadius.circular(14),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            item.judul,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.text,
                                            ),
                                          ),
                                          AcademicStatusBadge(
                                            status: item.status,
                                            compact: true,
                                          ),
                                          Text(
                                            item.nilai,
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF0F294A),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${item.metode} • ${item.ringkasan}',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      SizedBox(
                                        height: 34,
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: List.generate(
                                              item.tren.length, (i) {
                                            final h = (item.tren[i] * 32)
                                                .clamp(6.0, 32.0);
                                            return Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 3,
                                                ),
                                                child: Container(
                                                  height: h,
                                                  decoration: BoxDecoration(
                                                    color: i ==
                                                            item.tren.length -
                                                                1
                                                        ? const Color(
                                                            0xFF0F294A)
                                                        : const Color(
                                                            0xFF93C5FD),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            4),
                                                  ),
                                                ),
                                              ),
                                            );
                                          }),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      LinearProgressIndicator(
                                        value: item.persen,
                                        minHeight: 6,
                                        backgroundColor:
                                            const Color(0xFFE2E8F0),
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                          Color(0xFF1E3A8A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }(),
                            if (k != items.length - 1)
                              const Divider(height: 1, color: AppColors.border),
                          ],
                        ],
                      ),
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
      roleBadge: 'Kepala Sekolah',
      pageTitle: _pageTitle,
      roleIcon: Icons.account_balance_rounded,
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
          label: 'Akademik',
          icon: Icons.menu_book_outlined,
          body: AkademikPembelajaranPage(
            periode: _selectedPeriode,
            rombel: _selectedRombel,
          ),
        ),
        AcademicShellTab(
          label: 'Kehadiran',
          icon: Icons.fact_check_outlined,
          body: RingkasanKehadiranPage(
            periode: _selectedPeriode,
            rombel: _selectedRombel,
          ),
        ),
        AcademicShellTab(
          label: 'Layanan',
          icon: Icons.account_balance_wallet_outlined,
          body: KeuanganLayananPage(
            periode: _selectedPeriode,
            rombel: _selectedRombel,
          ),
        ),
      ],
      secondaryActions: [
        AcademicShellAction(
          title: 'Laporan CBT, Evaluasi Guru & Persetujuan',
          icon: Icons.assessment_outlined,
          onTap: () => _openSubPage(
            'Laporan CBT & Persetujuan',
            const LaporanPersetujuanPage(),
          ),
        ),
        AcademicShellAction(
          title: 'Kinerja GTK & Administrasi',
          icon: Icons.badge_outlined,
          onTap: () => _openSubPage(
            'Kinerja GTK & Administrasi',
            KinerjaGtkAdminPage(
              periode: _selectedPeriode,
              rombel: _selectedRombel,
            ),
          ),
        ),
        AcademicShellAction(
          title: 'Data Induk Siswa Sekolah',
          icon: Icons.school_outlined,
          onTap: () => _openSubPage('Data Induk Siswa', const DataSiswaPage()),
        ),
        AcademicShellAction(
          title: 'Data Guru & Tenaga Kependidikan',
          icon: Icons.cast_for_education_outlined,
          onTap: () => _openSubPage('Data Guru & GTK', const DataGuruPage()),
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

class _MenuCepatItem {
  final String judul;
  final String kataKunci;
  final String ringkasan;
  final String nilai;
  final String status;
  final String metode;
  final double persen;
  final List<double> tren;
  final int indexMenu;

  const _MenuCepatItem({
    required this.judul,
    required this.kataKunci,
    required this.ringkasan,
    required this.nilai,
    required this.status,
    required this.metode,
    required this.persen,
    required this.tren,
    required this.indexMenu,
  });
}
