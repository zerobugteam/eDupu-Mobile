import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';

class KeuanganLayananPage extends StatelessWidget {
  final String periode;
  final String rombel;

  const KeuanganLayananPage({
    super.key,
    required this.periode,
    required this.rombel,
  });

  @override
  Widget build(BuildContext context) {
    final total = SchoolDataStore.instance.daftarSiswa.length;
    final lunas = SchoolDataStore.instance.daftarSiswa.where((s) => s.isSppLunas).length;
    final sppPersen = total > 0 ? (lunas / total) : 0.75;
    final sppPersenStr = '${(sppPersen * 100).toInt()}%';

    final layananList = [
      (
        'Serapan Anggaran & Pembayaran SPP Digital',
        'Terealisasi $sppPersenStr ($lunas dari $total siswa lunas) via Virtual Account & loket TU.',
        sppPersenStr,
        sppPersen,
        sppPersen >= 1.0 ? 'Lunas Optimal' : 'Berlangsung',
      ),
      (
        'Layanan Bimbingan Konseling (BK) Digital',
        '12 dari 14 kasus murid selesai ditangani • 2 dalam proses pendampingan.',
        '12/14 Selesai',
        12 / 14,
        'Dalam Proses',
      ),
      (
        'Keterbacaan Informasi oleh Orang Tua',
        '87% pengumuman & surat edaran digital sudah dibaca melalui Portal Wali.',
        '87% Terbaca',
        0.87,
        'Optimal',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: AcademicSectionCard(
              title: 'Keuangan, BK & Layanan Orang Tua',
              subtitle: '$periode • Filter: $rombel',
              icon: Icons.account_balance_wallet_rounded,
              trailing: const AcademicStatusBadge(
                status: 'Berlangsung',
                compact: true,
              ),
              children: [
                for (int i = 0; i < layananList.length; i++) ...[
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
                                layananList[i].$1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: AppColors.text,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              layananList[i].$3,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          layananList[i].$2,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: layananList[i].$4,
                            minHeight: 7,
                          ),
                        ),
                        const SizedBox(height: 8),
                        AcademicStatusBadge(
                          status: layananList[i].$5,
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                  if (i != layananList.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
