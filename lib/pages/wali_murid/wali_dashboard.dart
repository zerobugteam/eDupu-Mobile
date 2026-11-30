import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';
import '../auth/login_page.dart';
import '../siswa/ganti_sandi_page.dart';
import 'akademik_belajar_page.dart';
import 'kehadiran_disiplin_page.dart';
import 'keuangan_transaksi_page.dart';
import 'komunikasi_profil_page.dart';
import 'verifikasi_nisn_page.dart';

class _DataAnak {
  final String nama;
  final String nisn;
  final String kelas;
  final String jurusan;
  final String statusKehadiran;
  final String jamMasukPulang;
  final String rataRataNilai;
  final String tugasAktif;
  final String tagihanSpp;
  final String saldoUangSaku;
  final String waliKelas;
  final String catatanSikap;

  const _DataAnak({
    required this.nama,
    required this.nisn,
    required this.kelas,
    required this.jurusan,
    required this.statusKehadiran,
    required this.jamMasukPulang,
    required this.rataRataNilai,
    required this.tugasAktif,
    required this.tagihanSpp,
    required this.saldoUangSaku,
    required this.waliKelas,
    required this.catatanSikap,
  });
}

class WaliDashboard extends StatefulWidget {
  const WaliDashboard({super.key});

  @override
  State<WaliDashboard> createState() => _WaliDashboardState();
}

class _WaliDashboardState extends State<WaliDashboard> {
  int _selectedIndex = 0;
  late final ScrollController _scrollController;
  bool _isBottomNavVisible = true;

  final TextEditingController _searchPelanggaranController =
      TextEditingController();
  String _searchPelanggaran = '';
  int _selectedAnakIndex = 0;
  final Set<String> _unlockedNisnSet = <String>{};
  bool get _isVerified => _unlockedNisnSet.contains(_anakAktif.nisn);

  final SchoolDataStore _schoolStore = SchoolDataStore.instance;

  List<Map<String, String>> get _pelanggaranDefault {
    final list = _schoolStore.getPelanggaranByNisn(_anakAktif.nisn);
    if (list.isNotEmpty) {
      return list.map((p) => p.toMap()).toList();
    }
    return [
      {
        'tanggal': '19 Nov 2026',
        'jenis': 'Catatan Kedisiplinan Terverifikasi',
        'kategori': 'Disiplin & Sikap Positif',
        'pembinaan': 'Pembinaan rutin wali kelas ${_anakAktif.kelas}',
        'status': 'Terverifikasi',
      }
    ];
  }

  List<_DataAnak> get _daftarAnak => _schoolStore.daftarSiswa
      .map(
        (s) => _DataAnak(
          nama: s.nama,
          nisn: s.nisn,
          kelas: s.kelas,
          jurusan: s.jurusan,
          statusKehadiran: s.statusKehadiran,
          jamMasukPulang: s.jamMasukPulang,
          rataRataNilai: s.rataRataNilai.toString().replaceAll('.', ','),
          tugasAktif: s.tugasAktif,
          tagihanSpp: s.tagihanSpp,
          saldoUangSaku: s.saldoUangSaku,
          waliKelas: s.waliKelas,
          catatanSikap: s.catatanSikap,
        ),
      )
      .toList();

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
    _searchPelanggaranController.dispose();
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

  _DataAnak get _anakAktif {
    if (_selectedAnakIndex < 0 || _selectedAnakIndex >= _daftarAnak.length) {
      return _daftarAnak.first;
    }
    return _daftarAnak[_selectedAnakIndex];
  }

  Future<void> _bukaHalamanVerifikasiNisn(int index) async {
    final target = _daftarAnak[index];
    if (_unlockedNisnSet.contains(target.nisn)) {
      setState(() {
        _selectedAnakIndex = index;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Beralih ke pantauan ${target.nama}. Seluruh menu dan catatan pelanggaran telah terbuka.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      return;
    }

    final hasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => VerifikasiNisnPage(
          namaSiswa: target.nama,
          nisnSiswa: target.nisn,
          kelasSiswa: target.kelas,
          jurusanSiswa: target.jurusan,
        ),
      ),
    );

    if (hasil == true && mounted) {
      setState(() {
        _unlockedNisnSet.add(target.nisn);
        _selectedAnakIndex = index;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'NISN Cocok! Semua menu pantauan & catatan pelanggaran untuk ${target.nama} telah terbuka.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _bukaDataSiswaDenganNisn() async {
    final anak = _anakAktif;
    if (_isVerified) {
      _openSubPage(
        'Data Siswa (Terverifikasi NISN)',
        KomunikasiProfilPage(
          namaAnak: anak.nama,
          nisnAnak: anak.nisn,
          kelasAnak: anak.kelas,
          jurusanAnak: anak.jurusan,
          waliKelas: anak.waliKelas,
        ),
      );
      return;
    }

    await _bukaHalamanVerifikasiNisn(_selectedAnakIndex);
    if (mounted && _isVerified) {
      final anakTerbuka = _anakAktif;
      _openSubPage(
        'Data Siswa (Terverifikasi NISN)',
        KomunikasiProfilPage(
          namaAnak: anakTerbuka.nama,
          nisnAnak: anakTerbuka.nisn,
          kelasAnak: anakTerbuka.kelas,
          jurusanAnak: anakTerbuka.jurusan,
          waliKelas: anakTerbuka.waliKelas,
        ),
      );
    }
  }

  String get _pageTitle {
    switch (_selectedIndex) {
      case 1:
        return 'Nilai Rapor & Belajar Anak';
      case 2:
        return 'Pantauan Absensi & Pelanggaran';
      case 3:
        return 'Pembayaran SPP & Uang Saku';
      default:
        return 'Portal Wali Murid';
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

  Widget _buildTabLockedNotice(_DataAnak anak) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_person_rounded,
                  size: 48,
                  color: AppColors.warning,
                ),
                const SizedBox(height: 12),
                Text(
                  'Data ${anak.nama} Terkunci',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Untuk menjaga privasi agar data siswa lain tidak jebol, silakan buka Halaman Masukkan NISN untuk memverifikasi data anak Anda.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _bukaHalamanVerifikasiNisn(_selectedAnakIndex),
                  icon: const Icon(Icons.vpn_key_rounded, size: 18),
                  label: Text('Buka Halaman Masukkan NISN (${anak.nama})'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStudentSelectCard(int i) {
    final item = _daftarAnak[i];
    final isUnlocked = _unlockedNisnSet.contains(item.nisn);
    final isSelected = _selectedAnakIndex == i;

    return InkWell(
      onTap: () => _bukaHalamanVerifikasiNisn(i),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.05)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isUnlocked ? const Color(0xFFA7F3D0) : AppColors.border),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: isUnlocked
                      ? const Color(0xFFDCFCE7)
                      : AppColors.primary.withValues(alpha: 0.1),
                  child: Text(
                    item.nama.isNotEmpty ? item.nama[0] : 'S',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: isUnlocked
                          ? const Color(0xFF15803D)
                          : AppColors.primary,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${item.kelas} • ${item.jurusan.split(' ')[0]}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  isUnlocked
                      ? Icons.lock_open_rounded
                      : Icons.lock_person_rounded,
                  size: 14,
                  color: isUnlocked
                      ? const Color(0xFF15803D)
                      : const Color(0xFFB45309),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    isUnlocked
                        ? 'Terbuka (NISN Cocok)'
                        : 'Klik untuk Masukkan NISN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isUnlocked
                          ? const Color(0xFF15803D)
                          : const Color(0xFFB45309),
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Aktif',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHome() {
    final anak = _anakAktif;
    final isAnakTerbuka = _unlockedNisnSet.contains(anak.nisn);
    final qPelanggaran = _searchPelanggaran.trim().toLowerCase();
    final hasilPelanggaran = qPelanggaran.isEmpty
        ? const <Map<String, String>>[]
        : _pelanggaranDefault.where((p) {
            final text =
                '${p['jenis']} ${p['kategori']} ${p['pembinaan']} ${p['tanggal']}'
                    .toLowerCase();
            return text.contains(qPelanggaran);
          }).toList();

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
                    roleBadge: 'Wali Murid Aktif',
                    title: 'SMKS PUGER JEMBER',
                    subtitle: 'Portal Orang Tua • Mudah Memantau Anak',
                    personName: isAnakTerbuka ? anak.nama : 'Portal Wali Murid',
                    highlightText: isAnakTerbuka
                        ? '${anak.kelas}  •  Wali Kelas: ${anak.waliKelas}'
                        : 'Klik salah satu siswa di bawah untuk membuka Halaman Masukkan NISN',
                    fallbackIcon: Icons.family_restroom_rounded,
                    quickStats: isAnakTerbuka
                        ? [
                            AcademicHeroStatChip(
                              icon: Icons.fact_check_rounded,
                              label: 'Pantauan Absensi',
                              value: anak.statusKehadiran,
                            ),
                            AcademicHeroStatChip(
                              icon: Icons.grade_rounded,
                              label: 'Nilai Rapor',
                              value: anak.rataRataNilai,
                            ),
                            AcademicHeroStatChip(
                              icon: Icons.account_balance_wallet_rounded,
                              label: 'Pembayaran SPP',
                              value: anak.tagihanSpp
                                      .toLowerCase()
                                      .contains('belum')
                                  ? 'Belum Lunas'
                                  : 'Lunas',
                            ),
                          ]
                        : const [
                            AcademicHeroStatChip(
                              icon: Icons.lock_outline_rounded,
                              label: 'Status Data',
                              value: 'Disembunyikan',
                            ),
                            AcademicHeroStatChip(
                              icon: Icons.badge_outlined,
                              label: 'Keamanan Privasi',
                              value: 'Wajib NISN',
                            ),
                            AcademicHeroStatChip(
                              icon: Icons.key_rounded,
                              label: 'Akses Menu',
                              value: '1x Masukkan',
                            ),
                          ],
                  ),
                  const SizedBox(height: 16),
                  AcademicSectionCard(
                    title: 'Pilih Siswa / Anak yang Dipantau',
                    subtitle:
                        'Klik nama siswa untuk membuka Halaman Masukkan NISN. Cukup 1x masukkan di awal, seluruh menu akan terbuka otomatis:',
                    icon: Icons.people_outline_rounded,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 600;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              for (int i = 0; i < _daftarAnak.length; i++)
                                SizedBox(
                                  width: isNarrow
                                      ? double.infinity
                                      : (constraints.maxWidth - 24) / 3,
                                  child: _buildStudentSelectCard(i),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (isAnakTerbuka) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_user_rounded,
                              color: Color(0xFF15803D), size: 24),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'NISN Terverifikasi (${anak.nisn}) • Semua Menu & Pelanggaran Terbuka',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    color: Color(0xFF15803D),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Siswa Aktif: ${anak.nama} (${anak.kelas} • ${anak.jurusan})',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF166534),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _unlockedNisnSet.remove(anak.nisn);
                              });
                            },
                            icon: const Icon(Icons.lock_reset_rounded, size: 16),
                            label: const Text('Kunci Siswa Ini'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AcademicSectionCard(
                      title: 'Menu Utama Wali Murid',
                      subtitle:
                          'Semua menu telah terbuka otomatis setelah memasukkan NISN di awal:',
                      icon: Icons.dashboard_customize_rounded,
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.fact_check_outlined,
                              color: AppColors.primary),
                          title: Text(
                            '1. Pantauan Absensi (${anak.statusKehadiran})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          subtitle: Text(
                            '${anak.jamMasukPulang} • Surat izin & riwayat kehadiran',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => setState(() => _selectedIndex = 2),
                        ),
                        const Divider(height: 12, color: AppColors.border),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.menu_book_outlined,
                              color: AppColors.primary),
                          title: Text(
                            '2. Nilai Rapor & Belajar (Rata-rata ${anak.rataRataNilai})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          subtitle: Text(
                            anak.tugasAktif,
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => setState(() => _selectedIndex = 1),
                        ),
                        const Divider(height: 12, color: AppColors.border),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                              Icons.account_balance_wallet_outlined,
                              color: AppColors.primary),
                          title: Text(
                            '3. Pembayaran SPP (${anak.tagihanSpp})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          subtitle: Text(
                            'Uang Saku: ${anak.saldoUangSaku}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => setState(() => _selectedIndex = 3),
                        ),
                        const Divider(height: 12, color: AppColors.border),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.person_pin_rounded,
                              color: AppColors.primary),
                          title: const Text(
                            '4. Data Lengkap Siswa & Kontak Wali Kelas',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          subtitle: const Text(
                            'Terbuka penuh • Informasi pribadi, akademik, dan kontak wali kelas',
                            style: TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: _bukaDataSiswaDenganNisn,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AcademicSectionCard(
                      title: 'Pemantauan Siswa & Catatan Pelanggaran Anak',
                      subtitle:
                          'Daftar catatan pelanggaran terbuka otomatis. Cari kata kunci untuk memfilter catatan:',
                      icon: Icons.policy_outlined,
                      accentColor: AppColors.warning,
                      trailing: AcademicStatusBadge(
                        status: qPelanggaran.isEmpty
                            ? '${_pelanggaranDefault.length} Catatan'
                            : '${hasilPelanggaran.length} Ditemukan',
                        toneOverride: AcademicTone.warning,
                        compact: true,
                      ),
                      children: [
                        TextField(
                          controller: _searchPelanggaranController,
                          onChanged: (v) =>
                              setState(() => _searchPelanggaran = v),
                          decoration: InputDecoration(
                            hintText:
                                'Cari pelanggaran anak (mis. terlambat, atribut, poin)...',
                            isDense: true,
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _searchPelanggaran.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded),
                                    onPressed: () {
                                      _searchPelanggaranController.clear();
                                      setState(() => _searchPelanggaran = '');
                                    },
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Builder(
                          builder: (context) {
                            final items = qPelanggaran.isEmpty
                                ? _pelanggaranDefault
                                : hasilPelanggaran;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int i = 0; i < items.length; i++) ...[
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 6),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                items[i]['jenis'] ?? '',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: AcademicStatusBadge(
                                                status: items[i]['status'] ??
                                                    'Terverifikasi',
                                                compact: true,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${items[i]['tanggal']} • ${items[i]['kategori']}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.danger,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Pembinaan: ${items[i]['pembinaan']}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (i != items.length - 1)
                                    const Divider(
                                        height: 12, color: AppColors.border),
                                ],
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ] else ...[
                    AcademicSectionCard(
                      title: 'Data Siswa & Catatan Pelanggaran Terkunci',
                      subtitle:
                          'Data ${anak.nama} saat ini disembunyikan agar data siswa lain tidak jebol.',
                      icon: Icons.lock_person_rounded,
                      trailing: const AcademicStatusBadge(
                        status: 'Terkunci',
                        toneOverride: AcademicTone.danger,
                        compact: true,
                      ),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.info_outline_rounded,
                                      color: Color(0xFFB45309), size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Akses Masih Terkunci untuk ${anak.nama}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        color: Color(0xFFB45309),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Silakan klik kartu siswa di atas atau tombol di bawah untuk membuka Halaman Masukkan NISN. Cukup 1 kali memasukkan NISN di awal klik siswa, semua menu pantauan (Pelanggaran, Absensi, Nilai Rapor, SPP, dan Data Siswa) akan otomatis terbuka.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF92400E),
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 14),
                              FilledButton.icon(
                                onPressed: () =>
                                    _bukaHalamanVerifikasiNisn(_selectedAnakIndex),
                                icon: const Icon(Icons.vpn_key_rounded, size: 17),
                                label: Text(
                                    'Buka Halaman Masukkan NISN (${anak.nama})'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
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
    final anak = _anakAktif;
    final isAnakUnlocked = _unlockedNisnSet.contains(anak.nisn);

    return AcademicRoleShell(
      roleBadge: 'Wali Murid Aktif',
      pageTitle: _pageTitle,
      roleIcon: Icons.family_restroom_rounded,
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
          label: 'Nilai Rapor',
          icon: Icons.menu_book_outlined,
          body: isAnakUnlocked
              ? AkademikBelajarPage(
                  namaAnak: anak.nama,
                  kelasAnak: anak.kelas,
                  rataRataNilai: anak.rataRataNilai,
                  tugasAktif: anak.tugasAktif,
                )
              : _buildTabLockedNotice(anak),
        ),
        AcademicShellTab(
          label: 'Absensi & Sikap',
          icon: Icons.fact_check_outlined,
          body: isAnakUnlocked
              ? KehadiranDisiplinPage(
                  namaAnak: anak.nama,
                  kelasAnak: anak.kelas,
                  statusHariIni: anak.statusKehadiran,
                  jamMasukPulang: anak.jamMasukPulang,
                  catatanSikap: anak.catatanSikap,
                  riwayatPelanggaran: _pelanggaranDefault,
                )
              : _buildTabLockedNotice(anak),
        ),
        AcademicShellTab(
          label: 'Pembayaran',
          icon: Icons.account_balance_wallet_outlined,
          body: isAnakUnlocked
              ? KeuanganTransaksiPage(
                  nisn: anak.nisn,
                  namaAnak: anak.nama,
                  kelasAnak: anak.kelas,
                  tagihanSpp: anak.tagihanSpp,
                  saldoUangSaku: anak.saldoUangSaku,
                )
              : _buildTabLockedNotice(anak),
        ),
      ],
      secondaryActions: [
        AcademicShellAction(
          title: 'Data Siswa (Masukkan NISN)',
          icon: Icons.lock_person_rounded,
          onTap: _bukaDataSiswaDenganNisn,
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
