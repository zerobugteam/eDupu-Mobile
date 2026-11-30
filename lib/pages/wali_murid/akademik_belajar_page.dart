import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';

class AkademikBelajarPage extends StatelessWidget {
  final String namaAnak;
  final String kelasAnak;
  final String rataRataNilai;
  final String tugasAktif;

  const AkademikBelajarPage({
    super.key,
    required this.namaAnak,
    required this.kelasAnak,
    required this.rataRataNilai,
    required this.tugasAktif,
  });

  @override
  Widget build(BuildContext context) {
    final daftarMapel = [
      (
        'Nilai Tugas Harian & Praktik Lab',
        'Rekap tugas LMS dan praktik kejuruan terupdate otomatis',
        '86',
        'Tuntas',
        'Praktik & Tugas Digital',
      ),
      (
        'Evaluasi Tengah / Akhir Semester',
        'Hasil asesmen berbasis komputer & capaian kompetensi KKTP',
        '85',
        'Tuntas',
        'Asesmen Digital (CBT)',
      ),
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
                AcademicHeroBanner(
                  roleBadge: 'Pantauan Akademik',
                  title: 'AKADEMIK & BELAJAR ANAK',
                  subtitle: '$namaAnak • $kelasAnak',
                  methodBadge: 'E-Rapor & LMS Kurikulum Merdeka',
                  highlightText:
                      'Rata-rata Nilai: $rataRataNilai  •  E-Rapor Semester Ganjil Tersedia',
                  fallbackIcon: Icons.menu_book_rounded,
                  quickStats: [
                    AcademicHeroStatChip(
                      icon: Icons.grade_rounded,
                      label: 'Rata-rata Nilai',
                      value: '$rataRataNilai (Kompeten)',
                    ),
                    const AcademicHeroStatChip(
                      icon: Icons.verified_rounded,
                      label: 'Status E-Rapor',
                      value: 'Tersedia Digital',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AcademicSectionCard(
                  title: 'E-Rapor & Capaian Kompetensi',
                  subtitle:
                      'Nilai memenuhi KKTP (≥ 75) ditandai Kompeten sehingga mudah dipantau orang tua.',
                  icon: Icons.workspace_premium_rounded,
                  trailing: const AcademicStatusBadge(
                    status: 'Tuntas',
                    compact: true,
                  ),
                  children: [
                    for (int i = 0; i < daftarMapel.length; i++) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    daftarMapel[i].$1,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Nilai: ${daftarMapel[i].$3}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12.5,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              daftarMapel[i].$2,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                AcademicStatusBadge(
                                  status: daftarMapel[i].$4,
                                  compact: true,
                                ),
                                Text(
                                  'Metode: ${daftarMapel[i].$5}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (i != daftarMapel.length - 1)
                        const Divider(height: 16, color: AppColors.border),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                AcademicSectionCard(
                  title: 'Jadwal Pelajaran & Kalender Akademik',
                  subtitle: 'Agenda pembelajaran tatap muka, praktik lab, dan evaluasi.',
                  icon: Icons.calendar_month_rounded,
                  trailing: const AcademicStatusBadge(
                    status: 'Terjadwal Sinkron',
                    compact: true,
                  ),
                  children: [
                    _agendaRow(
                      'Jadwal Belajar Hari Ini',
                      '07.00–10.30 Mapel Produktif Kejuruan • 10.45–15.00 Mapel Umum',
                      'Berlangsung',
                    ),
                    const Divider(height: 16, color: AppColors.border),
                    _agendaRow(
                      'Kalender Akademik Semester Ganjil',
                      'Penilaian Akhir Semester (CBT) & Pembagian E-Rapor Digital',
                      'Terjadwal Sinkron',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AcademicSectionCard(
                  title: 'Tugas & Modul Belajar Digital (LMS)',
                  subtitle: 'Pantauan tugas aktif yang dikerjakan melalui portal belajar.',
                  icon: Icons.assignment_rounded,
                  accentColor: AppColors.warning,
                  trailing: const AcademicStatusBadge(
                    status: 'Dalam Proses',
                    compact: true,
                  ),
                  children: [
                    Text(
                      tugasAktif,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tenggat pengumpulan: Jumat pekan ini melalui unggah tugas LMS.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const AcademicStatusBadge(
                      status: 'Sedang Dikerjakan',
                      compact: true,
                    ),
                    const SizedBox(height: 10),
                    for (final t in SchoolDataStore.instance.daftarTugas)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '• ${t.judul} (${t.tenggat})',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 6),
                            AcademicStatusBadge(
                              status: t.status,
                              compact: true,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _agendaRow(String title, String subtitle, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AcademicStatusBadge(status: status, compact: true),
        ],
      ),
    );
  }
}
