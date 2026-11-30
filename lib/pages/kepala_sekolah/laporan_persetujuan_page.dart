import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/cbt_modul_store.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';

class LaporanPersetujuanPage extends StatefulWidget {
  final int initialTab;

  const LaporanPersetujuanPage({super.key, this.initialTab = 0});

  @override
  State<LaporanPersetujuanPage> createState() => _LaporanPersetujuanPageState();
}

class _LaporanPersetujuanPageState extends State<LaporanPersetujuanPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final CbtModulStore _cbtStore = CbtModulStore.instance;
  final SchoolDataStore _schoolStore = SchoolDataStore.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    _cbtStore.addListener(_onChanged);
    _schoolStore.addListener(_onChanged);
  }

  @override
  void dispose() {
    _cbtStore.removeListener(_onChanged);
    _schoolStore.removeListener(_onChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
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
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.muted,
                    indicatorColor: AppColors.primary,
                    tabs: const [
                      Tab(text: 'Laporan CBT & Evaluasi Guru'),
                      Tab(text: 'Persetujuan & Laporan Sekolah'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 560,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // TAB 1: LAPORAN CBT & EVALUASI GURU
                      SingleChildScrollView(
                        child: Column(
                          children: [
                            AcademicSectionCard(
                              title: 'Laporan Pelaksanaan Ujian CBT',
                              subtitle:
                                  'Pantauan paket ujian CBT, token wali kelas, dan integritas peserta.',
                              icon: Icons.laptop_chromebook_rounded,
                              trailing: AcademicStatusBadge(
                                status: '${_cbtStore.daftarCbt.length} Paket CBT',
                                toneOverride: AcademicTone.info,
                                compact: true,
                              ),
                              children: [
                                for (int i = 0;
                                    i < _cbtStore.daftarCbt.length;
                                    i++) ...[
                                  Builder(builder: (context) {
                                    final cbt = _cbtStore.daftarCbt[i];
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 6),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  cbt.judul,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 13.5,
                                                  ),
                                                ),
                                              ),
                                              AcademicStatusBadge(
                                                status: cbt.statusSoal,
                                                compact: true,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${cbt.mapel} • ${cbt.kelas} • Token: ${cbt.tokenWaliKelas} • Pelanggaran Tab: ${cbt.pelanggaran}/3',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                  if (i != _cbtStore.daftarCbt.length - 1)
                                    const Divider(
                                        height: 16, color: AppColors.border),
                                ],
                              ],
                            ),
                            const SizedBox(height: 14),
                            AcademicSectionCard(
                              title: 'Evaluasi Kinerja Guru (Supervisi Digital)',
                              subtitle:
                                  'Rekap kelengkapan perangkat ajar, penilaian E-Rapor, dan ketepatan mengajar.',
                              icon: Icons.rate_review_outlined,
                              trailing: const AcademicStatusBadge(
                                status: 'Memenuhi Standar',
                                compact: true,
                              ),
                              children: const [
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    'Yogiswara, S.E., Gr. (Produktif AKL)',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  subtitle: Text(
                                      'Skor Supervisi: 94/100 • Modul LMS & CBT Lengkap'),
                                  trailing: AcademicStatusBadge(
                                    status: 'Optimal',
                                    compact: true,
                                  ),
                                ),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    'Rina Lestari, S.Pd. (MPLB)',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  subtitle: Text(
                                      'Skor Supervisi: 91/100 • Input E-Rapor 86%'),
                                  trailing: AcademicStatusBadge(
                                    status: 'Memenuhi Standar',
                                    compact: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // TAB 2: PERSETUJUAN KEPSEK & LAPORAN SEKOLAH
                      SingleChildScrollView(
                        child: Column(
                          children: [
                            AcademicSectionCard(
                              title: 'Persetujuan Kepala Sekolah',
                              subtitle:
                                  'Tinjau dan setujui penerbitan E-Rapor, PKL, dan pengadaan sekolah.',
                              icon: Icons.approval_rounded,
                              children: [
                                for (int i = 0;
                                    i < _schoolStore.daftarPersetujuan.length;
                                    i++) ...[
                                  Builder(builder: (context) {
                                    final item =
                                        _schoolStore.daftarPersetujuan[i];
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 6),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                              AcademicStatusBadge(
                                                status: item.status,
                                                compact: true,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            'Pengaju: ${item.pengaju}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.primaryDark,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.ringkasan,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.muted,
                                            ),
                                          ),
                                          if (item.status != 'Disetujui') ...[
                                            const SizedBox(height: 10),
                                            Wrap(
                                              spacing: 8,
                                              children: [
                                                FilledButton.icon(
                                                  onPressed: () {
                                                    _schoolStore
                                                        .ubahStatusPersetujuan(
                                                      item.id,
                                                      'Disetujui',
                                                    );
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                            '${item.jenis} disetujui Kepala Sekolah.'),
                                                        backgroundColor:
                                                            AppColors.success,
                                                      ),
                                                    );
                                                  },
                                                  icon: const Icon(
                                                      Icons.check_rounded,
                                                      size: 16),
                                                  label: const Text('Setujui'),
                                                ),
                                                OutlinedButton(
                                                  onPressed: () {
                                                    _schoolStore
                                                        .ubahStatusPersetujuan(
                                                      item.id,
                                                      'Perlu Revisi',
                                                    );
                                                  },
                                                  child: const Text(
                                                      'Minta Revisi'),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    );
                                  }),
                                  if (i !=
                                      _schoolStore.daftarPersetujuan.length -
                                          1)
                                    const Divider(
                                        height: 18, color: AppColors.border),
                                ],
                              ],
                            ),
                            const SizedBox(height: 14),
                            const AcademicSectionCard(
                              title: 'Laporan Terpadu Sekolah',
                              subtitle:
                                  'Ringkasan kondisi satuan pendidikan Semester Ganjil 2026/2027.',
                              icon: Icons.summarize_outlined,
                              trailing: AcademicStatusBadge(
                                status: 'Lengkap',
                                compact: true,
                              ),
                              children: [
                                Text(
                                  '• Total Peserta Didik Aktif: 1.042 Siswa (32 Rombel)\n'
                                  '• Total Pendidik & Tendik (GTK): 64 Orang\n'
                                  '• Rata-rata Kehadiran Sekolah: 95,4% (Optimal)\n'
                                  '• Ketuntasan Nilai E-Rapor Sementara: 89%\n'
                                  '• Kepatuhan Pelaksanaan CBT Digital: Terkendali',
                                  style: TextStyle(fontSize: 13, height: 1.55),
                                ),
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
}
