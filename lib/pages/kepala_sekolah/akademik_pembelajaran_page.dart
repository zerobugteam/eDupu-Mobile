import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/academic_widgets.dart';

class AkademikPembelajaranPage extends StatefulWidget {
  final String periode;
  final String rombel;

  const AkademikPembelajaranPage({
    super.key,
    required this.periode,
    required this.rombel,
  });

  @override
  State<AkademikPembelajaranPage> createState() =>
      _AkademikPembelajaranPageState();
}

class _AkademikPembelajaranPageState extends State<AkademikPembelajaranPage> {
  final List<Map<String, String>> _muridPerhatian = [
    {
      'nama': 'Ahmad Fauzi (XI AKL 1)',
      'catatan': 'Alpha 3x & nilai mapel produktif di bawah KKTP (75)',
      'metode': 'Pendampingan Wali Kelas & Remedial Praktik Lab',
      'status': 'Perlu Perhatian',
    },
    {
      'nama': 'Rina Wulandari (X MPLB 1)',
      'catatan': '4 tugas digital di LMS belum dikumpulkan',
      'metode': 'Bimbingan Modul Digital & Tugas Terstruktur',
      'status': 'Menunggu Verifikasi TU',
    },
    {
      'nama': 'Dedi Pratama (XII KL 1)',
      'catatan': 'Persiapan remedial asesmen akhir & sinkronisasi portofolio',
      'metode': 'Remedial Terjadwal & Konseling BK',
      'status': 'Perlu Remedial',
    },
  ];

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
                AcademicHeroBanner(
                  roleBadge: 'Supervisi Akademik',
                  title: 'AKADEMIK & PEMBELAJARAN DIGITAL',
                  subtitle: '${widget.periode} • Filter: ${widget.rombel}',
                  methodBadge: 'E-Rapor & Kurikulum Merdeka',
                  highlightText:
                      'Isi Nilai E-Rapor: 84%  •  Rata-rata Kelas: 82,6  •  14 Murid Pendampingan',
                  quickStats: const [
                    AcademicHeroStatChip(
                      icon: Icons.assessment_rounded,
                      label: 'Progres E-Rapor',
                      value: '84% Terisi',
                    ),
                    AcademicHeroStatChip(
                      icon: Icons.menu_book_rounded,
                      label: 'Modul Ajar LMS',
                      value: '92% Aktif',
                    ),
                    AcademicHeroStatChip(
                      icon: Icons.verified_rounded,
                      label: 'Ketuntasan KKTP',
                      value: '89% Tuntas',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AcademicSectionCard(
                  title: 'Kesiapan Metode Pendidikan Digital',
                  subtitle:
                      'Pemantauan penerapan pembelajaran berbasis LMS, E-Rapor, dan praktik industri.',
                  icon: Icons.laptop_chromebook_rounded,
                  trailing: const AcademicStatusBadge(
                    status: 'Berlangsung',
                    compact: true,
                  ),
                  children: [
                    _progressDigitalRow(
                      'Pengisian E-Rapor & Penilaian KKTP oleh Guru',
                      '84% selesai',
                      0.84,
                      'Berlangsung',
                    ),
                    const SizedBox(height: 12),
                    _progressDigitalRow(
                      'Ketersediaan Modul PDF & Materi Interaktif LMS',
                      '92% mapel tersedia',
                      0.92,
                      'Optimal',
                    ),
                    const SizedBox(height: 12),
                    _progressDigitalRow(
                      'Pelaksanaan Asesmen Berbasis Komputer / Digital',
                      '88% siap uji',
                      0.88,
                      'Tuntas',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AcademicSectionCard(
                  title: 'Murid Perlu Pendampingan Khusus',
                  subtitle:
                      'Daftar peserta didik yang memerlukan intervensi akademik atau presensi segera.',
                  icon: Icons.support_agent_rounded,
                  accentColor: AppColors.warning,
                  trailing: AcademicStatusBadge(
                    status: '${_muridPerhatian.length} Fokus Tindak Lanjut',
                    toneOverride: AcademicTone.warning,
                    compact: true,
                  ),
                  children: [
                    for (int i = 0; i < _muridPerhatian.length; i++) ...[
                      Container(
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
                                    _muridPerhatian[i]['nama'] ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: AppColors.text,
                                    ),
                                  ),
                                ),
                                AcademicStatusBadge(
                                  status:
                                      _muridPerhatian[i]['status'] ?? 'Perlu Perhatian',
                                  compact: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _muridPerhatian[i]['catatan'] ?? '',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'Rekomendasi: ${_muridPerhatian[i]['metode']}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _muridPerhatian[i]['status'] =
                                          'Disetujui';
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Tindak lanjut dicatat & dikirim ke wali kelas ${_muridPerhatian[i]['nama']}.',
                                        ),
                                        backgroundColor: AppColors.success,
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    _muridPerhatian[i]['status'] == 'Disetujui'
                                        ? 'Sudah Ditindaklanjuti'
                                        : 'Catat Tindak Lanjut',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (i != _muridPerhatian.length - 1)
                        const SizedBox(height: 10),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _progressDigitalRow(
    String judul,
    String nilai,
    double progress,
    String status,
  ) {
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
                  judul,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.text,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AcademicStatusBadge(status: status, compact: true),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(value: progress, minHeight: 7),
          ),
          const SizedBox(height: 6),
          Text(
            nilai,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
