import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/academic_widgets.dart';

class RingkasanKehadiranPage extends StatelessWidget {
  final String periode;
  final String rombel;

  const RingkasanKehadiranPage({
    super.key,
    required this.periode,
    required this.rombel,
  });

  @override
  Widget build(BuildContext context) {
    final rekapRombel = [
      ('X MPLB 1', '97,0%', 0.97, 'Optimal'),
      ('XI AKL 1', '92,5%', 0.925, 'Perlu Perhatian'),
      ('XI ULP 1', '95,8%', 0.958, 'Optimal'),
      ('XII KL 1', '96,2%', 0.962, 'Optimal'),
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
                  roleBadge: 'Presensi Digital',
                  title: 'RINGKASAN KEHADIRAN SEKOLAH',
                  subtitle: '$periode • Filter: $rombel',
                  methodBadge: 'Geofencing 100m & Selfie Biometrik',
                  highlightText:
                      'Hadir Murid: 95,4%  •  Ketepatan Waktu GTK: 96,8%',
                  quickStats: const [
                    AcademicHeroStatChip(
                      icon: Icons.groups_rounded,
                      label: 'Kehadiran Siswa',
                      value: '95,4% Hadir',
                    ),
                    AcademicHeroStatChip(
                      icon: Icons.badge_rounded,
                      label: 'Ketepatan GTK',
                      value: '96,8% Tepat Waktu',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AcademicSectionCard(
                  title: 'Kehadiran Murid per Rombongan Belajar',
                  subtitle:
                      'Rombel dengan capaian di bawah 94% otomatis ditandai untuk pembinaan wali kelas.',
                  icon: Icons.fact_check_rounded,
                  children: [
                    for (int i = 0; i < rekapRombel.length; i++) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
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
                                    rekapRombel[i].$1,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                Text(
                                  rekapRombel[i].$2,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                AcademicStatusBadge(
                                  status: rekapRombel[i].$4,
                                  compact: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: rekapRombel[i].$3,
                                minHeight: 7,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i != rekapRombel.length - 1)
                        const SizedBox(height: 10),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                AcademicSectionCard(
                  title: 'Guru & Tenaga Kependidikan (GTK)',
                  subtitle:
                      'Monitoring presensi harian guru & tendik berbasis aplikasi.',
                  icon: Icons.supervisor_account_rounded,
                  trailing: const AcademicStatusBadge(
                    status: 'Memenuhi Standar',
                    compact: true,
                  ),
                  children: [
                    _gtkRow(
                      'Ketepatan Waktu & Kehadiran Guru',
                      'Hadir tepat waktu 96,8% • Izin/dinas luar 2,1%',
                      '96,8%',
                      'Hadir Tepat Waktu',
                    ),
                    const SizedBox(height: 10),
                    _gtkRow(
                      'Kehadiran Tenaga Kependidikan',
                      'Hadir lengkap 97,5% • Tidak hadir tanpa keterangan 0%',
                      '97,5%',
                      'Hadir Lengkap',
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

  Widget _gtkRow(String title, String subtitle, String value, String status) {
    return Container(
      padding: const EdgeInsets.all(12),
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
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          AcademicStatusBadge(status: status, compact: true),
        ],
      ),
    );
  }
}
