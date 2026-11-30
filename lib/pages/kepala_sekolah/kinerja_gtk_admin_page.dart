import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/academic_widgets.dart';

class KinerjaGtkAdminPage extends StatelessWidget {
  final String periode;
  final String rombel;

  const KinerjaGtkAdminPage({
    super.key,
    required this.periode,
    required this.rombel,
  });

  @override
  Widget build(BuildContext context) {
    final poinGtk = [
      (
        'Pengelolaan Kinerja (PKG / PKKS / SKP)',
        '89% selesai • Observasi praktik mengajar & dokumen digital terverifikasi.',
        0.89,
        'Memenuhi Standar',
      ),
      (
        'Kelengkapan Administrasi & Perangkat Ajar',
        '92% lengkap • Modul ajar PDF, ATP, dan rubrik asesmen tersimpan di LMS.',
        0.92,
        'Lengkap',
      ),
      (
        'Pemadanan Data Satuan Pendidikan',
        '91% terpadan • Sinkronisasi Dapodik, GTK, dan data rombel berjalan rutin.',
        0.91,
        'Terpadan',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: AcademicSectionCard(
              title: 'Kinerja GTK & Administrasi Digital',
              subtitle: '$periode • Filter: $rombel',
              icon: Icons.badge_rounded,
              trailing: const AcademicStatusBadge(
                status: 'Memenuhi Standar',
                compact: true,
              ),
              children: [
                for (int i = 0; i < poinGtk.length; i++) ...[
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
                                poinGtk[i].$1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: AppColors.text,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            AcademicStatusBadge(
                              status: poinGtk[i].$4,
                              compact: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          poinGtk[i].$2,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: poinGtk[i].$3,
                            minHeight: 7,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i != poinGtk.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
