import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/academic_widgets.dart';

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  String _selectedHari = 'Senin';

  static const List<String> _hariList = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
  ];

  static const Map<String, List<Map<String, String>>> _jadwalSekolah = {
    'Senin': [
      {
        'waktu': '07:45 – 09:45 WIB',
        'mapel': 'Akuntansi Keuangan',
        'kelas': 'XI AKL 1 • Lab. Akuntansi Digital AKL',
        'metode': 'Praktik Lab & Modul PDF LMS',
        'status': 'Selesai',
      },
      {
        'waktu': '10:15 – 12:15 WIB',
        'mapel': 'Matematika Terapan',
        'kelas': 'XI AKL 1 • Ruang XI-04',
        'metode': 'Tatap Muka & Kuis Digital',
        'status': 'Berlangsung',
      },
    ],
    'Selasa': [
      {
        'waktu': '07:00 – 09:40 WIB',
        'mapel': 'Teknologi Perkantoran & Kearsipan Digital',
        'kelas': 'X MPLB 1 • Lab. Perkantoran Modern MPLB',
        'metode': 'Praktik Tata Naskah & Asesmen Digital',
        'status': 'Terjadwal Sinkron',
      },
    ],
    'Rabu': [
      {
        'waktu': '07:00 – 09:40 WIB',
        'mapel': 'Perencanaan & Pengelolaan Perjalanan Wisata',
        'kelas': 'XI ULP 1 • Lab. Ticketing & Biro Wisata ULP',
        'metode': 'Simulasi Itinerary & Logbook Digital',
        'status': 'Terjadwal Sinkron',
      },
    ],
    'Kamis': [
      {
        'waktu': '09:30 – 12:10 WIB',
        'mapel': 'Pengolahan & Penyajian Makanan Kontinental',
        'kelas': 'XII KL 1 • Dapur Praktik Kuliner (Kitchen Lab)',
        'metode': 'Project-Based Learning (PjBL)',
        'status': 'Terjadwal Sinkron',
      },
    ],
    'Jumat': [
      {
        'waktu': '07:30 – 09:30 WIB',
        'mapel': 'Komputer Akuntansi (MYOB & Accurate)',
        'kelas': 'XI AKL 1 • Lab. Akuntansi Digital AKL',
        'metode': 'Praktik Kejuruan & Penilaian Kinerja',
        'status': 'Terjadwal Sinkron',
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    final sesi = _jadwalSekolah[_selectedHari] ?? const [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: AcademicSectionCard(
              title: 'Pengaturan Jadwal Pendidikan Digital',
              subtitle:
                  'Jadwal pembelajaran hybrid, praktik laboratorium kejuruan, dan asesmen LMS.',
              icon: Icons.calendar_month_rounded,
              trailing: const AcademicStatusBadge(
                status: 'Terjadwal Sinkron',
                compact: true,
              ),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _hariList.map((hari) {
                      final selected = _selectedHari == hari;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(hari),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _selectedHari = hari),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),
                for (int i = 0; i < sesi.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                sesi[i]['waktu'] ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: AcademicStatusBadge(
                                status: sesi[i]['status'] ?? 'Terjadwal Sinkron',
                                compact: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          sesi[i]['mapel'] ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          sesi[i]['kelas'] ?? '',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 1),
                              child: Icon(
                                Icons.laptop_mac_rounded,
                                size: 14,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Metode: ${sesi[i]['metode']}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (i != sesi.length - 1)
                    const Divider(height: 16, color: AppColors.border),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
