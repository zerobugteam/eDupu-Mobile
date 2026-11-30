import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';

class KeuanganTransaksiPage extends StatelessWidget {
  final String nisn;
  final String namaAnak;
  final String kelasAnak;
  final String tagihanSpp;
  final String saldoUangSaku;

  const KeuanganTransaksiPage({
    super.key,
    required this.nisn,
    required this.namaAnak,
    required this.kelasAnak,
    required this.tagihanSpp,
    required this.saldoUangSaku,
  });

  @override
  Widget build(BuildContext context) {
    final isBelumLunas = tagihanSpp.toLowerCase().contains('belum');
    final melebihiBatas = saldoUangSaku.contains('40.000');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: AcademicSectionCard(
              title: 'Keuangan & Transaksi Digital Sekolah',
              subtitle: '$namaAnak • $kelasAnak',
              icon: Icons.account_balance_wallet_rounded,
              trailing: AcademicStatusBadge(
                status: isBelumLunas ? 'Belum Lunas' : 'Lunas',
                compact: true,
              ),
              children: [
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
                          const Expanded(
                            child: Text(
                              'Tagihan & Pembayaran SPP Digital',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          AcademicStatusBadge(
                            status: isBelumLunas ? 'Belum Lunas' : 'Lunas',
                            compact: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tagihanSpp,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          if (isBelumLunas)
                            FilledButton.icon(
                              onPressed: () {
                                SchoolDataStore.instance.bayarSpp(nisn);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Pembayaran SPP $namaAnak berhasil diverifikasi & disinkronkan ke seluruh sistem digital.',
                                    ),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF15803D),
                              ),
                              icon: const Icon(Icons.check_circle_rounded, size: 16),
                              label: const Text('Bayar / Konfirmasi Lunas Sekarang'),
                            ),
                          OutlinedButton.icon(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Kanal Pembayaran Digital SPP'),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Siswa: $namaAnak ($kelasAnak)'),
                                      const SizedBox(height: 6),
                                      Text('Status: $tagihanSpp'),
                                      const Divider(height: 20),
                                      const Text(
                                        '• Bank Jatim VA: 0032948120\n'
                                        '• BRI Virtual Account: 88109240108\n'
                                        '• Loket Tata Usaha SMKS Puger',
                                        style: TextStyle(fontSize: 13, height: 1.5),
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Tutup'),
                                    ),
                                  ],
                                ),
                              );
                            },
                            icon: const Icon(Icons.qr_code_rounded, size: 17),
                            label: const Text('Lihat Virtual Account / Rincian'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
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
                          const Expanded(
                            child: Text(
                              'Kontrol Uang Saku (Kantin Digital)',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          AcademicStatusBadge(
                            status: melebihiBatas
                                ? 'Melebihi Batas Harian'
                                : 'Aktif',
                            compact: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$saldoUangSaku • Riwayat transaksi nontunai tercatat otomatis.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.muted,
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
