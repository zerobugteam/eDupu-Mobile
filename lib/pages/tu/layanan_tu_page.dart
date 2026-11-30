import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';

class _SuratItem {
  final String nomor;
  final String jenis;
  final String pemohon;
  final String tanggal;
  String status;

  _SuratItem({
    required this.nomor,
    required this.jenis,
    required this.pemohon,
    required this.tanggal,
    required this.status,
  });
}

class _VerifikasiAdministrasiItem {
  final String jenis;
  final String siswa;
  final String rincian;
  String status;

  _VerifikasiAdministrasiItem({
    required this.jenis,
    required this.siswa,
    required this.rincian,
    required this.status,
  });
}

class LayananTuPage extends StatefulWidget {
  final int initialTab;

  const LayananTuPage({super.key, this.initialTab = 0});

  @override
  State<LayananTuPage> createState() => _LayananTuPageState();
}

class _LayananTuPageState extends State<LayananTuPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final List<_SuratItem> _daftarSurat = [
    _SuratItem(
      nomor: '421.5/104/SMKS-PGR/XI/2026',
      jenis: 'Surat Pengantar PKL / Prakerin',
      pemohon: 'Ahmad Zeki Saputra (XI AKL 1)',
      tanggal: '24 Nov 2026',
      status: 'Diproses TU',
    ),
    _SuratItem(
      nomor: '421.5/103/SMKS-PGR/XI/2026',
      jenis: 'Surat Keterangan Siswa Aktif',
      pemohon: 'Nadia Kusuma Wardani (X MPLB 1)',
      tanggal: '23 Nov 2026',
      status: 'Siap Diambil / Terbit Digital',
    ),
    _SuratItem(
      nomor: '421.5/101/SMKS-PGR/XI/2026',
      jenis: 'Legalisir Rapor & SKL',
      pemohon: 'Bima Saputra (XII KL 1)',
      tanggal: '21 Nov 2026',
      status: 'Diproses TU',
    ),
  ];

  final List<_VerifikasiAdministrasiItem> _daftarVerifikasi = [
    _VerifikasiAdministrasiItem(
      jenis: 'Pembayaran SPP November 2026',
      siswa: 'Bima Saputra (XII KL 1)',
      rincian: 'Rp 175.000 • Bukti Transfer Bank Jatim terlampir',
      status: 'Menunggu Verifikasi TU',
    ),
    _VerifikasiAdministrasiItem(
      jenis: 'Daftar Ulang Semester Genap',
      siswa: 'Ahmad Zeki Saputra (XI AKL 1)',
      rincian: 'KK, Rapor & Biaya Rp 450.000 terlampir',
      status: 'Menunggu Validasi TU',
    ),
    _VerifikasiAdministrasiItem(
      jenis: 'Pembayaran SPP Oktober 2026',
      siswa: 'Nadia Kusuma Wardani (X MPLB 1)',
      rincian: 'Rp 175.000 • Bank Jatim VA terkonfirmasi',
      status: 'Lunas',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _buatSuratDialog() {
    String jenisTerpilih = 'Surat Keterangan Siswa Aktif';
    final pemohonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          title: const Text('Catat Agenda & Layanan Surat TU'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: jenisTerpilih,
                  isExpanded: true,
                  decoration:
                      const InputDecoration(labelText: 'Jenis Surat Sekolah'),
                  items: const [
                    'Surat Keterangan Siswa Aktif',
                    'Surat Pengantar PKL / Prakerin',
                    'Legalisir Ijazah / Rapor',
                    'Surat Tugas Guru / Tendik',
                  ]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => jenisTerpilih = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: pemohonCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Pemohon / Siswa / Guru',
                    hintText: 'Contoh: Dewi Lestari (XI ULP 1)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final nama = pemohonCtrl.text.trim().isEmpty
                    ? 'Siswa SMKS Puger'
                    : pemohonCtrl.text.trim();
                setState(() {
                  _daftarSurat.insert(
                    0,
                    _SuratItem(
                      nomor:
                          '421.5/${105 + _daftarSurat.length}/SMKS-PGR/XI/2026',
                      jenis: jenisTerpilih,
                      pemohon: nama,
                      tanggal: 'Hari Ini',
                      status: 'Diproses TU',
                    ),
                  );
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text('$jenisTerpilih untuk $nama dicatat ke agenda TU.'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text('Simpan Agenda'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 480;
    final horizPad = isMobile ? 12.0 : 20.0;

    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        SliverToBoxAdapter(
          child: Padding(
            padding:
                EdgeInsets.fromLTRB(horizPad, isMobile ? 12 : 18, horizPad, 0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: isMobile,
                    tabAlignment:
                        isMobile ? TabAlignment.start : TabAlignment.fill,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.muted,
                    indicatorColor: AppColors.primary,
                    tabs: const [
                      Tab(text: 'Persuratan & Legalisir'),
                      Tab(text: 'Verifikasi SPP & Daftar Ulang'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      body: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: PERSURATAN & KEARSIPAN TU
          ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(horizPad, 12, horizPad, 100),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: AcademicSectionCard(
                    title: 'Persuratan, Legalisir & Arsip Sekolah',
                    subtitle:
                        'Pelayanan surat menyurat resmi siswa, guru, PKL, dan arsip administrasi.',
                    icon: Icons.mark_email_read_outlined,
                    trailing: FilledButton.icon(
                      onPressed: _buatSuratDialog,
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('Catat Surat'),
                    ),
                    children: [
                      for (int i = 0; i < _daftarSurat.length; i++) ...[
                        Builder(
                          builder: (context) {
                            final s = _daftarSurat[i];
                            final selesai = s.status.contains('Siap Diambil');
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          s.jenis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: AcademicStatusBadge(
                                          status: s.status,
                                          compact: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'No: ${s.nomor} • ${s.tanggal}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Pemohon: ${s.pemohon}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (!selesai) ...[
                                    const SizedBox(height: 8),
                                    OutlinedButton.icon(
                                      onPressed: () {
                                        setState(() {
                                          s.status =
                                              'Siap Diambil / Terbit Digital';
                                        });
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '${s.jenis} telah diterbitkan & siap diambil.',
                                            ),
                                            backgroundColor: AppColors.success,
                                          ),
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.verified_rounded,
                                        size: 16,
                                      ),
                                      label:
                                          const Text('Terbitkan / Selesaikan'),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                        if (i != _daftarSurat.length - 1)
                          const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          // TAB 2: VERIFIKASI KEUANGAN SPP & DAFTAR ULANG
          ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(horizPad, 12, horizPad, 100),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: AcademicSectionCard(
                    title: 'Verifikasi SPP & Daftar Ulang Siswa',
                    subtitle:
                        'Validasi bukti pembayaran SPP bulanan dan berkas daftar ulang dari siswa/wali.',
                    icon: Icons.receipt_long_rounded,
                    children: [
                      for (int i = 0; i < _daftarVerifikasi.length; i++) ...[
                        Builder(
                          builder: (context) {
                            final item = _daftarVerifikasi[i];
                            final sudahValid = item.status == 'Lunas' ||
                                item.status == 'Terverifikasi';
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.jenis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: AcademicStatusBadge(
                                          status: item.status,
                                          compact: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.siswa,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.rincian,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  if (!sudahValid) ...[
                                    const SizedBox(height: 8),
                                    FilledButton.icon(
                                      onPressed: () {
                                        setState(() {
                                          item.status =
                                              item.jenis.contains('SPP')
                                                  ? 'Lunas'
                                                  : 'Terverifikasi';
                                        });

                                        if (item.jenis.contains('SPP') ||
                                            item.jenis.contains('Daftar Ulang')) {
                                          if (item.siswa.contains('Bima')) {
                                            SchoolDataStore.instance.bayarSpp('0079988776');
                                          } else if (item.siswa.contains('Ahmad Zeki')) {
                                            SchoolDataStore.instance.bayarSpp('0084129910');
                                          }
                                        }

                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '${item.jenis} milik ${item.siswa} berhasil diverifikasi TU & tersinkron ke Wali Murid serta Kepsek.',
                                            ),
                                            backgroundColor: AppColors.success,
                                          ),
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.check_circle_rounded,
                                        size: 16,
                                      ),
                                      label: Text(
                                        item.jenis.contains('SPP')
                                            ? 'Verifikasi Lunas'
                                            : 'Validasi Berkas',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                        if (i != _daftarVerifikasi.length - 1)
                          const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
